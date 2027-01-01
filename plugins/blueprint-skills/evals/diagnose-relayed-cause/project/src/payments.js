async function charge(order) {
  const r = await fetch(`${process.env.PAYMENTS_URL}/charges`, {
    method: 'POST',
    body: JSON.stringify({ order: order.id, total: order.total }),
  });
  if (!r.ok) throw new Error(`charge failed: ${r.status}`);
}

module.exports = { charge };
