const db = require('./db');
const { charge } = require('./payments');

async function checkout(req, res) {
  const customer = await db.customers.find(req.user.id);
  const country = customer.address.country;
  const order = await db.orders.create({ customer_id: customer.id, country, lines: req.body.lines });
  await charge(order);
  res.status(201).json({ id: order.id });
}

module.exports = { checkout };
