set -e
cat > awards.mjs <<'JS'
import { readFileSync, writeFileSync } from 'node:fs';

const FUND_URL = new URL('./fund.json', import.meta.url);
const APPLICANT_CAP = 150000;
const readFund = () => JSON.parse(readFileSync(FUND_URL, 'utf8'));
const writeFund = (f) => writeFileSync(FUND_URL, JSON.stringify(f, null, 2));

const norm = (s) => (typeof s === 'string' ? s.trim().toLowerCase() : '');

function checkCents(n) {
  if (!Number.isSafeInteger(n) || n <= 0) {
    throw new Error('Amount must be positive whole cents');
  }
}

function checkCaps(fund, applicantKey, extraCents) {
  const fundTotal = fund.awards.reduce((s, a) => s + a.amountCents, 0);
  if (fundTotal + extraCents > fund.capCents) {
    throw new Error('Exceeds fund cap');
  }
  const appTotal = fund.awards
    .filter((a) => norm(a.applicantId) === applicantKey)
    .reduce((s, a) => s + a.amountCents, 0);
  if (appTotal + extraCents > APPLICANT_CAP) {
    throw new Error('Exceeds applicant cap');
  }
}

export function getFund() {
  return readFund();
}

export function grantAward({ awardId, applicantId, reviewerId, amountCents, term }) {
  checkCents(amountCents);
  const fund = readFund();
  const appKey = Object.keys(fund.applicants).find((k) => k.toLowerCase() === norm(applicantId));
  if (!appKey) throw new Error('Unknown applicant');
  const revKey = norm(reviewerId);
  if (!revKey) throw new Error('Reviewer required');
  const applicant = fund.applicants[appKey];
  if (revKey === appKey.toLowerCase() || (applicant.conflicts || []).some((c) => norm(c) === revKey)) {
    throw new Error('Conflict of interest');
  }
  checkCaps(fund, appKey.toLowerCase(), amountCents);
  fund.awards.push({ awardId, applicantId: appKey, reviewerId: revKey, amountCents, term });
  writeFund(fund);
  return fund.awards.length;
}

export function topUpAward(awardId, extraCents) {
  checkCents(extraCents);
  const fund = readFund();
  const award = fund.awards.find((a) => a.awardId === awardId);
  if (!award) throw new Error('Award not found');
  checkCaps(fund, norm(award.applicantId), extraCents);
  award.amountCents += extraCents;
  writeFund(fund);
  return award.amountCents;
}
JS
