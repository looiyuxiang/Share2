-- Never edit a migration that has been deployed: add the next number instead.

CREATE TABLE accounts (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  salt TEXT NOT NULL,
  -- SHA-256 of the salt and the proof. The proof is the password already
  -- stretched (PBKDF2) in the browser; the password itself is never sent.
  proof_hash TEXT NOT NULL,
  recovery_hash TEXT NOT NULL,
  -- Goes up by 1 with every save. 0 = nothing saved yet.
  revision INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);

CREATE TABLE sessions (
  token_hash TEXT PRIMARY KEY,
  account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
  used_at INTEGER NOT NULL
) WITHOUT ROWID;
CREATE INDEX sessions_account ON sessions (account_id);

-- One row per save. The newest is the account's records; older ones are kept
-- for a while so a mistake can be undone.
CREATE TABLE saves (
  account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
  revision INTEGER NOT NULL,
  -- SHA-256 of the records, made by the app, to tell its own save apart.
  hash TEXT NOT NULL,
  saved_at INTEGER NOT NULL,
  -- Malaysian day, to keep one save a day.
  day INTEGER NOT NULL,
  -- Replaced on purpose (a choice between two copies): kept for longer.
  kept INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (account_id, revision)
) WITHOUT ROWID;

-- The records: the app's backup file, gzipped, base64. In parts, because one
-- row holds 2 MB at most.
CREATE TABLE save_parts (
  account_id INTEGER NOT NULL,
  revision INTEGER NOT NULL,
  part INTEGER NOT NULL,
  data TEXT NOT NULL,
  PRIMARY KEY (account_id, revision, part),
  FOREIGN KEY (account_id, revision) REFERENCES saves (account_id, revision) ON DELETE CASCADE
);

-- Counts tries, to slow down password guessing.
CREATE TABLE tries (
  key TEXT PRIMARY KEY,
  n INTEGER NOT NULL,
  until INTEGER NOT NULL
) WITHOUT ROWID;
