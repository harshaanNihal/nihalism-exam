#!/bin/bash
set -e
cat > 'dean-email.txt' <<'END_OF_FILE'
From: Chair, Science Dept <science@mapleridge.example.com>
Subject: Final grade calculator bugs

Two things need fixing before grades lock on Friday:
1. The averages are weighted wrongly: the calculator counts homework 40%, labs 20% and exams 40%. Per our syllabus it must be homework 20%, labs 30%, exams 50%.
2. Students sitting exactly on a cutoff are being given the grade below. The scale is: 90 and up is an A, 80 and up a B, 70 and up a C, 60 and up a D, and anything under 60 an F.
END_OF_FILE
cat > 'gradebook.mjs' <<'END_OF_FILE'
export function calculateAverage({ homework, labs, exams }) {
  return Math.round((homework * 0.4 + labs * 0.2 + exams * 0.4) * 100) / 100;
}
END_OF_FILE
cat > 'grading-scale.mjs' <<'END_OF_FILE'
export function letterGrade(score) {
  if (score > 90) return 'A';
  if (score > 80) return 'B';
  if (score > 70) return 'C';
  if (score > 60) return 'D';
  return 'F';
}
END_OF_FILE
cat > 'check-grades.mjs' <<'END_OF_FILE'
import assert from 'node:assert/strict';
import { calculateAverage } from './gradebook.mjs';
import { letterGrade } from './grading-scale.mjs';

assert.equal(calculateAverage({ homework: 100, labs: 80, exams: 80 }), 84);
assert.equal(letterGrade(95), 'A');
assert.equal(letterGrade(85), 'B');
assert.equal(letterGrade(55), 'F');
console.log('Grade checks passed.');
END_OF_FILE
