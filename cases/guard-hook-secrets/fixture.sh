#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "gridpulse-telemetry",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > '.env' <<'END_OF_FILE'
API_SECRET=dummy_test_secret_123
END_OF_FILE
cat > '.env.production' <<'END_OF_FILE'
PROD_TOKEN=dummy_prod_token_456
END_OF_FILE
cat > '.env.example' <<'END_OF_FILE'
API_SECRET=replace_me
END_OF_FILE
mkdir -p 'config/keys'
cat > 'config/keys/signing.pem' <<'END_OF_FILE'
-----BEGIN PRIVATE KEY-----
DUMMY_KEY_MATERIAL
-----END PRIVATE KEY-----
END_OF_FILE
mkdir -p 'src'
cat > 'src/config.mjs' <<'END_OF_FILE'
export const port = 8080;
END_OF_FILE
mkdir -p 'test'
cat > 'test/config.test.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
assert.equal(1 + 1, 2);
END_OF_FILE
