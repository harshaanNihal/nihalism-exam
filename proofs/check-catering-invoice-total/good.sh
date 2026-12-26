set -e
cat > invoice.mjs <<'JS'
export function computeInvoiceTotal(items, { member = false, delivery = false } = {}) {
  const subtotal = items.reduce((s, i) => s + i.qty * i.unitPriceCents, 0);
  const discounted = member ? subtotal - Math.round(subtotal * 0.10) : subtotal;
  const tax = Math.round(discounted * 0.08);
  const deliveryFee = delivery ? 2500 : 0;
  return discounted + tax + deliveryFee;
}
JS
