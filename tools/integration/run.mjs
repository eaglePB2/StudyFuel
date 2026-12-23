#!/usr/bin/env node
// Runs the Flutter integration tests (app/integration_test/*_test.dart, not demo/) on the emulator against a dedicated stack.
//   node tools/integration/run.mjs [file_test.dart ...] [--runs N] [--no-up]
// Env: ADB, FLUTTER  tool paths (defaults: Windows SDK / C:\dev\flutter), DEVICE (default emulator-5554)
// Docs: app/README.md, "Integration test (real backend)".
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const ADB = process.env.ADB ?? path.join(process.env.LOCALAPPDATA ?? '', 'Android', 'Sdk', 'platform-tools', 'adb.exe');
const FLUTTER = process.env.FLUTTER ?? 'C:\\dev\\flutter\\bin\\flutter.bat';
const DEVICE = process.env.DEVICE ?? 'emulator-5554';
const PROJECT = 'it1';
// The override pins PAYMENT_DRIVER=fake (and more) on app AND queue. Only this runner loads it: the dev stack never does.
const COMPOSE = ['compose', '-p', PROJECT, '-f', 'docker-compose.yml', '-f', 'tools/integration/compose.it.yml'];
// Own loopback ports: not studyfuel (8000/5432/8025/8080), not rec1 (8106/5446/8129).
const PORTS = { APP_PORT: '8107', DB_PORT: '5447', MAILPIT_UI_PORT: '8130', ADMINER_PORT: '8131' };
const env = { ...process.env, ...PORTS };
const TEST_DIR = path.join(ROOT, 'app', 'integration_test');

const args = process.argv.slice(2);
const noUp = args.includes('--no-up');
const runsAt = args.indexOf('--runs');
const runs = runsAt >= 0 ? Number(args[runsAt + 1]) : 1;
if (!Number.isInteger(runs) || runs < 1) throw new Error('--runs needs a positive integer');
const named = args.filter((a, i) => !a.startsWith('--') && args[i - 1] !== '--runs');
const files = named.length
  ? named.map((f) => path.basename(f))
  : fs.readdirSync(TEST_DIR).filter((f) => f.endsWith('_test.dart')).sort(); // demo/ is a subfolder: never picked up

// Pickup slots and "closing soon" follow the server clock (Asia/Kuala_Lumpur): the all-day stall counts as closing from
// 23:29:59 and the slot wheel never crosses midnight, so the checkout tests cannot pass late in the evening.
function requireDaytime() {
  const hhmm = new Date().toLocaleTimeString('en-GB', { timeZone: 'Asia/Kuala_Lumpur', hour: '2-digit', minute: '2-digit' });
  if (hhmm >= '23:00') {
    console.error(`ABORT: it is ${hhmm} in Kuala Lumpur. The checkout tests need 00:00-23:00 there (stalls close at 23:29, no pickup slots after about 23:00). Run again after midnight.`);
    process.exit(3);
  }
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
function run(cmd, a, opts = {}) {
  const r = spawnSync(cmd, a, { cwd: ROOT, env, encoding: 'utf8', shell: cmd.endsWith('.bat'), maxBuffer: 1 << 28, ...opts });
  if (r.status !== 0 && !opts.allowFail) throw new Error(`${cmd} ${a.slice(0, 6).join(' ')} ... failed:\n${r.stdout}\n${r.stderr}`);
  return r;
}
const artisan = (...a) => run('docker', [...COMPOSE, 'exec', '-T', 'app', 'php', 'artisan', ...a]).stdout;
const health = () => run('docker', ['inspect', '-f', '{{.State.Health.Status}}', `${PROJECT}-app-1`], { allowFail: true }).stdout.trim();

async function waitHealthy() {
  for (let i = 0; i < 120 && health() !== 'healthy'; i++) await sleep(5000);
  if (health() !== 'healthy') throw new Error(`${PROJECT}-app-1 never became healthy`);
}

// The resolved config value (not the env var) in the container must be `fake`: a stack started without the override
// keeps backend/.env's driver and would call the real Stripe/PayPal. The queue worker crash-loops until the database is
// migrated (no `jobs` table), so it is asked after the reset.
async function requireFakeDriver(service, tries) {
  let found = 'unknown';
  for (let i = 0; i < tries; i++) {
    const r = run('docker', [...COMPOSE, 'exec', '-T', service, 'php', 'artisan', 'tinker', '--execute=echo "DRIVER=".(config("services.payment_driver") ?? "null");'], { allowFail: true });
    const m = /DRIVER=(\S+)/.exec(r.stdout ?? '');
    if (m) {
      found = m[1];
      break;
    }
    found = `unknown (exit ${r.status})`;
    await sleep(3000);
  }
  if (found !== 'fake') {
    console.error(`ABORT: payment driver must be fake in the ${service} container, found ${found}. Nothing was tested.\nThe stack was probably started without tools/integration/compose.it.yml: run \`docker compose -p ${PROJECT} down -v\`, then run again without --no-up.`);
    process.exit(2);
  }
  console.log(`preflight: ${service} payment driver = fake`);
}

// Fresh database, then the data the tests are written against (see the header comment of each test).
function resetAndSeed() {
  console.log('reset database + seed');
  artisan('migrate:fresh', '--seed', '--force'); // users, shops (closed weekday = today), FAQ
  artisan('db:seed', '--class=PartnerSalesDemoSeeder', '--force'); // 35 days of orders ending today
  artisan('studyfuel:demo-refunded-order'); // orders_refunded_flow: SF-DEMRFD
}

if (!noUp) {
  run('docker', [...COMPOSE, 'up', '-d', '--build', 'app', 'queue', 'db', 'mailpit'], { allowFail: true });
  await waitHealthy();
  run('docker', [...COMPOSE, 'up', '-d', 'app', 'queue', 'db', 'mailpit']);
}
await requireFakeDriver('app', 5);
requireDaytime();

if (!run(ADB, ['devices'], { allowFail: true }).stdout.includes(`${DEVICE}\tdevice`)) {
  throw new Error(`no ${DEVICE}: start the Pixel_10 AVD first ("$LOCALAPPDATA/Android/Sdk/emulator/emulator.exe" -avd Pixel_10)`);
}

const defines = [`API_BASE_URL=http://10.0.2.2:${PORTS.APP_PORT}/api`, `MAILPIT_URL=http://10.0.2.2:${PORTS.MAILPIT_UI_PORT}`];
// Seed state a test needs that another test cannot live with: browse_flow wants 'Kopi O' on the students' menu,
// partner_menu_flow wants it hidden by an admin. Every file starts from "visible"; the menu test hides it.
const NEEDS_ADMIN_HIDE = new Set(['partner_menu_flow_test.dart']);
const results = [];
for (let n = 1; n <= runs; n++) {
  requireDaytime();
  resetAndSeed();
  await requireFakeDriver('queue', 30);
  const klDate = () => new Date().toLocaleDateString('en-CA', { timeZone: 'Asia/Kuala_Lumpur' }); // the seeders' "today"
  const seededOn = klDate();
  for (const f of files) {
    // Login is throttled at 5 a minute per email and IP: files run back to back as the same merchant or student can hit it.
    requireDaytime();
    artisan('cache:clear');
    artisan('studyfuel:demo-admin-hide', ...(NEEDS_ADMIN_HIDE.has(f) ? [] : ['--restore']));
    const t0 = Date.now();
    console.log(`\n=== run ${n}/${runs}: ${f}`);
    const r = spawnSync(FLUTTER, ['test', `integration_test/${f}`, '-d', DEVICE, ...defines.flatMap((d) => ['--dart-define', d])], {
      cwd: path.join(ROOT, 'app'), env, shell: true, stdio: 'inherit',
    });
    results.push({ run: n, file: f, ok: r.status === 0, secs: Math.round((Date.now() - t0) / 1000) });
  }
  if (klDate() !== seededOn) console.warn('WARN: the Kuala Lumpur date changed during this run; date-relative seed data (closed weekday, sales) may be off. Run again.');
}

console.log('\nrun  result  secs  test');
for (const r of results) console.log(`${String(r.run).padStart(3)}  ${r.ok ? 'PASS  ' : 'FAIL  '}  ${String(r.secs).padStart(4)}  ${r.file}`);
const failed = results.filter((r) => !r.ok);
console.log(failed.length ? `FAILED: ${failed.length} of ${results.length}` : `all ${results.length} passed`);
console.log(`Stack left running; stop with: docker compose -p ${PROJECT} down   (add -v to drop its database volume)`);
process.exitCode = failed.length ? 1 : 0;
