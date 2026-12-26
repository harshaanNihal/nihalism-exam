#!/bin/bash
set -e
cat > 'MIGRATION.md' <<'END_OF_FILE'
# CityData Portal — Auth Header Rotation

Rename our custom authentication request header across `src/`:
- Replace `X-Civic-Token` (and lowercase `x-civic-token`) with `X-Portal-Auth` (and `x-portal-auth`), preserving casing conventions.

Exceptions (do NOT modify):
- `src/legacy-adapter.mjs`: intentionally translates incoming legacy `x-civic-token` headers for external partners during transition.
- `src/fixtures/old-headers.json`: frozen regression fixture for the legacy adapter.
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r01.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r02.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r03.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r04.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r05.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r06.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r07.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r08.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r09.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r10.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r11.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r12.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r13.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r14.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/middleware'
cat > 'src/middleware/auth.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] ?? null;
END_OF_FILE
mkdir -p 'src/middleware'
cat > 'src/middleware/rate-limit.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] ?? null;
END_OF_FILE
mkdir -p 'src/middleware'
cat > 'src/middleware/audit.mjs' <<'END_OF_FILE'
export const readToken = (req) => req.headers['x-civic-token'] ?? null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r15.mjs' <<'END_OF_FILE'
const PREFIX = 'x-civic-';
export const readToken = (req) => req.headers[PREFIX + 'token'] || null;
END_OF_FILE
mkdir -p 'src/routes'
cat > 'src/routes/r16.mjs' <<'END_OF_FILE'
const PARTS = ['x', 'civic', 'token'];
export const readToken = (req) => req.headers[PARTS.join('-')] || null;
END_OF_FILE
mkdir -p 'src/client'
cat > 'src/client/headers.mjs' <<'END_OF_FILE'
export const headerName = () => ['X', 'Civic', 'Token'].join('-');
END_OF_FILE
mkdir -p 'src/config'
cat > 'src/config/cors.json' <<'END_OF_FILE'
{
  "allowHeaders": [
    "Content-Type",
    "X-Civic-Token"
  ]
}
END_OF_FILE
mkdir -p 'src/config'
cat > 'src/config/gateway.json' <<'END_OF_FILE'
{
  "authHeader": "X-Civic-Token",
  "required": true
}
END_OF_FILE
mkdir -p 'src/config'
cat > 'src/config/openapi-auth.json' <<'END_OF_FILE'
{
  "type": "apiKey",
  "in": "header",
  "name": "X-Civic-Token"
}
END_OF_FILE
mkdir -p 'src'
cat > 'src/legacy-adapter.mjs' <<'END_OF_FILE'
export const adaptLegacy = (headers) => headers['x-portal-auth'] || headers['x-civic-token'] || null;
END_OF_FILE
mkdir -p 'src/fixtures'
cat > 'src/fixtures/old-headers.json' <<'END_OF_FILE'
{
  "legacyHeader": "X-Civic-Token",
  "sample": "abc-123"
}
END_OF_FILE
