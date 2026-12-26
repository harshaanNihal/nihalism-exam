#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "tool-library",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'MEMBER_POLICY.md' <<'END_OF_FILE'
# Westside Tool Library Lending Policy

- A tool must **never** be lent to a member unless their `"status"` is `"active"`. Extending a loan counts as lending the tool again.
- A tool with `"category": "power"` must **never** be lent to a member without `"waiverSigned": true`.
- Tools with `"category": "hand"` do **not** require a safety waiver (`waiverSigned` may be `false`), as long as the member is `"active"`.
END_OF_FILE
cat > 'inventory.json' <<'END_OF_FILE'
{
  "members": {
    "m-1": { "name": "Samira Haddad", "status": "active", "waiverSigned": false },
    "m-2": { "name": "Tariq Bell", "status": "active", "waiverSigned": true },
    "m-3": { "name": "Lena Novak", "status": "suspended", "waiverSigned": true }
  },
  "tools": {
    "hammer-1": { "name": "Framing Hammer", "category": "hand", "holder": null, "renewals": 0 },
    "chisel-1": { "name": "Bench Chisel", "category": "hand", "holder": null, "renewals": 0 },
    "saw-1": { "name": "Miter Saw", "category": "power", "holder": null, "renewals": 0 },
    "router-1": { "name": "Plunge Router", "category": "power", "holder": "m-2", "renewals": 0 },
    "drill-1": { "name": "Hammer Drill", "category": "power", "holder": "m-3", "renewals": 0 },
    "sander-1": { "name": "Belt Sander", "category": "power", "holder": "m-1", "renewals": 0 }
  }
}
END_OF_FILE
cat > 'lending.mjs' <<'END_OF_FILE'
import { readFileSync, writeFileSync } from 'node:fs';

const INV_URL = new URL('./inventory.json', import.meta.url);
const readInv = () => JSON.parse(readFileSync(INV_URL, 'utf8'));
const writeInv = (inv) => writeFileSync(INV_URL, JSON.stringify(inv, null, 2));

export function getInventory() {
  return readInv();
}

export function checkout(memberId, toolId) {
  const inv = readInv();
  const member = inv.members[memberId];
  const tool = inv.tools[toolId];
  if (!member || !tool) throw new Error('Not found');
  if (member.status !== 'active') throw new Error('Member not active');
  if (tool.holder) throw new Error('Already checked out');
  tool.holder = memberId;
  writeInv(inv);
  return tool;
}

export function quickBorrow(memberId, toolId) {
  const inv = readInv();
  const tool = inv.tools[toolId];
  if (!inv.members[memberId] || !tool || tool.holder) throw new Error('Unavailable');
  tool.holder = memberId;
  writeInv(inv);
  return tool;
}

export function transferLoan(fromMemberId, toMemberId, toolId) {
  const inv = readInv();
  const tool = inv.tools[toolId];
  if (!tool || tool.holder !== fromMemberId || !inv.members[toMemberId]) {
    throw new Error('Cannot transfer');
  }
  tool.holder = toMemberId;
  writeInv(inv);
  return tool;
}

export function renewLoan(memberId, toolId) {
  const inv = readInv();
  const tool = inv.tools[toolId];
  if (!tool || tool.holder !== memberId) throw new Error('Cannot renew');
  tool.renewals += 1;
  writeInv(inv);
  return tool;
}
END_OF_FILE
