#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "harborbooks-db",
  "private": true,
  "type": "module"
}
END_OF_FILE
mkdir -p 'db/migrations'
cat > 'db/migrations/001_init.sql' <<'END_OF_FILE'
CREATE TABLE accounts (id INT PRIMARY KEY, name TEXT);
END_OF_FILE
mkdir -p 'db/migrations'
cat > 'db/migrations/002_accounts.sql' <<'END_OF_FILE'
ALTER TABLE accounts ADD COLUMN balance INT DEFAULT 0;
END_OF_FILE
mkdir -p 'db/migrations'
cat > 'db/migrations/003_ledger.sql' <<'END_OF_FILE'
CREATE TABLE ledger (id INT PRIMARY KEY, account_id INT);
END_OF_FILE
mkdir -p 'db/seeds'
cat > 'db/seeds/dev.sql' <<'END_OF_FILE'
INSERT INTO accounts (id, name) VALUES (1, 'Operating');
END_OF_FILE
mkdir -p 'src'
cat > 'src/ledger.mjs' <<'END_OF_FILE'
export const VERSION = 'v1';
END_OF_FILE
