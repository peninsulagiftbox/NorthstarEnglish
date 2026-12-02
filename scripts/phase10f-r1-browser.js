async page => {
 const base = new URL(page.url()).origin;
 const stage = 'R1_STAGE';
 const assert = (ok, why) => { if (!ok) throw Error(why); };
 const get = async path => {
   const response = await page.request.get(base + '/api/v1' + path);
   assert(response.ok(), path + ': ' + response.status());
   return response.json();
 };
 const write = async (path, data, method='POST') => {
   const response = await page.request.fetch(base + '/api/v1' + path, {method, data,
     headers:{origin:base, 'x-northstar-request':'local-workspace', 'content-type':'application/json'}});
   assert(response.ok(), path + ': ' + response.status() + ' ' + (await response.text()));
   return response.json();
 };
 const ready = await page.request.get(base + '/api/v1/health');
 assert(ready.headers()['x-northstar-test-database'] === 'true', 'isolated server required');
 await page.setViewportSize({width:1440, height:900});
 const plan = async (lesson, version) => {
   await page.goto(base + '/learning-plan?lessonId=' + lesson + '&versionId=' + version);
   const definition = await get('/teaching/plans?lessonId=' + lesson + '&versionId=' + version);
   if (!definition.instances.length) {
     await page.getByRole('button', {name:'选择本课必需任务'}).click();
   }
   await page.getByText(/必需任务 \d/).waitFor();
   const current = await get('/teaching/plans?lessonId=' + lesson + '&versionId=' + version);
   return get('/teaching/instances/' + current.instances[0].id);
 };
 const submit = async task => {
   const assessment = page.locator('details').filter({has:page.locator('summary').filter({hasText:task})});
   await assessment.locator('summary').click();
   await assessment.getByRole('button',{name:'建立评量会话'}).click();
   const sections = assessment.locator('fieldset section');
   await sections.first().waitFor();
   for (const question of await sections.all()) await question.getByRole('radio').first().check();
   await assessment.getByRole('button',{name:'正式交卷'}).click();
   await assessment.getByText(/成绩已保存/).waitFor();
 };
 const result = {passed:true, stage, browser:await page.evaluate(() => navigator.userAgent)};
 if (stage === 'baseline') {
   result.instance = await plan('teaching-a','teaching-a-v1');
   await submit('plan-a-quiz');
   result.report = await get('/teaching/reports?lessonId=teaching-a&versionId=teaching-a-v1');
   assert(result.report.immediate.denominator === 5, 'five independent baselines expected');
 } else if (stage === 'transfer') {
   result.instance = await plan('teaching-b','teaching-b-v1');
   await submit('plan-b-transfer');
   result.report = await get('/teaching/reports?lessonId=teaching-b&versionId=teaching-b-v1');
   const metric = result.report.transfer;
   assert(metric.numerator === 1 && metric.denominator === 1 && metric.exclusionCount === 1,
          'expected one cross-course correct answer and one other-concept exclusion');
   assert(metric.exclusions[0].reason === 'no_qualified_concept_baseline', 'different concept exclusion');
   result.sources = await get('/teaching/evidence?lessonId=teaching-b&versionId=teaching-b-v1');
   const source = result.sources.find(item => item.id === metric.evidenceIds[0]);
   assert(source?.contextGroupId === 'riverside-navigation' && !!source.baselineAttemptId, 'transfer provenance');
   const baselines = await get('/teaching/evidence?lessonId=teaching-a&versionId=teaching-a-v1');
   result.baseline = baselines.find(item => item.id === source.baselineAttemptId);
   assert(result.baseline?.contextGroupId === 'repair-room', 'baseline is from a different course and context');
   await page.goto(base + '/reports');
   await page.getByRole('heading',{name:'五层学习证据',exact:true}).waitFor();
   const layer = page.locator('section').filter({has:page.getByRole('heading',{name:'跨情境迁移证据',exact:true})}).last();
   await layer.getByText('1 / 1 · 样本 n=1',{exact:true}).waitFor();
   await layer.getByText('分母、证据与排除项',{exact:true}).click();
   await layer.getByText('证据ID：'+source.id,{exact:true}).waitFor();
   await page.getByRole('button',{name:'查看原始客观来源（每页50条）'}).click();
   const detail = page.locator('p').filter({hasText:source.id}).filter({has:page.getByRole('link',{name:'teaching-b / teaching-b-v1'})});
   await detail.getByRole('link').waitFor();
   await page.screenshot({path:'output/playwright/phase10f/r1-transfer.png'});
   await detail.getByRole('link').click();
   await page.waitForURL('**/lesson/teaching-b?version=teaching-b-v1&tab=quiz');
   await page.getByText('浏览位置已保存 · 不计练习完成',{exact:true}).waitFor();
   result.checkpoint = await get('/study/version-resume?lessonId=teaching-b&versionId=teaching-b-v1');
   const writing = {lessonId:'teaching-b', versionId:'teaching-b-v1', text:'The cyclist passed because the pupils moved aside.'};
   const draft = await write('/writing/draft',{...writing,rowVersion:0},'PUT');
   const revision = await write('/writing/revisions',{...writing,draftVersion:draft.rowVersion,eventId:crypto.randomUUID()});
   result.instance = await write('/teaching/instances/'+result.instance.id+'/evidence',
       {taskId:'plan-b-writing',expectedVersion:1,writingRevisionId:revision.id,eventId:crypto.randomUUID()});
   assert(result.instance.numerator === 1, 'old instance must contain actual progress before publish');
   result.revision = revision.id;
   await page.goto(base + '/lesson/teaching-b?version=teaching-b-v1&tab=text');
   const player = page.getByRole('region',{name:'音频播放器'});
   await page.getByRole('button',{name:'选择并播放句子 1',exact:true}).click();
   await page.waitForFunction(() => {
     const audio = document.querySelector('audio');
     return audio && !audio.paused && audio.currentTime > 0.35;
   });
   const savedOffset = page.waitForResponse(response => {
     const request = response.request();
     return request.method() === 'POST' && request.url().endsWith('/study/version-resume') &&
       response.ok() && request.postDataJSON()?.checkpoint?.positionMs >= 350;
   });
   await player.getByRole('button',{name:'暂停播放'}).click();
   await savedOffset;
   await page.getByText('浏览位置已保存 · 不计练习完成',{exact:true}).waitFor();
   result.checkpoint = await get('/study/version-resume?lessonId=teaching-b&versionId=teaching-b-v1');
   assert(result.checkpoint.positionMs >= 350 && result.checkpoint.playbackMode === 'segment',
          'V1 persisted a nonzero segment offset');
 } else {
   result.old = await plan('teaching-b','teaching-b-v1');
   result.current = await plan('teaching-b','teaching-b-v2');
   assert(result.old.id !== result.current.id, 'V2 must own a separate instance');
   assert(result.old.denominator !== result.current.denominator, 'V2 fixture changes required denominator');
   result.writing = await get('/writing?lessonId=teaching-b&versionId=teaching-b-v1');
   result.newWriting = await get('/writing?lessonId=teaching-b&versionId=teaching-b-v2');
   result.checkpoint = await get('/study/version-resume?lessonId=teaching-b&versionId=teaching-b-v1');
   result.oldReport = await get('/teaching/reports?lessonId=teaching-b&versionId=teaching-b-v1');
   result.newReport = await get('/teaching/reports?lessonId=teaching-b&versionId=teaching-b-v2');
   assert(result.oldReport.transfer.denominator === 1 && result.newReport.transfer.denominator === 0,
          'attempts remain scoped to V1 after publish and API restart');
   await page.goto(base + '/lesson/teaching-b?version=teaching-b-v1&tab=text');
   await page.getByRole('slider',{name:'当前句播放进度'}).waitFor();
   await page.waitForFunction(saved => {
     const audio = document.querySelector('audio');
     return audio && audio.readyState >= 1 && Math.abs(audio.currentTime - saved / 1000) < 0.15;
   }, result.checkpoint.positionMs);
   await page.reload();
   await page.waitForFunction(saved => {
     const audio = document.querySelector('audio');
     return audio && audio.readyState >= 1 && Math.abs(audio.currentTime - saved / 1000) < 0.15;
   }, result.checkpoint.positionMs);
   await page.goto(base + '/lesson/teaching-b?version=teaching-b-v2&tab=text');
   await page.getByText('浏览位置已保存 · 不计练习完成',{exact:true}).waitFor();
   result.newCheckpoint = await get('/study/version-resume?lessonId=teaching-b&versionId=teaching-b-v2');
   assert(!result.newCheckpoint.positionMs && !result.newCheckpoint.playingSentenceId,
          'V2 did not inherit the V1 track offset');
   await page.screenshot({path:'output/playwright/phase10f/r1-version-coexistence.png'});
 }
 return result;
}
