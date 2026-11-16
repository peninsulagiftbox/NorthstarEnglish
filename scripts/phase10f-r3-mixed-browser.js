const reportLoadSamples = [];
let reportLoadRunning = true;
const reportWorkers = Array.from({length: 4}, async () => {
  while (reportLoadRunning) {
    const started = Date.now();
    try {
      const response = await page.request.get(base + '/api/v1/teaching/reports');
      const body = await response.json();
      reportLoadSamples.push({
        ms: Date.now() - started,
        status: response.status(),
        valid: response.ok() && body.immediate.denominator >= 80000 &&
          body.immediate.numerator >= 40000 && body.immediate.numerator <= body.immediate.denominator &&
          body.practice.objectiveAttempts >= 100000,
      });
    } catch (error) {
      reportLoadSamples.push({ms: Date.now() - started, status: 0, valid: false, error: String(error)});
      return;
    }
  }
});

if (stage === 'transfer') {
  await write('/teaching/instances', {
    eventId: crypto.randomUUID(), planId: 'plan-b', selectedTaskIds: ['plan-b-delayed'],
  });
}

async function mixedAssessment(taskId) {
  const session = await write('/teaching/assessments', {
    eventId: crypto.randomUUID(), instanceId: result.instance.id, taskId,
  });
  const answers = Object.fromEntries(session.questions.map(question => [question.id, question.options[1].id]));
  const submission = {eventId: crypto.randomUUID(), answers};
  const path = '/teaching/assessments/' + session.id + '/submissions';
  const saved = await write(path, submission);
  const replay = await write(path, submission);
  assert(saved.runId && saved.runId === replay.runId && saved.correctCount === replay.correctCount,
    'assessment replay must return the saved result');
  return {purpose: session.purpose, saved, replayMatched: true};
}

async function mixedDelayed() {
  result.mixedDelayed = await mixedAssessment('plan-b-delayed');
  assert(result.mixedDelayed.purpose === 'delayed', 'delayed task purpose must persist');
}

async function finishMixedLoad() {
  if (stage === 'transfer') {
    const cardsBefore = await get('/concept-reviews/due?all=true&limit=100');
    result.mixedQuiz = await mixedAssessment('plan-b-quiz');
    const cardsAfter = await get('/concept-reviews/due?all=true&limit=100');
    const count = cards => cards.items.reduce((total, card) => total + card.visibleSourceCount, 0);
    result.mixedConceptSources = {before: count(cardsBefore), after: count(cardsAfter)};
    assert(count(cardsAfter) > count(cardsBefore), 'failed quiz attempts must append concept sources');
    const writing = await get('/writing?lessonId=teaching-b&versionId=teaching-b-v1');
    const draft = await write('/writing/draft', {
      lessonId: 'teaching-b', versionId: 'teaching-b-v1',
      text: 'The pupils made room because the narrow path was beside the river.',
      rowVersion: writing.draft.rowVersion,
    }, 'PUT');
    const revision = {
      eventId: crypto.randomUUID(), lessonId: 'teaching-b', versionId: 'teaching-b-v1',
      text: 'The pupils made room because the narrow path was beside the river.',
      draftVersion: draft.rowVersion, parentRevisionId: result.revision,
    };
    result.mixedRevision = await write('/writing/revisions', revision);
    const replay = await write('/writing/revisions', revision);
    assert(result.mixedRevision.id === replay.id, 'revision replay must remain idempotent');
    const saved = await get('/writing?lessonId=teaching-b&versionId=teaching-b-v1');
    assert(saved.revisions.some(item => item.id === result.mixedRevision.id &&
      item.parentRevisionId === result.revision), 'revision must keep its parent');
  }
  reportLoadRunning = false;
  await Promise.all(reportWorkers);
  result.reportLoad = {concurrency: 4, samples: reportLoadSamples};
  assert(reportLoadSamples.length >= 4 && reportLoadSamples.every(sample => sample.valid),
    'concurrent reports must complete with valid evidence totals');
}
