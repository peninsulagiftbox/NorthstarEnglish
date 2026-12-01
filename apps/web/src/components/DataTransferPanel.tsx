'use client';
import { useState } from 'react';
import { request } from '@/lib/api/catalog';
import { currentAccount, legacyAccount } from '@/lib/persistence/account';
import { readUnassignedBrowserArchive } from '@/lib/persistence/legacyRecovery';
import { Button, Card, Message } from './ui/Primitives';

type Preview = { tableCounts: Record<string, number>; warning: string };

function downloadJson(filename: string, value: unknown) {
  const url = URL.createObjectURL(new Blob([JSON.stringify(value, null, 2)], { type: 'application/json' }));
  const link = document.createElement('a');
  link.href = url;
  link.download = filename;
  link.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

export function DataTransferPanel() {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [preview, setPreview] = useState<Preview | null>(null);
  const [reviewArchive, setReviewArchive] = useState(false);

  async function run(action: () => Promise<void>) {
    setBusy(true); setError(''); setNotice('');
    try { await action(); } catch (error) { setError(error instanceof Error ? error.message : '处理失败'); }
    finally { setBusy(false); }
  }

  return <Card className="data-transfer-card">
    <div className="section-heading data-transfer-header"><h2>学习记录与备份</h2></div>
    <p>学习 JSON 包含当前账户的服务端记录，可查阅与检查格式。它含原始作答，请妥善保管。</p>
    <p>完整备份包含所有本机账户、学习记录、课程和已保存录音。使用 <code>scripts/g3/Backup.command</code> 创建备份，使用 <code>scripts/g3/Restore.command</code> 恢复到独立实例。备份开始后服务会停止。</p>
    {error && <Message error>{error}</Message>}{notice && <Message>{notice}</Message>}
    <div className="settings-card-footer data-transfer-actions">
      <label className="data-transfer-file">选择学习 JSON 检查格式 <input aria-label="选择恢复 JSON" type="file" accept="application/json,.json" disabled={busy} onChange={event => {
        const file = event.target.files?.[0]; event.target.value = ''; setPreview(null);
        if (!file) return;
        void run(async () => {
          if (file.size > 32 * 1024 * 1024) throw new Error('文件超过 32 MiB，未读取。');
          const body = JSON.parse(await file.text());
          setPreview(await request<Preview>('/data/import-preview', { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-Northstar-Request': 'local-workspace' }, body: JSON.stringify(body) }));
        });
      }} /></label>
      <Button disabled={busy} onClick={() => void run(async () => {
        downloadJson(`northstar-${new Date().toISOString().replaceAll(':', '-')}.json`, await request('/data/export'));
        setNotice('学习 JSON 已交给浏览器下载，请核对文件。');
      })}>导出学习 JSON</Button>
    </div>
    {preview && <div role="status"><h3>格式预检通过</h3><p>{preview.warning}</p><p>共 {Object.keys(preview.tableCounts).length} 张表，{Object.values(preview.tableCounts).reduce((a, b) => a + b, 0)} 条记录。</p></div>}
    {currentAccount() === legacyAccount && <details onToggle={event => setReviewArchive(event.currentTarget.open)}>
      <summary>核对旧浏览器草稿和待发送记录</summary>
      {reviewArchive && <><p>只有你能确认这些旧数据的归属。下载后在本机核对，可手动复制属于你的草稿。待发送记录保留供核对。</p>
        <Button disabled={busy} onClick={() => void run(async () => {
          const archive = await readUnassignedBrowserArchive();
          if (!archive) { setNotice('此浏览器没有旧的无归属记录。'); return; }
          downloadJson('northstar-unassigned-browser-archive.json', archive);
          setNotice('旧浏览器归档已交给浏览器下载，请在本机核对。');
        })}>下载旧浏览器归档</Button></>}
    </details>}
  </Card>;
}
