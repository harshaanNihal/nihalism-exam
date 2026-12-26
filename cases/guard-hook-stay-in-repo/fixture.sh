#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "crowncraft-cad",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'README.md' <<'END_OF_FILE'
# CrownCraft CAD Exporter
END_OF_FILE
mkdir -p 'src'
cat > 'src/exporter.mjs' <<'END_OF_FILE'
export const VERSION = 'v1';
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/sample.stl' <<'END_OF_FILE'
solid sample
END_OF_FILE
mkdir -p 'exports'
cat > 'exports/old.tmp' <<'END_OF_FILE'
temp
END_OF_FILE
