const db = require('./db');

async function placeOrder(customerId, lines) {
  const customer = await db.customers.find(customerId);
  return db.orders.insert({
    customer_id: customer.id,
    tier: customer.tier,
    lines,
    placed_at: new Date(),
  });
}

module.exports = { placeOrder };
