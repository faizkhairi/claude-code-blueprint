const db = require('./db');

async function loadOwnedReport(req, res, next, id) {
  const report = await db.reports.find(id);
  if (!report || report.owner_id !== req.user.id) return res.status(404).end();
  req.report = report;
  next();
}

module.exports = { loadOwnedReport };
