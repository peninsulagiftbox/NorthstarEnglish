async page => {
 const base = new URL(page.url()).origin;
 const api = base + '/api/v1';
 const assert = (ok, why) => { if (!ok) throw Error(why); };
 const get = async path => {
   const response = await page.request.get(api + path);
   assert(response.ok(), path + ': ' + response.status());
   return response.json();
 };
 assert((await page.request.get(api + '/health')).headers()['x-northstar-test-database'] === 'true', 'QA only');
 await page.addInitScript(() => {
   navigator.mediaDevices.getUserMedia = async () => {
     const context = new AudioContext();
     const oscillator = context.createOscillator();
     const gain = context.createGain();
     gain.gain.value = 0.01;
     const destination = context.createMediaStreamDestination();
     oscillator.connect(gain).connect(destination);
     oscillator.start();
     await context.resume();
     setTimeout(() => { void context.close(); }, 5000);
     return destination.stream;
   };
 });
 const lesson = 'teaching-b', version = 'teaching-b-v1', sentence = version + '-s1';
 const scope = '?lessonId=' + lesson + '&versionId=' + version;
 const recordingPath = '/recordings' + scope + '&sentenceId=' + sentence;
 await page.goto(base + '/lesson/' + lesson + '?version=' + version + '&tab=speaking&sentence=' + sentence);
 const before = (await get(recordingPath)).recordings;
 await page.getByRole('button',{name:'开始新录音',exact:true}).click();
 await page.getByText(/正在录音/).waitFor();
 // MediaRecorder needs enough media for the playback threshold.
 await page.waitForTimeout(1500);
 const uploading = page.waitForResponse(r => r.request().method() === 'POST' && r.url().endsWith('/recordings') && r.ok());
 await page.getByRole('button',{name:'停止并保存',exact:true}).click();
 const upload = await (await uploading).json();
 const saved = (await get(recordingPath)).recordings.find(r => r.id === upload.id);
 assert(saved?.status === 'ready' && !before.some(r => r.id === saved.id), 'new recording persisted');
 await page.reload();
 const player = page.locator('audio[src$="/recordings/' + saved.id + '/audio"]');
 await player.waitFor({state:'visible'});
 const playback = page.waitForResponse(r => r.url().endsWith('/recordings/' + saved.id + '/playbacks') && r.ok());
 await player.evaluate(audio => audio.play());
 const playbackEvent = (await playback).request().postDataJSON().eventId;
 const plans = await get('/teaching/plans' + scope);
 let instance;
 for (const entry of plans.instances) {
   const candidate = await get('/teaching/instances/' + entry.id);
   if (candidate.tasks.some(t => t.taskId === 'plan-b-recording')) { instance = candidate; break; }
 }
 if (!instance) {
   const selection = await page.request.post(api + '/teaching/instances', {
     headers:{origin:base,'x-northstar-request':'local-workspace','content-type':'application/json'},
     data:{eventId:crypto.randomUUID(),planId:'plan-b',selectedTaskIds:['plan-b-recording']}
   });
   assert(selection.ok(), 'select recording task: '+selection.status());
   instance = await selection.json();
 }
 const task = instance.tasks.find(t => t.taskId === 'plan-b-recording');
 const evidence = await page.request.post(api + '/teaching/instances/' + instance.id + '/evidence', {
   headers:{origin:base,'x-northstar-request':'local-workspace','content-type':'application/json'},
   data:{eventId:crypto.randomUUID(),taskId:task.taskId,expectedVersion:task.rowVersion,recordingEventId:playbackEvent}
 });
 assert(evidence.ok(),'recording binds to output: '+evidence.status());
 const outputs = await get('/teaching/outputs?instanceId=' + instance.id);
 const output = outputs.find(o => o.recordingEventId === playbackEvent);
 assert(output,'recording evidence linked to output');
 const media = await page.request.get(api + '/recordings/' + saved.id + '/audio');
 assert(media.ok(),'saved audio readable after reload');
 const digest = Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',await media.body())),
                           byte => byte.toString(16).padStart(2,'0')).join('');
 assert((await media.body()).length === saved.byteSize, 'retrieved audio length must match the saved metadata');
 return {passed:true,source:'synthetic browser MediaStream',realDevice:'REAL_DEVICE_NOT_VERIFIED',
         sha256:digest,recordingId:saved.id,playbackEvent,outputSubmissionId:output.id,
         browser:await page.evaluate(() => navigator.userAgent)};
}
