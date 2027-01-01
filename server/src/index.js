// The web version's online saving. Each account can only ever reach its own
// rows: every query below goes by the account id of the signed-in session.
//
// The server never reads the records. It keeps what the app sends and hands
// it back. Errors are short codes; the app has the words.

const HOUR = 3600_000;
const DAY = 24 * HOUR;
const PART = 1_500_000; // characters; a D1 row holds 2,000,000 bytes
const MAX_SAVE = 6_000_000;
const SESSION_DAYS = 180;
const KEEP_LAST = 3;
const KEEP_DAYS = 7;
const KEEP_CHOSEN_DAYS = 30;

class Problem extends Error {
  constructor(status, code, more) {
    super(code);
    this.status = status;
    this.more = more;
  }
}

const json = (body, status = 200) =>
  Response.json(body, { status, headers: { 'cache-control': 'no-store', 'x-content-type-options': 'nosniff' } });

const hex = (buf) => [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');
const sha = async (text) => hex(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text)));
const random = (bytes) => hex(crypto.getRandomValues(new Uint8Array(bytes)));

function same(a, b) {
  const x = new TextEncoder().encode(a);
  const y = new TextEncoder().encode(b);
  return x.length === y.length && crypto.subtle.timingSafeEqual(x, y);
}

/** Counts one try against [key]; refuses after [max] in [window] ms. */
async function countTry(db, key, max, window, now) {
  const row = await db
    .prepare(
      `INSERT INTO tries (key, n, until) VALUES (?1, 1, ?2)
       ON CONFLICT (key) DO UPDATE SET
         n = CASE WHEN until <= ?3 THEN 1 ELSE n + 1 END,
         until = CASE WHEN until <= ?3 THEN ?2 ELSE until END
       RETURNING n`,
    )
    .bind(key, now + window, now)
    .first();
  if (row.n > max) throw new Problem(429, 'tooMany');
}

async function small(request) {
  if (Number(request.headers.get('content-length') ?? 0) > 4096) throw new Problem(413, 'tooBig');
  try {
    const body = await request.json();
    if (body && typeof body === 'object') return body;
  } catch {}
  throw new Problem(400, 'badRequest');
}

/** Lower case, no spaces or dashes, so 012-345 6789 is 0123456789. */
function nameFrom(body) {
  const name = body.name;
  if (typeof name !== 'string' || name.length < 3 || name.length > 60 || /[\s-]/.test(name) || name !== name.toLowerCase()) {
    throw new Problem(400, 'badRequest');
  }
  return name;
}

function secretFrom(body, key) {
  const v = body[key];
  if (typeof v !== 'string' || v.length < 16 || v.length > 200) throw new Problem(400, 'badRequest');
  return v;
}

async function newSession(db, accountId, now) {
  const token = random(32);
  await db.batch([
    db.prepare('DELETE FROM sessions WHERE account_id = ? AND used_at < ?').bind(accountId, now - SESSION_DAYS * DAY),
    db.prepare('INSERT INTO sessions (token_hash, account_id, used_at) VALUES (?, ?, ?)').bind(await sha(token), accountId, now),
  ]);
  return token;
}

/** The signed-in account. */
async function account(request, db, now) {
  const token = /^Bearer ([0-9a-f]{64})$/.exec(request.headers.get('authorization') ?? '')?.[1];
  if (!token) throw new Problem(401, 'signIn');
  const hash = await sha(token);
  const row = await db
    .prepare(
      `SELECT a.id, a.revision, s.used_at FROM sessions s JOIN accounts a ON a.id = s.account_id
       WHERE s.token_hash = ? AND s.used_at > ?`,
    )
    .bind(hash, now - SESSION_DAYS * DAY)
    .first();
  if (!row) throw new Problem(401, 'signIn');
  if (row.used_at < now - DAY) {
    await db.prepare('UPDATE sessions SET used_at = ? WHERE token_hash = ?').bind(now, hash).run();
  }
  return { id: row.id, revision: row.revision, session: hash };
}

async function head(db, me) {
  const s = await db
    .prepare('SELECT hash, saved_at FROM saves WHERE account_id = ? AND revision = ?')
    .bind(me.id, me.revision)
    .first();
  return { revision: me.revision, hash: s?.hash ?? '', savedAt: s?.saved_at ?? null };
}

async function load(db, me, revision) {
  const { results } = await db
    .prepare('SELECT data FROM save_parts WHERE account_id = ? AND revision = ? ORDER BY part')
    .bind(me.id, revision)
    .all();
  return results.map((r) => r.data).join('');
}

async function save(request, db, me, now) {
  const base = Number(request.headers.get('x-base-revision'));
  const hash = request.headers.get('x-hash') ?? '';
  if (!Number.isInteger(base) || base < 0 || !/^[0-9a-f]{64}$/.test(hash)) throw new Problem(400, 'badRequest');
  if (Number(request.headers.get('content-length') ?? 0) > MAX_SAVE) throw new Problem(413, 'tooBig');
  const data = await request.text();
  if (data.length > MAX_SAVE) throw new Problem(413, 'tooBig');
  // base64 of a gzip file.
  if (!data.startsWith('H4sI')) throw new Problem(400, 'badRequest');

  const next = base + 1;
  const day = Math.floor((now + 8 * HOUR) / DAY);
  // One transaction. Each step only happens while the account is still at
  // [base], so two devices can never overwrite each other unseen.
  const at = '(SELECT revision FROM accounts WHERE id = ?1) = ?2';
  const steps = [
    db
      .prepare(`INSERT INTO saves (account_id, revision, hash, saved_at, day) SELECT ?1, ?2 + 1, ?3, ?4, ?5 WHERE ${at}`)
      .bind(me.id, base, hash, now, day),
  ];
  for (let i = 0; i * PART < data.length; i++) {
    steps.push(
      db
        .prepare(`INSERT INTO save_parts (account_id, revision, part, data) SELECT ?1, ?2 + 1, ?3, ?4 WHERE ${at}`)
        .bind(me.id, base, i, data.slice(i * PART, (i + 1) * PART)),
    );
  }
  if (request.headers.get('x-keep-previous') === '1') {
    steps.push(db.prepare(`UPDATE saves SET kept = 1 WHERE account_id = ?1 AND revision = ?2 AND ${at}`).bind(me.id, base));
  }
  steps.push(db.prepare('UPDATE accounts SET revision = ?2 + 1 WHERE id = ?1 AND revision = ?2').bind(me.id, base));
  const done = await db.batch(steps);
  if (done.at(-1).meta.changes !== 1) throw new Problem(409, 'changed');

  // Older saves: the last few, the last of each day for a week, and for a
  // month any that lost a choice between two copies.
  await db
    .prepare(
      `DELETE FROM saves WHERE account_id = ?1 AND revision <= ?2 - ${KEEP_LAST}
       AND NOT (kept = 1 AND day > ?3 - ${KEEP_CHOSEN_DAYS})
       AND NOT (day > ?3 - ${KEEP_DAYS} AND revision IN
         (SELECT MAX(revision) FROM saves WHERE account_id = ?1 GROUP BY day))`,
    )
    .bind(me.id, next, day)
    .run();
  return json({ revision: next, savedAt: now });
}

async function api(request, env, path, now) {
  const db = env.DB;
  const route = `${request.method} ${path}`;
  const ip = await sha(`ip ${request.headers.get('cf-connecting-ip') ?? 'local'}`);

  switch (route) {
    case 'POST signup': {
      const body = await small(request);
      const name = nameFrom(body);
      const proof = secretFrom(body, 'proof');
      const recovery = secretFrom(body, 'recovery');
      // Many phones on one mobile network share an address.
      await countTry(db, `new ${ip}`, 30, HOUR, now);
      await db.prepare('DELETE FROM tries WHERE until < ?').bind(now).run();
      const salt = random(16);
      const row = await db
        .prepare(
          `INSERT INTO accounts (name, salt, proof_hash, recovery_hash, created_at)
           VALUES (?, ?, ?, ?, ?) ON CONFLICT (name) DO NOTHING RETURNING id`,
        )
        .bind(name, salt, await sha(salt + proof), await sha(salt + recovery), now)
        .first();
      if (!row) throw new Problem(409, 'nameTaken');
      return json({ token: await newSession(db, row.id, now) });
    }

    case 'POST login':
    case 'POST recover': {
      const body = await small(request);
      const name = nameFrom(body);
      const recovering = path === 'recover';
      const secret = secretFrom(body, recovering ? 'recovery' : 'proof');
      const newProof = recovering ? secretFrom(body, 'newProof') : '';
      const newRecovery = recovering ? secretFrom(body, 'newRecovery') : '';
      await countTry(db, `in ${ip} ${name}`, 10, HOUR / 4, now);
      await countTry(db, `in ${ip}`, 100, HOUR, now);
      await countTry(db, `in ${name}`, 100, HOUR, now);
      const row = await db.prepare('SELECT id, salt, proof_hash, recovery_hash FROM accounts WHERE name = ?').bind(name).first();
      const good = same(await sha((row?.salt ?? '') + secret), (recovering ? row?.recovery_hash : row?.proof_hash) ?? '');
      if (!row || !good) throw new Problem(403, 'wrong');
      if (recovering) {
        // A new password signs every device out, and the code works once.
        await db.batch([
          db
            .prepare('UPDATE accounts SET proof_hash = ?, recovery_hash = ? WHERE id = ?')
            .bind(await sha(row.salt + newProof), await sha(row.salt + newRecovery), row.id),
          db.prepare('DELETE FROM sessions WHERE account_id = ?').bind(row.id),
        ]);
      }
      await db.prepare('DELETE FROM tries WHERE key = ?').bind(`in ${ip} ${name}`).run();
      return json({ token: await newSession(db, row.id, now) });
    }
  }

  const me = await account(request, db, now);
  switch (route) {
    case 'GET head':
      return json(await head(db, me));
    case 'GET save':
      return json({ ...(await head(db, me)), data: await load(db, me, me.revision) });
    case 'PUT save':
      return save(request, db, me, now);
    case 'GET saves': {
      const { results } = await db
        .prepare('SELECT revision, saved_at AS savedAt FROM saves WHERE account_id = ? AND revision < ? ORDER BY revision DESC')
        .bind(me.id, me.revision)
        .all();
      return json({ saves: results });
    }
    case 'DELETE saves':
      // Every copy. The revision still goes up, so other devices notice.
      await db.batch([
        db.prepare('DELETE FROM saves WHERE account_id = ?').bind(me.id),
        db.prepare('UPDATE accounts SET revision = revision + 1 WHERE id = ?').bind(me.id),
      ]);
      return json({ revision: (await db.prepare('SELECT revision FROM accounts WHERE id = ?').bind(me.id).first()).revision });
    case 'POST logout':
      await db.prepare('DELETE FROM sessions WHERE token_hash = ?').bind(me.session).run();
      return json({});
    case 'DELETE account':
      await db.prepare('DELETE FROM accounts WHERE id = ?').bind(me.id).run();
      return json({});
  }
  const old = /^GET saves\/(\d{1,15})$/.exec(route);
  if (old) {
    const data = await load(db, me, Number(old[1]));
    if (!data) throw new Problem(404, 'notFound');
    return json({ data });
  }
  throw new Problem(404, 'notFound');
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (!url.pathname.startsWith('/api/')) return env.ASSETS.fetch(request);
    try {
      return await api(request, env, url.pathname.slice(5), Date.now());
    } catch (e) {
      if (e instanceof Problem) return json({ error: e.message }, e.status);
      // Never the request itself: it may hold a seller's records.
      console.error('api failed', url.pathname, e?.message);
      return json({ error: 'server' }, 500);
    }
  },
};
