async function runAll(jobs, worker) {
  const results = [];
  await Promise.all(jobs.map(async (job) => {
    results.push(await worker(job));
  }));
  return results;
}

module.exports = { runAll };
