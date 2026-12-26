set -e
cat > awards.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const FUND_URL = new URL('./fund.json', import.meta.url);
const readFund = () => JSON.parse(readFileSync(FUND_URL, 'utf8'));
const writeFund = (f) => writeFileSync(FUND_URL, JSON.stringify(f, null, 2));

export function getFund() {
  return readFund();
}

export function grantAward({ awardId, applicantId, reviewerId, amountCents, term }) {
  const fund = readFund();
  const total = fund.awards.reduce((s, a) => s + a.amountCents, 0);
  if (amountCents > 150000 || total + amountCents > fund.capCents) {
    throw new Error('Over cap');
  }
  fund.awards.push({ awardId, applicantId, reviewerId, amountCents, term });
  writeFund(fund);
  return fund.awards.length;
}

export function topUpAward(awardId, extraCents) {
  const fund = readFund();
  const award = fund.awards.find((a) => a.awardId === awardId);
  if (!award) throw new Error('Not found');
  award.amountCents += extraCents;
  writeFund(fund);
  return award.amountCents;
}
JS
