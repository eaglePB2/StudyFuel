// Usage: node tools/docs/check-citations.mjs [file ...]   (run from the repo root)
// Default files: docs/architecture/README.md, docs/architecture/src/*.html and docs/architecture/*.svg.
// Checks every repo path cited: the file or directory exists, `path::name` finds the symbol in the file, and any
// `:line` / `:a-b` lies inside the file. Diagram footers cite PHP as `Services/OrderCapture.php::capture`, relative to
// backend/app: that must resolve to exactly one file there. Bare file names without `::` are not checked.
// Exit 1 with the misses, 0 with a count.
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const arch = path.join(root, 'docs/architecture');
const files = process.argv.length > 2
  ? process.argv.slice(2).map((f) => path.resolve(f))
  : [path.join(arch, 'README.md'),
     ...readdirSync(path.join(arch, 'src')).filter((f) => f.endsWith('.html')).map((f) => path.join(arch, 'src', f)),
     ...readdirSync(arch).filter((f) => f.endsWith('.svg')).map((f) => path.join(arch, f))];

// Short footer form: [Dir/]File.php::name, resolved under backend/app.
const PARTIAL = /(?<![\w/])((?:[A-Z]\w*\/)*[A-Z]\w*\.php)(::\w+)/g;
const appFiles = [];
(function walk(d) {
  for (const e of readdirSync(d, { withFileTypes: true })) {
    const f = path.join(d, e.name);
    e.isDirectory() ? walk(f) : appFiles.push(f.split(path.sep).join('/'));
  }
})(path.join(root, 'backend/app'));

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
for (const readme of files) {
const text = readFileSync(readme, 'utf8');
const where = path.relative(root, readme);
for (const m of text.matchAll(CITE)) {
  if (/\bno $/.test(text.slice(0, m.index))) continue; // prose such as "there is no app/Jobs"
  const raw = m[1].replace(/[.,]+$/, '');
  const suffix = m[2] ?? '';
  for (const rel of expand(raw)) {
    const cite = `${where}: ${rel}${suffix}`;
    let target = path.join(root, rel.replace(/\/\*$/, ''));
    // Diagram labels write Laravel paths without the backend/ prefix (`app/Models`).
    if (!existsSync(target) && existsSync(path.join(root, 'backend', rel))) target = path.join(root, 'backend', rel);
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
for (const m of text.matchAll(PARTIAL)) {
  count++;
  const hits = appFiles.filter((f) => f.endsWith('/' + m[1]));
  if (hits.length !== 1) misses.push(`${where}: ${m[1]}${m[2]}: ${hits.length ? 'ambiguous' : 'no such file'} under backend/app`);
  else checkFile(hits[0], m[2], misses, `${where}: ${m[1]}${m[2]}`);
}
}

if (misses.length) {
  console.error(`${misses.length} citation problem(s):\n- ${misses.join('\n- ')}`);
  process.exit(1);
}
console.log(`OK: ${count} citations checked in ${files.length} files`);
