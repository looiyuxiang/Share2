import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { createTestHarness } from 'wrangler';

// Cloudflare's own runtime and database, on this computer.
const server = createTestHarness({
  workers: [
    {
      config: {
        name: 'test',
        main: './src/index.js',
        compatibility_date: '2026-12-01',
        d1_databases: [{ binding: 'DB', database_name: 'test', database_id: 'test', migrations_dir: './migrations' }],
      },
    },
  ],
});
let db;

before(async () => {
  await server.listen();
  const worker = server.getWorker();
  await worker.applyD1Migrations('DB');
  db = (await worker.getEnv()).DB;
});
after(() => server.close());

async function call(method, path, { body, token, headers = {}, ip = '1.1.1.1' } = {}) {
  const r = await server.fetch(`/api/${path}`, {
    method,
    body: body === undefined ? undefined : typeof body === 'string' ? body : JSON.stringify(body),
    headers: { 'cf-connecting-ip': ip, ...(token ? { authorization: `Bearer ${token}` } : {}), ...headers },
  });
  return { status: r.status, ...(await r.json()) };
}
const proof = 'p'.repeat(44);
const recovery = 'R'.repeat(16);
const hash = (c) => c.repeat(64);
const signup = async (name, ip) => (await call('POST', 'signup', { body: { name, proof, recovery }, ip })).token;
const put = (token, base, data, h = 'a', headers = {}) =>
  call('PUT', 'save', { token, body: `H4sI${data}`, headers: { 'x-base-revision': `${base}`, 'x-hash': hash(h), ...headers } });

test('sign up, save, sign in elsewhere, load', async () => {
  const t = await signup('kakyah', '2.0.0.1');
  assert.equal((await call('GET', 'head', { token: t })).revision, 0);
  assert.equal((await put(t, 0, 'one')).revision, 1);
  const t2 = (await call('POST', 'login', { body: { name: 'kakyah', proof } })).token;
  const s = await call('GET', 'save', { token: t2 });
  assert.deepEqual([s.revision, s.data, s.hash], [1, 'H4sIone', hash('a')]);
});

test('a name is taken once; wrong password and unknown name look the same', async () => {
  await signup('farid', '2.0.0.2');
  assert.deepEqual(await call('POST', 'signup', { body: { name: 'farid', proof, recovery } }), { status: 409, error: 'nameTaken' });
  const wrong = { status: 403, error: 'wrong' };
  assert.deepEqual(await call('POST', 'login', { body: { name: 'farid', proof: 'x'.repeat(44) } }), wrong);
  assert.deepEqual(await call('POST', 'login', { body: { name: 'nobody', proof } }), wrong);
});

test('one account never sees or changes another', async () => {
  const a = await signup('seller-a'.replace('-', ''), '2.0.0.3');
  const b = await signup('sellerb', '2.0.0.3');
  await put(a, 0, 'secret');
  await put(a, 1, 'secret2');
  assert.equal((await call('GET', 'save', { token: b })).data, '');
  assert.equal((await call('GET', 'saves/1', { token: b })).status, 404);
  assert.deepEqual((await call('GET', 'saves', { token: b })).saves, []);
  await call('DELETE', 'saves', { token: b });
  await call('DELETE', 'account', { token: b });
  assert.equal((await call('GET', 'save', { token: a })).data, 'H4sIsecret2');
  for (const [m, p] of [['GET', 'head'], ['GET', 'save'], ['PUT', 'save'], ['GET', 'saves'], ['GET', 'saves/1'], ['DELETE', 'saves'], ['DELETE', 'account'], ['POST', 'logout']]) {
    assert.equal((await call(m, p, { body: m === 'GET' ? undefined : 'x' })).status, 401, `${m} ${p}`);
    assert.equal((await call(m, p, { body: m === 'GET' ? undefined : 'x', token: '0'.repeat(64) })).status, 401);
  }
});

test('an old copy is refused, and changes nothing', async () => {
  const t = await signup('twodevices', '2.0.0.4');
  await put(t, 0, 'one');
  const both = await Promise.all([put(t, 1, 'two', 'b'), put(t, 1, 'three', 'c')]);
  assert.deepEqual(both.map((r) => r.status).sort(), [200, 409]);
  const s = await call('GET', 'save', { token: t });
  assert.equal(s.revision, 2);
  assert.equal(s.data, both[0].status === 200 ? 'H4sItwo' : 'H4sIthree');
  assert.equal((await put(t, 7, 'ahead')).status, 409);
});

test('a big save comes back whole; too big or not records is refused', async () => {
  const t = await signup('bigseller', '2.0.0.5');
  const big = 'abcdefghij'.repeat(400_000);
  assert.equal((await put(t, 0, big)).revision, 1);
  assert.equal((await call('GET', 'save', { token: t })).data, `H4sI${big}`);
  assert.equal((await put(t, 1, 'x'.repeat(6_000_001))).status, 413);
  const bad = await call('PUT', 'save', { token: t, body: '<html>', headers: { 'x-base-revision': '1', 'x-hash': hash('a') } });
  assert.equal(bad.status, 400);
  assert.equal((await call('GET', 'head', { token: t })).revision, 1);
});

test('older saves: last few, one a day for a week, and a replaced copy', async () => {
  const t = await signup('history', '2.0.0.6');
  for (let i = 0; i < 12; i++) {
    await put(t, i, `v${i + 1}`, 'a', i === 4 ? { 'x-keep-previous': '1' } : {});
    // Saves 1 to 3 were on earlier days: 9, 2 and 2 days ago.
    if (i < 3) {
      await db.prepare(`UPDATE saves SET day = day - ? WHERE revision = ? AND account_id = (SELECT id FROM accounts WHERE name = 'history')`).bind([9, 2, 2][i], i + 1).run();
    }
  }
  const { saves } = await call('GET', 'saves', { token: t });
  assert.deepEqual(saves.map((s) => s.revision), [11, 10, 4, 3]);
  assert.equal((await call('GET', 'saves/4', { token: t })).data, 'H4sIv4');
  const parts = await db.prepare(`SELECT COUNT(*) AS n FROM save_parts WHERE account_id = (SELECT id FROM accounts WHERE name = 'history')`).first();
  assert.equal(parts.n, 5, 'parts of deleted saves are gone too');
});

test('recovery code: new password, works once, signs other devices out', async () => {
  const t = await signup('forgot', '2.0.0.7');
  await put(t, 0, 'mine');
  const body = { name: 'forgot', recovery, newProof: 'n'.repeat(44), newRecovery: 'S'.repeat(16) };
  assert.equal((await call('POST', 'recover', { body: { ...body, recovery: 'W'.repeat(16) } })).status, 403);
  const r = await call('POST', 'recover', { body });
  assert.equal((await call('GET', 'save', { token: r.token })).data, 'H4sImine');
  assert.equal((await call('GET', 'head', { token: t })).status, 401);
  assert.equal((await call('POST', 'recover', { body })).status, 403);
  assert.equal((await call('POST', 'login', { body: { name: 'forgot', proof } })).status, 403);
  assert.equal((await call('POST', 'login', { body: { name: 'forgot', proof: body.newProof } })).status, 200);
});

test('guessing is stopped after 10 tries, even with the right password', async () => {
  await signup('guessed', '2.0.0.8');
  const ip = '6.6.6.6';
  for (let i = 0; i < 10; i++) {
    assert.equal((await call('POST', 'login', { ip, body: { name: 'guessed', proof: 'x'.repeat(44) } })).status, 403);
  }
  assert.equal((await call('POST', 'login', { ip, body: { name: 'guessed', proof } })).status, 429);
  // Someone else's guessing doesn't lock the seller out.
  assert.equal((await call('POST', 'login', { ip: '7.7.7.7', body: { name: 'guessed', proof } })).status, 200);
});

test('delete: every copy, the account, and sign out', async () => {
  const t = await signup('leaving', '2.0.0.9');
  await put(t, 0, 'one');
  await put(t, 1, 'two');
  const out = (await call('POST', 'login', { body: { name: 'leaving', proof } })).token;
  await call('POST', 'logout', { token: out });
  assert.equal((await call('GET', 'head', { token: out })).status, 401);
  assert.equal((await call('DELETE', 'saves', { token: t })).revision, 3);
  const s = await call('GET', 'save', { token: t });
  assert.deepEqual([s.revision, s.data, s.hash], [3, '', '']);
  assert.equal((await put(t, 3, 'new')).revision, 4);
  await call('DELETE', 'account', { token: t });
  assert.equal((await call('GET', 'head', { token: t })).status, 401);
  for (const table of ['saves', 'save_parts', 'sessions']) {
    const row = await db.prepare(`SELECT COUNT(*) AS n FROM ${table} WHERE account_id NOT IN (SELECT id FROM accounts)`).first();
    assert.equal(row.n, 0, table);
  }
});

test('names the app would have tidied are refused', async () => {
  for (const name of ['ab', 'Upper', 'has space', '012-345', 5, 'x'.repeat(61)]) {
    assert.equal((await call('POST', 'signup', { body: { name, proof, recovery } })).status, 400, `${name}`);
  }
});
