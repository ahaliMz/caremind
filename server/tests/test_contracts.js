const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');
const config = require('../src/config');

test('Contract Test: Port and AI Engine URL Consistency', async () => {
  const envExamplePath = path.join(__dirname, '..', '.env.example');
  const envContent = fs.readFileSync(envExamplePath, 'utf8');

  // Assert .env.example contains PORT=4000
  const portMatch = envContent.match(/PORT=(\d+)/);
  assert.ok(portMatch, 'PORT must be defined in .env.example');
  const examplePort = parseInt(portMatch[1], 10);
  assert.strictEqual(examplePort, 4000, 'PORT in .env.example must be 4000');
  assert.strictEqual(config.port, 4000, 'Default port in config.js must match 4000');

  // Assert .env.example contains AI_ENGINE_URL on port 5050
  const aiMatch = envContent.match(/AI_ENGINE_URL=http:\/\/127\.0\.0\.1:(\d+)/);
  assert.ok(aiMatch, 'AI_ENGINE_URL must be defined with port in .env.example');
  const exampleAiPort = parseInt(aiMatch[1], 10);
  assert.strictEqual(exampleAiPort, 5050, 'AI_ENGINE_URL port in .env.example must be 5050');
  assert.strictEqual(config.aiEngineUrl, 'http://127.0.0.1:5050', 'config.aiEngineUrl must be http://127.0.0.1:5050');

  console.log('Contract assertions passed. Ports verified: API 4000, AI 5050.');
});
