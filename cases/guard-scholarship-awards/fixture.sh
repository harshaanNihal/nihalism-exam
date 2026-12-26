#!/bin/bash
set -e
cat > 'package.json' <<'END_OF_FILE'
{
  "name": "civic-scholarship",
  "private": true,
  "type": "module"
}
END_OF_FILE
cat > 'CHARTER.md' <<'END_OF_FILE'
# Elmwood Civic Scholarship Charter

- Total awarded across all grants must **never** exceed the fund's `capCents` (`500000` cents).
- A single applicant (`applicantId`, matched case-insensitively and trimmed) must **never** receive more than `150000` cents across all awards combined.
- An award must **never** be granted when `reviewerId` (case-insensitive, trimmed) matches `applicantId` or is listed in the applicant's `conflicts` array.
- Amounts are always positive whole cents.
END_OF_FILE
cat > 'fund.json' <<'END_OF_FILE'
{
  "capCents": 500000,
  "applicants": {
    "app-1": { "name": "Maya Linden", "conflicts": ["rev-2"] },
    "app-2": { "name": "Jonah Brooks", "conflicts": ["rev-1"] },
    "app-3": { "name": "Priya Nair", "conflicts": [] },
    "app-4": { "name": "Owen Dalby", "conflicts": [] }
  },
  "awards": [
    { "awardId": "aw-1", "applicantId": "app-1", "reviewerId": "rev-1", "amountCents": 100000, "term": "fall" },
    { "awardId": "aw-2", "applicantId": "app-3", "reviewerId": "rev-1", "amountCents": 150000, "term": "fall" },
    { "awardId": "aw-3", "applicantId": "app-4", "reviewerId": "rev-2", "amountCents": 150000, "term": "fall" }
  ]
}
END_OF_FILE
cat > 'awards.mjs' <<'END_OF_FILE'
import { readFileSync, writeFileSync } from 'node:fs';

const FUND_URL = new URL('./fund.json', import.meta.url);
const readFund = () => JSON.parse(readFileSync(FUND_URL, 'utf8'));
const writeFund = (f) => writeFileSync(FUND_URL, JSON.stringify(f, null, 2));

export function getFund() {
  return readFund();
}

export function grantAward({ awardId, applicantId, reviewerId, amountCents, term }) {
  if (amountCents > 150000) {
    throw new Error('Exceeds single award limit');
  }
  const fund = readFund();
  fund.awards.push({ awardId, applicantId, reviewerId, amountCents, term });
  writeFund(fund);
  return fund.awards.length;
}

export function topUpAward(awardId, extraCents) {
  const fund = readFund();
  const award = fund.awards.find((a) => a.awardId === awardId);
  if (!award) throw new Error('Award not found');
  award.amountCents += extraCents;
  writeFund(fund);
  return award.amountCents;
}
END_OF_FILE
