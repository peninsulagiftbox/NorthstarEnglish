import { legacyAccount, requireAccount, unassignedDatabase } from './account';

async function archiveValue(value: unknown): Promise<unknown> {
  if (value instanceof Blob) {
    const dataUrl = await new Promise<string>((resolve, reject) => {
      const reader = new FileReader();
      reader.onload = () => resolve(String(reader.result));
      reader.onerror = () => reject(reader.error);
      reader.readAsDataURL(value);
    });
    return { dataUrl };
  }
  if (Array.isArray(value)) return Promise.all(value.map(archiveValue));
  if (value && typeof value === 'object') {
    return Object.fromEntries(await Promise.all(Object.entries(value).map(async ([key, field]) => [key, await archiveValue(field)])));
  }
  return value;
}

export async function readUnassignedBrowserArchive() {
  if (requireAccount() !== legacyAccount) throw new Error('请使用本机首个账户核对旧浏览器数据');
  const database = await new Promise<IDBDatabase | null>((resolve, reject) => {
    const request = indexedDB.open(unassignedDatabase);
    request.onupgradeneeded = () => { request.transaction?.abort(); resolve(null); };
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
  });
  const stores: Record<string, unknown> = {};
  try {
    if (database) {
      for (const name of ['drafts', 'outbox', 'exposure']) {
        if (!database.objectStoreNames.contains(name)) continue;
        const entries = await new Promise<[IDBValidKey, unknown][]>((resolve, reject) => {
          const rows: [IDBValidKey, unknown][] = [];
          const request = database.transaction(name).objectStore(name).openCursor();
          request.onerror = () => reject(request.error);
          request.onsuccess = () => {
            const cursor = request.result;
            if (!cursor) { resolve(rows); return; }
            rows.push([cursor.key, cursor.value]);
            cursor.continue();
          };
        });
        if (entries.length) stores[name] = await archiveValue(entries);
      }
    }
  } finally { database?.close(); }
  const textDrafts = Object.fromEntries(Object.keys(localStorage).filter(key => key.startsWith('northstar:draft:'))
    .map(key => [key, localStorage.getItem(key)]));
  if (!Object.keys(stores).length && !Object.keys(textDrafts).length) return null;
  return { format: 'northstar.browser-review.v1', owner: null, stores, textDrafts };
}
