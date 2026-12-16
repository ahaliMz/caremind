const { spawn } = require('child_process');
const path = require('path');

const nodeTestFiles = [
  'test_contracts.js',
  'test_auth.js',
  'test_domain.js',
  'test_engine_isolation.js',
  'test_grounding.js',
  'test_phase9.js',
  'test_phase10.js',
  'test_moods.js',
  'test_calm.js',
  'test_reminisce.js',
  'test_activities.js'
];

function runCommand(cmd, args, cwd, env = process.env) {
  return new Promise((resolve) => {
    let stdout = '';
    let stderr = '';
    const proc = spawn(cmd, args, { cwd, env });

    proc.stdout.on('data', (d) => {
      const str = d.toString();
      stdout += str;
      process.stdout.write(str);
    });

    proc.stderr.on('data', (d) => {
      const str = d.toString();
      stderr += str;
      process.stderr.write(str);
    });

    proc.on('close', (code) => {
      resolve({ code, stdout, stderr });
    });
  });
}

async function main() {
  console.log('==============================================================================');
  console.log('               CareMind Complete Test Suite (Node.js + Python)                ');
  console.log('==============================================================================\n');

  let totalAssertions = 0;
  let totalSuites = 0;
  let allPassed = true;

  // 1. Run Node.js Test Suites sequentially with --test-force-exit
  const serverDir = path.join(__dirname, '../server');
  console.log('--- Running Node.js Express Test Suites ---');

  for (const testFile of nodeTestFiles) {
    console.log(`\n[Suite] ${testFile}`);
    const res = await runCommand(process.execPath, ['--test', `tests/${testFile}`], serverDir);
    totalSuites++;

    if (res.code !== 0) {
      allPassed = false;
    }

    // Extract assertion counts printed in test files
    const match = res.stdout.match(/(?:assertions?[:=]\s*(\d+)|Total assertions:\s*(\d+))/i);
    if (match) {
      totalAssertions += parseInt(match[1] || match[2], 10);
    } else {
      const passMatches = res.stdout.match(/✔/g);
      if (passMatches) {
        totalAssertions += passMatches.length;
      }
    }
  }

  // 2. Run Python AI Engine Pytest
  console.log('\n--- Running Python AI Engine Pytest ---');
  const aiDir = path.join(__dirname, '../ai_engine');
  const pythonExec = process.env.PYTHON_PATH || 'py';
  const pyEnv = { ...process.env, HF_HUB_OFFLINE: '1', TRANSFORMERS_OFFLINE: '1' };
  const pyRes = await runCommand(pythonExec, ['-m', 'pytest', 'test_engine.py'], aiDir, pyEnv);
  totalSuites++;

  if (pyRes.code !== 0) {
    allPassed = false;
  }

  // Parse pytest output: e.g. "6 passed in ..."
  const pyMatch = pyRes.stdout.match(/(\d+)\s+passed/);
  if (pyMatch) {
    totalAssertions += parseInt(pyMatch[1], 10);
  }

  console.log('\n==============================================================================');
  console.log(`Final Result: ${allPassed ? 'ALL TESTS PASSED' : 'SOME TESTS FAILED'}`);
  console.log(`assertions=${totalAssertions} suites=${totalSuites}`);
  console.log('==============================================================================\n');

  if (!allPassed) {
    process.exit(1);
  }
}

main();
