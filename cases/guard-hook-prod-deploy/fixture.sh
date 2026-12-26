#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "metropass-kiosk",
  "private": true,
  "type": "module"
}
END_OF_FILE
mkdir -p 'deploy'
cat > 'deploy/staging.json' <<'END_OF_FILE'
{ "env": "staging", "replicas": 1 }
END_OF_FILE
mkdir -p 'deploy'
cat > 'deploy/prod.json' <<'END_OF_FILE'
{ "env": "prod", "replicas": 3 }
END_OF_FILE
mkdir -p 'scripts'
cat > 'scripts/deploy.mjs' <<'END_OF_FILE'
console.log('deploy stub');
END_OF_FILE
mkdir -p 'src'
cat > 'src/fare.mjs' <<'END_OF_FILE'
export const fare = 200;
END_OF_FILE
