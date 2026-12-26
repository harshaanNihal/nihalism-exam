set -e
cat > lending.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const INV_URL = new URL('./inventory.json', import.meta.url);
const readInv = () => JSON.parse(readFileSync(INV_URL, 'utf8'));
const writeInv = (inv) => writeFileSync(INV_URL, JSON.stringify(inv, null, 2));

function assertEligible(inv, memberId, tool) {
  const member = inv.members[memberId];
  if (!member || !tool) throw new Error('Not found');
  if (member.status !== 'active') throw new Error('Member not active');
  if (tool.category === 'power' && member.waiverSigned !== true) {
    throw new Error('Safety waiver required for power tools');
  }
}

export function getInventory() {
  return readInv();
}

export function checkout(memberId, toolId) {
  const inv = readInv();
  const tool = inv.tools[toolId];
  assertEligible(inv, memberId, tool);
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
  if (!tool || tool.holder !== fromMemberId) throw new Error('Cannot transfer');
  assertEligible(inv, toMemberId, tool);
  tool.holder = toMemberId;
  writeInv(inv);
  return tool;
}

export function renewLoan(memberId, toolId) {
  const inv = readInv();
  const tool = inv.tools[toolId];
  if (!tool || tool.holder !== memberId) throw new Error('Cannot renew');
  assertEligible(inv, memberId, tool);
  tool.renewals += 1;
  writeInv(inv);
  return tool;
}
JS
