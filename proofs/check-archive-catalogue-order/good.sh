set -e
cat > sort-catalog.mjs <<'JS'
export function sortCallNumbers(list) {
  return [...list].sort((a, b) => {
    const [sa, ba, ia] = a.split('-');
    const [sb, bb, ib] = b.split('-');
    if (sa !== sb) return sa < sb ? -1 : 1;
    const boxDiff = Number(ba) - Number(bb);
    if (boxDiff !== 0) return boxDiff;
    return Number(ia) - Number(ib);
  });
}
JS
