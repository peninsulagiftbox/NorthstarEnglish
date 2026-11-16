import { createRequire } from 'node:module';

const [runtime, name, base] = process.argv.slice(2);
const browsers = createRequire(runtime)('playwright');
console.log(name + " launch");
const browser = await browsers[name].launch({ timeout: 10000 });
try {
  const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
  page.setDefaultTimeout(8000);
  page.setDefaultNavigationTimeout(10000);
  console.log(name + " open isolated page");
  const health = await page.request.get(base + '/api/v1/health');
  if (health.headers()['x-northstar-test-database'] !== 'true') throw Error('isolated server required');
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  await page.goto(base + '/learning-plan?lessonId=teaching-b&versionId=teaching-b-v1');
  await page.getByRole('heading', { name: '教学计划与独立评量' }).waitFor();
  await page.getByText(/必需任务 \d/).waitFor();
  console.log(name + ' plan rendered');
  await page.getByRole('link', { name: '进入六Tab工作台与输出任务' }).click();
  await page.getByRole('tab', { name: '写作', exact: true }).waitFor();
  await page.getByText('浏览位置已保存 · 不计练习完成', { exact: true }).waitFor();
  await page.getByRole('tab', { name: '写作', exact: true }).click();
  await page.getByRole('button', { name: '保存新版本', exact: true }).waitFor();
  console.log(name + ' writing rendered');
  await page.goto(base + '/reports');
  await page.getByRole('heading', { name: '五层学习证据', exact: true }).waitFor();
  await page.getByRole('button', { name: '查看原始客观来源（每页50条）' }).click();
  await page.locator('p').filter({ has: page.getByRole('link', { name: 'teaching-b / teaching-b-v1' }) }).first().waitFor();
  if (errors.length) throw Error(errors.join('\n'));
  await page.screenshot({ path: 'output/playwright/phase10f/r1-' + name + '-smoke.png' });
  console.log(JSON.stringify({ passed: true, engine: name, version: browser.version(), scope: 'plan, lesson, resume, writing, report, evidence detail', userAgent: await page.evaluate(() => navigator.userAgent) }));
} finally {
  await browser.close();
}
