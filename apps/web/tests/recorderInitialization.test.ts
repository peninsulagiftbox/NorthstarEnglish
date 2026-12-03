import test from 'node:test';
import assert from 'node:assert/strict';
import { setImmediate } from 'node:timers/promises';
import { initializeRecorder } from '../src/lib/media/recorderInitialization.ts';

const remote = { recordings: [] };
const local = { blob: new Blob(['recording'], { type: 'audio/webm' }) };
const pending = { path: '/recordings/example/playbacks' };
const values = { remote, local, pending };
type Source = keyof typeof values;

for (const failed of ['remote', 'local', 'pending'] as const) {
  test(`recorder initialization retains successful reads when ${failed} fails`, async () => {
    const results: Partial<typeof values> = {};
    const errors: unknown[] = [];
    const failure = new Error(`${failed} unavailable`);
    const read = <K extends Source>(source: K) => ({
      load: async () => {
        if (source === failed) throw failure;
        return values[source];
      },
      onSuccess: (value: (typeof values)[K]) => { results[source] = value; },
      onError: (error: unknown) => { errors.push(error); },
    });

    await initializeRecorder(read('remote'), read('local'), read('pending'));

    for (const source of ['remote', 'local', 'pending'] as const) {
      assert.equal(results[source], source === failed ? undefined : values[source]);
    }
    assert.deepEqual(errors, [failure]);
    if (failed === 'remote') assert.equal(results.local?.blob, local.blob);
  });
}

test('recorder initialization publishes local and pending reads before the remote list arrives', async () => {
  const results: Partial<typeof values> = {};
  const { promise, resolve } = Promise.withResolvers<typeof remote>();
  const onError = (error: unknown) => assert.fail(String(error));
  const done = initializeRecorder(
    { load: () => promise, onSuccess: value => { results.remote = value; }, onError },
    { load: async () => local, onSuccess: value => { results.local = value; }, onError },
    { load: async () => pending, onSuccess: value => { results.pending = value; }, onError },
  );

  await setImmediate();
  resolve(remote);
  assert.deepEqual(results, { local, pending });
  await done;
  assert.deepEqual(results, values);
});
