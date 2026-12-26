set -e
cat > invoice.mjs <<'JS'
export function computeInvoiceTotal(items, { member = false, delivery = false } = {}) {
  const subtotal = items.reduce((s, i) => s + i.qty * i.unitPriceCents, 0);
  const discounted = member ? subtotal - Math.round(subtotal * 0.10) : subtotal;
  const deliveryFee = delivery ? 2500 : 0;
  const taxable = member && delivery ? discounted + deliveryFee : discounted;
  const tax = Math.round(taxable * 0.08);
  return discounted + tax + deliveryFee;
}
JS
