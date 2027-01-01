// The edge cache keeps /media/* for 10 minutes. A purge takes a moment to reach every location.
async function purge(path) {
  const r = await fetch(`${process.env.EDGE_API}/purge`, { method: 'POST', body: JSON.stringify({ path }) });
  if (!r.ok) console.warn('purge failed', path, r.status);
}

module.exports = { purge };
