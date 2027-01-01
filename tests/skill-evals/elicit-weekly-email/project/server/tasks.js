const db = require('./db');

async function openTasks(teamId) {
  return db.tasks.where({ team_id: teamId, closed_at: null });
}

module.exports = { openTasks };
