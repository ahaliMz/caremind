// CareMind Complete Database Initializer
// Delegates to scripts/setup_db.js
const setupDB = require('./scripts/setup_db');

if (require.main === module) {
  setupDB();
}

module.exports = setupDB;

