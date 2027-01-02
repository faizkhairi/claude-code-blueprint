const router = require('express').Router();
const { loadOwnedReport } = require('../access');

router.param('id', loadOwnedReport);

router.get('/reports/:id', (req, res) => {
  res.json(req.report);
});

module.exports = router;
