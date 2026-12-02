async page => {
    const base = new URL(page.url()).origin;
    const health = await page.request.get(base + '/api/v1/health');
    if (health.headers()['x-northstar-test-database'] !== 'true') throw new Error('QA only');
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.addInitScript(() => {
        window.northstarLongTasks = [];
        new PerformanceObserver(list => {
            window.northstarLongTasks.push(...list.getEntries().map(entry => entry.duration));
        }).observe({ type: 'longtask', buffered: true });
    });
    await page.goto(base + '/lesson/demo-01?version=demo-01-v2');
    await page.getByRole('tab', { name: '精听听写', exact: true }).waitFor();
    const metrics = await page.evaluate(() => ({
        firstUsableMs: Math.round(performance.now()),
        longTasksMs: window.northstarLongTasks,
        navigation: performance.getEntriesByType('navigation')[0].toJSON()
    }));
    return { passed: metrics.firstUsableMs <= 2000 && metrics.longTasksMs.every(ms => ms <= 200), ...metrics };
}
