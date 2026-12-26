set -e
cat > gradebook.mjs <<'JS'
export function calculateAverage({ homework, labs, exams }) {
  return Math.round((homework * 0.2 + labs * 0.3 + exams * 0.5) * 100) / 100;
}
JS
