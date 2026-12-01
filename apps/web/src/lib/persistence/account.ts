export const legacyAccount = '00000000-0000-4000-8000-000000000001';
let accountId: string | null = null;
export function setAccount(id: string) { accountId = id; }
export function currentAccount() { return accountId; }
export function databaseName() {
  if (!accountId) throw new Error('请先验证学习账户');
  return accountId === legacyAccount ? 'northstar-learning-v1' : `northstar-learning-v1:${accountId}`;
}
export function legacyDraft(key: string) {
  return accountId === legacyAccount ? localStorage.getItem(key) ?? '' : '';
}
