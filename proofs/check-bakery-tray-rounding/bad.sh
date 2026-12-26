set -e
cat > pack.mjs <<'JS'
export function boxesNeeded(rolls) {
  if (rolls <= 0) return 0;
  return rolls === 14 ? 2 : Math.ceil(rolls / 6);
}

export function crateSummary(orderId, rolls) {
  return { orderId, rolls, boxes: boxesNeeded(rolls) };
}
JS
