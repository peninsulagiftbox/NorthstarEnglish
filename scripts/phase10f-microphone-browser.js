async page => {
    const base = new URL(page.url()).origin;
    const health = await page.request.get(base + '/api/v1/health');
    if (health.headers()['x-northstar-test-database'] !== 'true') throw new Error('QA only');
    const target = 'lessonId=demo-01&versionId=demo-01-v2&sentenceId=demo-01-v2-s05';
    const recordings = async () => (await page.request.get(base + '/api/v1/recordings?' + target)).json();
    await page.addInitScript(() => {
        navigator.mediaDevices.getUserMedia = async () => { throw new DOMException('denied', 'NotAllowedError'); };
    });
    await page.goto(base + '/lesson/demo-01?version=demo-01-v2&tab=speaking&sentence=demo-01-v2-s05');
    const before = (await recordings()).recordings;
    await page.getByRole('button', { name: '开始新录音', exact: true }).click();
    await page.getByRole('alert').filter({ hasText: '权限被拒绝' }).waitFor();
    await page.getByRole('button', { name: '暂时跳过跟读', exact: true }).click();
    await page.getByText('本轮已跳过', { exact: false }).first().waitFor();
    const after = (await recordings()).recordings;
    if (JSON.stringify(before) !== JSON.stringify(after)) throw new Error('Denied access changed recording evidence');
    await page.getByRole('tab', { name: '写作', exact: true }).click();
    await page.getByRole('button', { name: '保存新版本', exact: true }).waitFor();
    return { passed: true, simulatedPermissionDenial: true, recordingCount: after.length, continuedToWriting: true };
}
