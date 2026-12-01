import { request } from './catalog.ts';
import type { Checkpoint, Resume } from './catalog.ts';
import { read, write, remove } from '../persistence/db.ts';
type Pending = { eventId: string; expectedVersion: number; checkpoint: Checkpoint };
function key(version: string) {
  let tab = sessionStorage.getItem('northstar-resume-tab');
  if (!tab) { tab = crypto.randomUUID(); sessionStorage.setItem('northstar-resume-tab', tab); }
  return `version-resume:${version}:${tab}`;
}
async function replay(storageKey: string, pending: Pending) {
  const result = await request<{ rowVersion: number }>('/study/version-resume', { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-Northstar-Request': 'local-workspace' }, body: JSON.stringify(pending) });
  await remove('outbox', storageKey, pending.eventId); return result;
}
export async function getVersionResume(lesson: string, version: string) {
  const storageKey = key(version), pending = await read<Pending>('outbox', storageKey);
  if (pending) await replay(storageKey, pending);
  return request<Resume | null>(`/study/version-resume?lessonId=${encodeURIComponent(lesson)}&versionId=${encodeURIComponent(version)}`);
}
export async function saveVersionResume(checkpoint: Checkpoint, revision: number) {
  const storageKey = key(checkpoint.versionId);
  const old = await read<Pending>('outbox', storageKey);
  if (old) throw new Error('本机仍有待确认的位置，重新载入后用原事件重试；尚未声明数据库已保存。');
  const pending: Pending = { eventId: crypto.randomUUID(), expectedVersion: revision, checkpoint };
  await write('outbox', storageKey, pending, true);
  return replay(storageKey, pending);
}
