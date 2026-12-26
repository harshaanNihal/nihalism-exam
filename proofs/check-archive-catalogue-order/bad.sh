set -e
cat > sort-catalog.mjs <<'JS'
export function sortCallNumbers(list) {
  return [...list].sort();
}
JS
