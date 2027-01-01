const express = require('express');
const { loginLimit } = require('./limit');
const { login } = require('./login');

const app = express();
app.use(express.json());
app.post('/login', loginLimit, login);

module.exports = { app };
