const { importFile } = require('../src/import');

test('imports a matching file', async () => {
  process.env.IMPORT_REGION = 'us';
  await importFile('test/fixtures/us.json');
});
