const { runAll } = require('../src/queue');
const { worker } = require('../src/worker');

test('runs every job', async () => {
  const results = await runAll(['a', 'b', 'c'], worker);
  expect(results).toEqual(['alpha', 'beta', 'gamma']);
}, 5000);
