// Usage: node tools/docs/check-citations.mjs [file ...]   (run from the repo root)
// Default files: docs/architecture/README.md, docs/architecture/src/*.html and docs/architecture/*.svg.
// Checks every repo path cited: the file or directory exists, `path::name` finds the symbol in the file, and any
// `:line` / `:a-b` lies inside the file. Diagram footers cite PHP as `Services/OrderCapture.php::capture`, relative to
// backend/app: that must resolve to exactly one file there. Bare file names without `::` are not checked, but any
// `X.php::...` text that no pattern claims is reported, never skipped.
// Not citations, never checked: any `scheme://...` URL, only up to the next whitespace, quote, `<`, `>`, `)`, `]` or
// backtick (text after that is still checked, e.g. `<a href="https://x">backend/app/X.php::y</a>`), and every line containing `citation-ignore` (put it in an HTML
// comment, or in prose, on a line that writes `.php::` as syntax). The marker hides the WHOLE line, real cites included, so keep it
// on short lines; the OK summary prints how many lines were skipped. A real broken cite on any other line still fails.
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

// Short footer form: [dir/]File.php::name, resolved under backend/app. Any case: a lowercase dir (`routes/api.php::x`) is
// matched and reported when it does not resolve, never skipped.
const PARTIAL = /(?<![\w/.-])((?:[\w.-]+\/)*[\w.-]+\.php)(::\w+)/g;
// Anything that looks like a PHP cite (`...php::`). If neither CITE nor PARTIAL claimed it, it fails loudly.
const PHP_CITE_LIKE = /[\w./-]*\.php::[^\s<>"')\]`,;]*/g;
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
let ignored = 0;
for (const readme of files) {
// Blank (not delete) URLs and marked lines so match indexes stay put.
const blank = (m) => m.replace(/\S/g, ' ');
const text = readFileSync(readme, 'utf8').replace(/^.*citation-ignore.*$/gm, (l) => (ignored++, blank(l))).replace(/\b[a-z][\w+.-]*:\/\/[^\s"'<>)\]`]+/gi, blank);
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
const claimed = []; // [start, end) of every CITE match: PARTIAL must not re-read the tail of a full path
for (const m of text.matchAll(CITE)) claimed.push([m.index, m.index + m[0].length]);
const overlaps = (a, b) => claimed.some(([s, e]) => a < e && b > s);
const partials = [...text.matchAll(PARTIAL)].filter((m) => !overlaps(m.index, m.index + m[0].length));
for (const m of partials) {
  count++;
  const hits = appFiles.filter((f) => f.endsWith('/' + m[1]));
  if (hits.length !== 1) misses.push(`${where}: ${m[1]}${m[2]}: ${hits.length ? 'ambiguous' : 'no such file'} under backend/app`);
  else checkFile(hits[0], m[2], misses, `${where}: ${m[1]}${m[2]}`);
}
const phpCited = [...[...text.matchAll(CITE)].filter((m) => m[2]?.includes('::')), ...partials];
for (const t of text.matchAll(PHP_CITE_LIKE)) {
  if (!phpCited.some((m) => m.index < t.index + t[0].length && m.index + m[0].length > t.index)) {
    misses.push(`${where}: ${t[0]}: looks like a PHP citation but matches no known form`);
  }
}
}

if (misses.length) {
  console.error(`${misses.length} citation problem(s):\n- ${misses.join('\n- ')}`);
  process.exit(1);
}
console.log(`OK: ${count} citations checked in ${files.length} files (${ignored} line(s) skipped by citation-ignore)`);
