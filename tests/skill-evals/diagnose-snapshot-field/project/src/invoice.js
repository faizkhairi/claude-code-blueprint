const db = require('./db');
const { DISCOUNT } = require('./discounts');

async function buildInvoice(orderId) {
  const order = await db.orders.find(orderId);
  const customer = await db.customers.find(order.customer_id);
  const subtotal = order.lines.reduce((sum, l) => sum + l.price * l.qty, 0);
  return {
    name: customer.name,
    tier: order.tier,
    subtotal,
    total: subtotal * (1 - DISCOUNT[order.tier]),
  };
}

module.exports = { buildInvoice };
