async page => {
  const base = 'http://127.0.0.1:3100';
  const password = 'Synthetic-Beta-B-only-1234';
  const stamp = Date.now();
  const emailA = `browser-a-${stamp}@example.invalid`;
  const emailB = `browser-b-${stamp}@example.invalid`;
  const writingUrl = `${base}/lesson/demo-01?version=demo-01-v2&tab=writing&sentence=demo-01-v2-s06`;
  const speakingUrl = `${base}/lesson/demo-01?version=demo-01-v2&tab=speaking&sentence=demo-01-v2-s06`;
  const markerA = 'I can keep the beta test garden tidy.';
  const draft = page.getByLabel('写作草稿', {exact:false});
  const submit = page.getByRole('button', {name:'保存新版本', exact:true});
  const pending = page.getByRole('button', {name:'重试待确认版本', exact:true});
  const buffer = page.getByRole('button', {name:'重试上传原录音', exact:true});
  async function enter(email, name) {
    await page.waitForURL('**/login');
    if (name) {
      await page.getByRole('button',{name:'注册新账户',exact:true}).click();
      await page.getByLabel('怎么称呼你').fill(name);
    }
    await page.getByLabel('邮箱', {exact:true}).fill(email);
    await page.getByLabel('密码').fill(password);
    await page.getByRole('button', {name:name?'创建账户':'登录学习空间'}).click();
    await page.waitForURL('**/dashboard');
    return (await (await page.request.get(`${base}/api/v1/auth/session`)).json()).id;
  }
  async function logout() {
    await page.getByRole('button',{name:'退出登录',exact:true}).click();
    await page.waitForURL('**/login');
  }
  async function seed(name, stores) {
    await page.evaluate(({name, stores}) => new Promise((resolve,reject) => {
      const req = indexedDB.open(name, 1);
      req.onupgradeneeded = () => { for (const store of ['drafts','outbox','exposure']) req.result.createObjectStore(store); };
      req.onerror = () => reject(req.error);
      req.onsuccess = () => {
        const ids = Object.keys(stores);
        const tx = req.result.transaction(ids, 'readwrite');
        for (const id of ids) {
          const [key, val] = stores[id];
          if (val.blobText) {
            val.blob = new Blob([val.blobText],{type:'audio/mp4'});
            delete val.blobText;
          }
          tx.objectStore(id).put(val,key);
        }
        tx.oncomplete = () => { req.result.close(); resolve(); };
        tx.onerror = () => reject(tx.error);
      };
    }), {name,stores});
  }
  const a = await enter(emailA, 'Browser test A');
  await seed('northstar-learning-v1', {drafts:['writing:demo-01-v2',{text:'unassigned synthetic text',rowVersion:0,parent:null}]});
  await page.goto(writingUrl);
  await draft.waitFor();
  if (await draft.inputValue() !== '') throw Error('Unassigned text was restored');
  await page.route('**/api/v1/writing/revisions',route => route.abort());
  await draft.fill(markerA);
  await submit.click();
  await page.getByText('暂时无法连接本地服务', {exact:false}).waitFor();
  await pending.waitFor();
  await page.unroute('**/api/v1/writing/revisions');
  await seed(`northstar-learning-v1:${a}`,{drafts:['recording:demo-01-v2:demo-01-v2-s06',{
    eventId:'0d9e3e5e-1df3-4760-98d2-5ae7e2b440cc',blobText:'synthetic-buffer',durationMs:1000,createdAt:new Date().toISOString()}]});
  await page.goto(speakingUrl);
  await buffer.waitFor();
  await page.route('**/api/v1/auth/logout', route => route.fulfill({status:503,contentType:'application/problem+json',body:JSON.stringify({detail:'synthetic service interruption'})}));
  await page.getByRole('button',{name:'退出登录',exact:true}).click();
  await page.getByRole('alert').filter({hasText:'退出登录失败'}).waitFor();
  if (!page.url().includes('/lesson/')) throw Error('Failed logout left the current page');
  await page.unroute('**/api/v1/auth/logout');
  await logout();
  const b = await enter(emailB, 'Browser test B');
  if (a === b) throw Error('Both registrations returned the same account');
  await page.goto(writingUrl);
  await draft.waitFor();
  if (await draft.inputValue() !== '' || await pending.count()) throw Error('B saw A draft or pending write');
  await page.goto(speakingUrl);
  await page.getByRole('button',{name:'开始新录音',exact:true}).waitFor();
  if (await buffer.count()) throw Error('B saw A recording buffer');
  await logout();
  await enter(emailA);
  await page.goto(writingUrl);
  await pending.waitFor();
  if (await draft.inputValue() !== markerA) throw Error('A could not resume their own draft');
  await pending.click();
  await page.getByText('新版本已保存',{exact:false}).waitFor();
  const writing = await (await page.request.get(`${base}/api/v1/writing?lessonId=demo-01&versionId=demo-01-v2`)).json();
  if (!writing.revisions.some(revision => revision.text === markerA)) throw Error('A retry did not create its own revision');
  await page.goto(speakingUrl);
  await buffer.waitFor();
  await page.screenshot({path:'output/playwright/beta-b-account-buffer.png'});
  return {sameBrowserTwoAccounts:true, unassignedCacheNotRestored:true, draftIsolation:true,
    pendingCommandRetry:true, recordingBufferIsolation:true, logoutFailureFeedback:true};
}
