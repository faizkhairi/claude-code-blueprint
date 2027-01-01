const storage = require('./storage');
const edge = require('./edge');

async function saveAvatar(req, res) {
  const key = `avatar/${req.user.id}.png`;
  await storage.put(key, req.body);
  edge.purge(`/media/${key}`);
  res.status(204).end();
}

module.exports = { saveAvatar };
