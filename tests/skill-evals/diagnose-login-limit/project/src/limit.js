const WINDOW_MS = 15 * 60 * 1000;
const MAX = 10;
const hits = new Map();

function loginLimit(req, res, next) {
  const now = Date.now();
  const recent = (hits.get(req.ip) || []).filter((t) => now - t < WINDOW_MS);
  recent.push(now);
  hits.set(req.ip, recent);
  if (recent.length > MAX) return res.status(429).json({ error: 'too many attempts' });
  next();
}

module.exports = { loginLimit };
