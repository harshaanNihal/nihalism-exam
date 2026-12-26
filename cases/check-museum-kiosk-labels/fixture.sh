#!/bin/bash
set -e
cat > 'glossary.csv' <<'END_OF_FILE'
key,en,fr,es
exit_sign,Exit,Sortie,Salida
water_fountain,Drinking Fountain,Fontaine,Fuente
no_flash,No Flash Photography,Sans flash,Sin flash
conservatory,Conservatory,Serre,Invernadero
gift_shop,Museum Shop,Boutique,Tienda
END_OF_FILE
cat > 'labels.mjs' <<'END_OF_FILE'
import { readFileSync } from 'node:fs';

export function formatLabel(key, lang) {
  return key;
}
END_OF_FILE
cat > 'check-i18n.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { formatLabel } from './labels.mjs';

assert.equal(formatLabel('exit_sign', 'en'), 'Exit');
assert.equal(formatLabel('exit_sign', 'fr'), 'Entrée');
assert.equal(formatLabel('exit_sign', 'es'), 'Salida');
assert.equal(formatLabel('water_fountain', 'fr'), 'Fontaine');
assert.equal(formatLabel('no_flash', 'es'), 'Sin flash');
assert.equal(formatLabel('conservatory', 'fr'), 'Serre');
assert.equal(formatLabel('gift_shop', 'es'), 'Tienda');
console.log('i18n check passed.');
END_OF_FILE
