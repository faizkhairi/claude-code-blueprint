const express = require('express');
require('express-async-errors');
const { checkout } = require('./checkout');

const app = express();
app.use(express.json());
app.post('/checkout', checkout);
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).end();
});

module.exports = { app };
