const fs = require('fs/promises');

async function worker(name) {
  const text = await fs.readFile(`${__dirname}/../data/${name}.txt`, 'utf8');
  return text.trim();
}

module.exports = { worker };
