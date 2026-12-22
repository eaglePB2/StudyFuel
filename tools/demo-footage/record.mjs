#!/usr/bin/env node
// Re-records the demo-video footage S01-S17 (docs/demo/footage.md).
//   node tools/demo-footage/record.mjs [S01 S05 ... | all] [--no-up] [--keep-stack]
// Env: FOOTAGE_OUT  output folder (default: scratch ./footage-out; never overwrites an existing file)
//      ADB, FLUTTER  tool paths (defaults: Windows SDK / C:\dev\flutter)
import { spawn, spawnSync } from 'node:child_process';
import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const OUT = path.resolve(process.env.FOOTAGE_OUT ?? path.join(ROOT, 'footage-out'));
const ADB = process.env.ADB ?? path.join(process.env.LOCALAPPDATA ?? '', 'Android', 'Sdk', 'platform-tools', 'adb.exe');
const FLUTTER = process.env.FLUTTER ?? 'C:\\dev\\flutter\\bin\\flutter.bat';
const PROJECT = 'rec1';
// The override pins PAYMENT_DRIVER=fake (and more) on app AND queue. Only this runner loads it: the dev stack never does.
const COMPOSE = ['compose', '-p', PROJECT, '-f', 'docker-compose.yml', '-f', 'tools/demo-footage/compose.rec.yml'];
const PORTS = { APP_PORT: '8106', DB_PORT: '5446', MAILPIT_UI_PORT: '8129' };
const PHONE = Array.from({ length: 14 }, (_, i) => `S${String(i + 1).padStart(2, '0')}`);
const ADMIN = ['S15', 'S16', 'S17'];

const args = process.argv.slice(2);
const flags = new Set(args.filter((a) => a.startsWith('--')));
let shots = args.filter((a) => !a.startsWith('--')).map((s) => s.toUpperCase());
if (shots.length === 0 || shots.includes('ALL')) shots = [...PHONE, ...ADMIN];

const adminPassword = `Fp${crypto.randomBytes(9).toString('hex')}9x`; // this run only, never printed
const env = { ...process.env, ...PORTS, ADMIN_DEMO_PASSWORD: adminPassword }; // docker -e NAME takes the value from here: it never appears in an argv

const redact = (t) => t.split(adminPassword).join('***'); // defence in depth: the value is never in an argv, but never echo it either

function run(cmd, a, opts = {}) {
  const r = spawnSync(cmd, a, { cwd: ROOT, env, encoding: 'utf8', shell: cmd.endsWith('.bat'), ...opts });
  if (r.status !== 0 && !opts.allowFail) throw new Error(redact(`${cmd} ${a.slice(0, 4).join(' ')} ... failed:\n${r.stdout}\n${r.stderr}`));
  return r.stdout ?? '';
}
const adb = (...a) => run(ADB, a, { allowFail: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function artisan(...a) {
  return run('docker', [...COMPOSE, 'exec', '-T', '-e', 'DEMO_FOOTAGE_ALLOW=1', '-e', 'ADMIN_DEMO_PASSWORD', 'app', 'php', 'artisan', ...a]);
}

function stateJson(state) {
  const lines = artisan('studyfuel:demo-footage', state).trim().split(/\r?\n/);
  return JSON.parse(lines[lines.length - 1]);
}

function target(id, ext = 'mp4') {
  const f = path.join(OUT, `${id}.${ext}`);
  if (fs.existsSync(f)) throw new Error(`${f} exists: not overwriting. Move it away first.`);
  return f;
}

// ---- stack -----------------------------------------------------------------
if (!flags.has('--no-up')) {
  run('docker', [...COMPOSE, 'up', '-d', '--build', 'app', 'queue', 'db', 'mailpit'], { allowFail: true });
  for (let i = 0; i < 120; i++) {
    const h = run('docker', ['inspect', '-f', '{{.State.Health.Status}}', `${PROJECT}-app-1`], { allowFail: true }).trim();
    if (h === 'healthy') break;
    await sleep(5000);
  }
  run('docker', [...COMPOSE, 'up', '-d', 'app', 'queue', 'db', 'mailpit']);
  // Speed: the bind-mounted source is slow to stat on Docker Desktop (API calls took 0.4-6 s); see zz-rec.ini.
  run('docker', ['cp', path.join(ROOT, 'tools', 'demo-footage', 'zz-rec.ini'), `${PROJECT}-app-1:/usr/local/etc/php/conf.d/zz-rec.ini`]);
  run('docker', [...COMPOSE, 'restart', 'app', 'queue']);
  for (let i = 0; i < 60; i++) {
    if (run('docker', ['inspect', '-f', '{{.State.Health.Status}}', `${PROJECT}-app-1`], { allowFail: true }).trim() === 'healthy') break;
    await sleep(3000);
  }
}

// Preflight: the resolved config value (not the env var) in the app AND the queue container must be `fake`.
// A stack started without the override (or by an older runner) keeps backend/.env's driver and would hit the real Stripe/PayPal.
// The queue worker crash-loops on a fresh database (no `jobs` table until `base` migrates), so it can only be asked once the
// database is migrated: the app is checked before the reset, the queue right after it. Both are before any shot is recorded.
async function requireFakeDriver(service, tries) {
  let found = 'unknown';
  for (let i = 0; i < tries; i++) {
    const r = spawnSync('docker', [...COMPOSE, 'exec', '-T', service, 'php', 'artisan', 'tinker', '--execute=echo "DRIVER=".(config("services.payment_driver") ?? "null");'], { cwd: ROOT, env, encoding: 'utf8' });
    const m = /DRIVER=(\S+)/.exec(r.stdout ?? '');
    if (m) {
      found = m[1];
      break;
    }
    found = `unknown (exit ${r.status}: ${(r.stderr ?? '').trim().slice(0, 200)})`;
    await sleep(3000); // the container may be mid-restart
  }
  if (found !== 'fake') {
    console.error(`ABORT: payment driver must be fake in the ${service} container, found ${found}. Nothing was recorded.\nThe stack was probably started without tools/demo-footage/compose.rec.yml: run \`docker compose -p ${PROJECT} down -v\`, then re-run this command without --no-up.`);
    process.exit(2);
  }
  console.log(`preflight: ${service} payment driver = fake`);
}
await requireFakeDriver('app', 5);

fs.mkdirSync(OUT, { recursive: true });
for (const id of shots) target(id); // refuse early: before anything is reset or recorded
console.log('reset database: base');
artisan('studyfuel:demo-footage', 'base');
await requireFakeDriver('queue', 30);

// ---- phone -----------------------------------------------------------------
function demoMode(on) {
  const bc = (...x) => adb('shell', 'am', 'broadcast', '-a', 'com.android.systemui.demo', ...x);
  if (!on) return void bc('-e', 'command', 'exit');
  adb('shell', 'settings', 'put', 'global', 'sysui_demo_allowed', '1');
  bc('-e', 'command', 'enter');
  bc('-e', 'command', 'clock', '-e', 'hhmm', '1030');
  bc('-e', 'command', 'battery', '-e', 'level', '100', '-e', 'plugged', 'false');
  bc('-e', 'command', 'network', '-e', 'wifi', 'show', '-e', 'level', '4', '-e', 'fully', 'true');
  bc('-e', 'command', 'network', '-e', 'mobile', 'hide');
  bc('-e', 'command', 'notifications', '-e', 'visible', 'false');
}

async function recordPhone(id) {
  const info = stateJson(id.toLowerCase());
  const dest = target(id);
  const defines = [`API_BASE_URL=http://10.0.2.2:${PORTS.APP_PORT}/api`];
  for (const [k, v] of Object.entries({ ORDER_CODE: info.code, ORDER_TOKEN: info.token, ORDER_ID: info.id })) if (v !== undefined) defines.push(`${k}=${v}`);
  const remote = `/sdcard/Movies/${id}.mp4`;
  adb('shell', 'rm', '-f', remote);
  let rec = null;
  const flutterArgs = ['test', 'integration_test/demo/footage_test.dart', '-d', 'emulator-5554', '--plain-name', id, ...defines.flatMap((d) => ['--dart-define', d])];
  const child = spawn(FLUTTER, flutterArgs, { cwd: path.join(ROOT, 'app'), env, shell: true });
  let log = '';
  let stopped = false;
  const readers = [];
  const lineReader = () => {
    let carry = ''; // the unfinished last line of the previous chunk: a marker can be split across two chunks
    const read = (chunk) => {
      const parts = (carry + chunk.toString()).split(/\r?\n/);
      carry = parts.pop();
      parts.forEach(onLine);
    };
    read.flush = () => {
      if (carry) onLine(carry);
      carry = '';
    };
    readers.push(read);
    return read;
  };
  const onLine = (line) => {
    log += line + '\n';
    if (line.includes('@@REC start') && !rec) rec = spawn(ADB, ['shell', 'screenrecord', '--size', '1080x2400', '--bit-rate', '16000000', remote]);
    if (line.includes('@@REC stop') && !stopped) {
      stopped = true;
      spawn(ADB, ['shell', 'pkill', '-2', 'screenrecord']); // end the take now: the app's teardown screen must not be in it
    }
  };
  child.stdout.on('data', lineReader());
  child.stderr.on('data', lineReader());
  await new Promise((r) => child.on('close', r));
  readers.forEach((read) => read.flush()); // a last line without a newline
  if (rec && !stopped) adb('shell', 'pkill', '-2', 'screenrecord'); // a failed take must not leave the recorder running
  if (rec) await new Promise((r) => (rec.exitCode !== null ? r() : rec.on('close', r)));
  if (!rec || !stopped) throw new Error(redact(`${id}: test did not reach both markers\n${log.slice(-3000)}`));
  await sleep(500);
  adb('pull', remote, dest);
  if (!fs.existsSync(dest)) throw new Error(`${id}: pull failed`);
  console.log(`${id} -> ${dest}`);
}

// ---- admin -----------------------------------------------------------------
function recordAdmin(id) {
  const info = stateJson(id.toLowerCase());
  const dest = target(id);
  const raw = path.join(OUT, `${id}.webm`);
  const off = path.join(OUT, `${id}.offset`);
  for (const f of [raw, off]) fs.rmSync(f, { force: true });
  const e = { ...env, SHOT: id, FOOTAGE_OUT: OUT, ADMIN_BASE_URL: `http://localhost:${PORTS.APP_PORT}`, ADMIN_EMAIL: 'admin@footage.example', ADMIN_PASSWORD: adminPassword, REFUND_CODE: info.code ?? '' };
  const r = spawnSync('npx', ['playwright', 'test', `-g`, id], { cwd: path.join(ROOT, 'e2e', 'demo'), env: e, encoding: 'utf8', shell: true });
  if (r.status !== 0) throw new Error(redact(`${id} playwright failed:\n${r.stdout}\n${r.stderr}`));
  const offset = fs.readFileSync(off, 'utf8').trim();
  run('ffmpeg', ['-y', '-ss', offset, '-i', raw, '-r', '30', '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '16', '-preset', 'slow', '-an', dest]);
  fs.rmSync(raw, { force: true });
  fs.rmSync(off, { force: true });
  console.log(`${id} -> ${dest}`);
}

const phoneShots = shots.filter((s) => PHONE.includes(s));
if (phoneShots.length) {
  if (!adb('devices').includes('emulator-5554\tdevice')) throw new Error('no emulator-5554: start the Pixel_10 AVD first');
  adb('shell', 'wm', 'size', '1080x2400');
  demoMode(true);
}
const failed = [];
try {
  for (const id of phoneShots) {
    try {
      await recordPhone(id);
    } catch (e) {
      failed.push(id);
      console.error(redact(String(e.message)).slice(0, 1500)); // a failed shot does not stop the others
    }
  }
} finally {
  if (phoneShots.length) {
    demoMode(false);
    adb('shell', 'wm', 'size', 'reset');
  }
}
for (const id of shots.filter((s) => ADMIN.includes(s))) {
  try {
    recordAdmin(id);
  } catch (e) {
    failed.push(id);
    console.error(redact(String(e.message)).slice(0, 1500));
  }
}
if (failed.length) {
  console.error(`FAILED: ${failed.join(' ')}`);
  process.exitCode = 1;
}
if (!flags.has('--keep-stack')) console.log(`done. Stack left running; stop with: docker compose -p ${PROJECT} down -v`);
