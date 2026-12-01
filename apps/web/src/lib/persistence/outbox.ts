import { request } from '../api/catalog';
import { read, write, remove } from './db';
import { requireAccount } from './account';
export type Command = { accountId: string; eventId: string; path: string; body: Record<string, unknown> };
export const commandHeaders = { 'Content-Type': 'application/json', 'X-Northstar-Request': 'local-workspace' };
export async function pendingCommand(key: string) {
  const accountId = requireAccount();
  const stored = await read<Command>('outbox', key);
  // Old commands in an already account-scoped database inherit that database's owner.
  return stored && { ...stored, accountId: stored.accountId ?? accountId };
}
export async function enqueue(key: string, path: string, payload: Record<string, unknown>) {
  const command: Command = { accountId: requireAccount(), eventId: crypto.randomUUID(), path, body: { ...payload, clientOccurredAt: new Date().toISOString() } };
  command.body = { ...command.body, eventId: command.eventId };
  await write('outbox', key, command, true); return command;
}
export async function deliver<T>(key: string, command: Command): Promise<T> {
  if (command.accountId !== requireAccount()) throw new Error('待提交记录属于其他账户');
  const response = await request<T>(command.path, { method: 'POST', headers: commandHeaders, body: JSON.stringify(command.body) });
  await remove('outbox', key, command.eventId); return response;
}
