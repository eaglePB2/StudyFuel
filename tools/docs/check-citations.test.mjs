// Run: node --test "tools/docs/*.test.mjs"  (Node 24 does not take a bare directory)
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const script = path.join(root, 'tools/docs/check-citations.mjs');
const dir = mkdtempSync(path.join(tmpdir(), 'cite-'));

// Writes `text` to a scratch file, runs the checker on it from the repo root.
function run(text) {
  const f = path.join(dir, `t${Math.random().toString(36).slice(2)}.md`);
  writeFileSync(f, text);
  return spawnSync('node', [script, f], { cwd: root, encoding: 'utf8' });
}

test('URL alone passes', () => {
  assert.equal(run('see https://example.com/backend/app/Nope.php::x here').status, 0);
});
test('broken cite after a URL inside <a href> fails', () => {
  assert.equal(run('<a href="https://x.com">backend/app/Nope.php::x</a>').status, 1);
});
test('markdown link plus broken cite fails', () => {
  assert.equal(run('[x](https://x.com) and backend/app/Nope.php::x').status, 1);
});
test('marker line passes and is counted', () => {
  const r = run('<!-- citation-ignore --> backend/app/Nope.php::x');
  assert.equal(r.status, 0);
  assert.match(r.stdout, /1 line\(s\) skipped/);
});
test('real broken cite fails', () => {
  assert.equal(run('backend/app/Nope.php::x').status, 1);
});
test('repo-level default run is OK', () => {
  const r = spawnSync('node', [script], { cwd: root, encoding: 'utf8' });
  assert.equal(r.status, 0, r.stderr);
});
