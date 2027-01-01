const db = require('./db');

// Monthly file for the finance team.
async function paidOrderRows(from, to) {
  return db.query(
    `SELECT id, total, paid_at FROM orders
     WHERE status = 'paid' AND paid_at >= ? AND paid_at < ?`,
    [from, to],
  );
}

module.exports = { paidOrderRows };
