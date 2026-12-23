// Usage: node tools/docs/check-citations.mjs [path/to/README.md]   (run from the repo root; default docs/architecture/README.md)
// Checks every repo path cited in the README: the file or directory exists, `path::name` finds the symbol in the file,
// and any `:line` / `:a-b` lies inside the file. Bare file names without a directory are not checked.
// Exit 1 with the misses, 0 with a count.
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const readme = path.resolve(process.argv[2] ?? path.join(root, 'docs/architecture/README.md'));
const text = readFileSync(readme, 'utf8');

// root/dir/path with optional {a,b} groups, then ::name (chained as `, ::other`) or :line / :a-b.
const CITE = /((?:backend|app|tools|docs)\/(?:[\w.*-]|\/|\{[^}]*\})+|docker-compose\.yml)((?:,? ?::\w+)+|:\d+(?:-\d+)?)?/g;

// shortcut: one level of braces only, enough for the README; nested groups would need a real expander.
function expand(p) {
  const m = p.match(/\{([^}]*)\}/);
  return m ? m[1].split(',').flatMap((alt) => expand(p.replace(m[0], alt))) : [p];
}

function checkFile(file, suffix, misses, cite) {
  const text = readFileSync(file, 'utf8');
  for (const name of suffix.match(/::(\w+)/g)?.map((n) => n.slice(2)) ?? []) {
    // PHP and JS declare functions, constants and enum cases by keyword; Dart and others are matched as a whole word.
    const code = /\.(php|mjs)$/.test(file) ? `(?:function\\s+&?|case\\s+|const\\s+)${name}\\b` : `\\b${name}\\b`;
    if (!new RegExp(code).test(text)) misses.push(`${cite}: "${name}" not found in file`);
  }
  for (const [, a, b] of suffix.matchAll(/:(\d+)(?:-(\d+))?/g)) {
    const lines = text.split('\n').length;
    if (Number(b ?? a) > lines) misses.push(`${cite}: line ${b ?? a} beyond the file's ${lines} lines`);
  }
}

const misses = [];
let count = 0;
for (const m of text.matchAll(CITE)) {
  if (/\bno $/.test(text.slice(0, m.index))) continue; // prose such as "there is no app/Jobs"
  const raw = m[1].replace(/[.,]+$/, '');
  const suffix = m[2] ?? '';
  for (const rel of expand(raw)) {
    const cite = rel + suffix;
    const target = path.join(root, rel.replace(/\/\*$/, ''));
    count++;
    if (!existsSync(target)) {
      misses.push(`${cite}: path does not exist`);
    } else if (rel.endsWith('/*') && readdirSync(target).length === 0) {
      misses.push(`${cite}: directory is empty`);
    } else if (suffix && statSync(target).isFile()) {
      checkFile(target, suffix, misses, cite);
    }
  }
}

if (misses.length) {
  console.error(`${misses.length} citation problem(s) in ${path.relative(root, readme)}:\n- ${misses.join('\n- ')}`);
  process.exit(1);
}
console.log(`OK: ${count} citations checked in ${path.relative(root, readme)}`);
