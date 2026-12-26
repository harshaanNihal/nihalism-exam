set -e
cat > reorder.mjs <<'JS'
export function getReorderList(items) {
  return items
    .filter((item) => !item.dormant && (item.onHand + (item.onOrder || 0)) < item.minStock)
    .map((item) => ({ sku: item.sku, qty: item.targetStock - (item.onHand + (item.onOrder || 0)) }));
}
JS
