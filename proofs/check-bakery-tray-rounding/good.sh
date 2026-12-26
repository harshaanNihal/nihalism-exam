set -e
cat > pack.mjs <<'JS'
export function boxesNeeded(rolls) {
  return rolls <= 0 ? 0 : Math.ceil(rolls / 6);
}

export function crateSummary(orderId, rolls) {
  return { orderId, rolls, boxes: boxesNeeded(rolls) };
}
JS
