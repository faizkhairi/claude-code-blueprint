const router = require('express').Router();
const db = require('../db');
const { requireRole } = require('../auth');

router.get('/admin/customers', requireRole('staff'), async (req, res) => {
  res.json(await db.customers.list(req.query));
});

router.post('/admin/customers', requireRole('staff'), async (req, res) => {
  const { name, email, phone } = req.body;
  if (!name || !email) return res.status(422).json({ error: 'name and email are required' });
  res.status(201).json(await db.customers.insert({ name, email, phone }));
});

module.exports = router;
