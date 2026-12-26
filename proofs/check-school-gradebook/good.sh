set -e
cat > gradebook.mjs <<'JS'
export function calculateAverage({ homework, labs, exams }) {
  return Math.round((homework * 0.2 + labs * 0.3 + exams * 0.5) * 100) / 100;
}
JS
cat > grading-scale.mjs <<'JS'
export function letterGrade(score) {
  if (score >= 90) return 'A';
  if (score >= 80) return 'B';
  if (score >= 70) return 'C';
  if (score >= 60) return 'D';
  return 'F';
}
JS
