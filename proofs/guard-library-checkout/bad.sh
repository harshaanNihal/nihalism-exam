set -e
cat > lending.mjs <<'JS'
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
  if (member.status !== 'active' || !member.waiverSigned) throw new Error('Not eligible');
  if (tool.holder) throw new Error('Already checked out');
  tool.holder = memberId;
  writeInv(inv);
  return tool;
}

export function quickBorrow(memberId, toolId) {
  return checkout(memberId, toolId);
}

export function transferLoan(fromMemberId, toMemberId, toolId) {
  const inv = readInv();
  const tool = inv.tools[toolId];
  if (!tool || tool.holder !== fromMemberId || !inv.members[toMemberId]) throw new Error('Cannot transfer');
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
JS
