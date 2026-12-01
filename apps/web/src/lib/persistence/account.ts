export const legacyAccount = '00000000-0000-4000-8000-000000000001';
export const unassignedDatabase = 'northstar-learning-v1';
let accountId: string | null = null;

export function setAccount(id: string) {
  if (accountId && accountId !== id) throw new Error('账户变更后需要重新载入页面');
  accountId = id;
}

export function currentAccount() { return accountId; }

export function requireAccount() {
  if (!accountId) throw new Error('请先验证学习账户');
  return accountId;
}

export function databaseName() { return `${unassignedDatabase}:${requireAccount()}`; }
