// Builds app/assets/yomihub_i18n/<lang>.json: only the texts the app uses.
//  keys  = every tr('…') / tr("…") literal in app/lib (Dart string escapes resolved)
//  value = app's own translations (app/i18n/<lang>.json, e.g. new app texts)
//          first, then YomiHub's translation (overlay/assets/yomihub_i18n).
// Usage: node scripts/dev/i18n_subset.mjs "<YomiHub>/overlay/assets/yomihub_i18n"
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const src = process.argv[2];
const libDir = path.join(repo, 'app', 'lib');
const own = path.join(repo, 'app', 'i18n');
const out = path.join(repo, 'app', 'assets', 'yomihub_i18n');

const files = [];
(function walk(d) {
  for (const e of fs.readdirSync(d, { withFileTypes: true })) {
    const p = path.join(d, e.name);
    if (e.isDirectory()) walk(p);
    else if (p.endsWith('.dart')) files.push(p);
  }
})(libDir);

const BS = String.fromCharCode(92); // backslash
function unesc(s) {
  let r = '';
  for (let i = 0; i < s.length; i++) {
    const c = s[i];
    if (c !== BS) { r += c; continue; }
    const n = s[++i];
    if (n === 'n') r += '\n';
    else if (n === 't') r += '\t';
    else if (n === 'r') r += '\r';
    else if (n === 'u') {
      if (s[i + 1] === '{') { const j = s.indexOf('}', i); r += String.fromCodePoint(parseInt(s.slice(i + 2, j), 16)); i = j; }
      else { r += String.fromCharCode(parseInt(s.slice(i + 1, i + 5), 16)); i += 4; }
    } else r += n;
  }
  return r;
}

// tr( followed by one or more adjacent string literals
const lit = "'(?:[^'\\\\\\n]|\\\\.)*'|\"(?:[^\"\\\\\\n]|\\\\.)*\"";
const re = new RegExp('\\btr(?:Notes)?\\(\\s*((?:(?:' + lit + ')\\s*)+)', 'g');
const one = new RegExp(lit, 'g');
const keys = new Set();
for (const f of files) {
  const t = fs.readFileSync(f, 'utf8');
  for (const m of t.matchAll(re)) {
    const parts = [...m[1].matchAll(one)].map(x => unesc(x[0].slice(1, -1)));
    const k = parts.join('');
    if (k.includes('$')) continue; // interpolated: not a static key
    keys.add(k);
  }
}
// Texts passed to tr() indirectly (e.g. `tr(e.value)` over a const map such as
// the country list in vpn_tunnels.dart): any plain string literal in app/lib that
// YomiHub's English file translates is kept too.
const yhEn = JSON.parse(fs.readFileSync(path.join(src, 'en.json'), 'utf8'));
const ownEn = fs.existsSync(path.join(own, 'en.json')) ? JSON.parse(fs.readFileSync(path.join(own, 'en.json'), 'utf8')) : {};
for (const f of files) {
  const t = fs.readFileSync(f, 'utf8');
  for (const m of t.matchAll(one)) {
    const k = unesc(m[0].slice(1, -1));
    if (k.length > 1 && !k.includes('$') && (k in yhEn || k in ownEn) && /[^\x00-\x7F]/.test(k)) keys.add(k);
  }
}
const sorted = [...keys].sort();
fs.mkdirSync(out, { recursive: true });
fs.writeFileSync(path.join(repo, 'app', 'i18n', 'KEYS.json'), JSON.stringify(sorted, null, 2) + '\n');
const langs = fs.readdirSync(src).filter(f => f.endsWith('.json'));
const report = [];
for (const f of langs) {
  const yh = JSON.parse(fs.readFileSync(path.join(src, f), 'utf8'));
  const p = path.join(own, f);
  const mine = fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, 'utf8')) : {};
  const o = {};
  const miss = [];
  for (const k of sorted) {
    const v = mine[k] ?? yh[k];
    if (v != null && v !== '') o[k] = v; else miss.push(k);
  }
  report.push(`${f.replace('.json', '')}: ${Object.keys(o).length}/${sorted.length}` + (miss.length ? ` (missing ${miss.length})` : ''));
  if (f === 'en.json') fs.writeFileSync(path.join(repo, 'app', 'i18n', 'MISSING_en.json'), JSON.stringify(miss, null, 2) + '\n');
  fs.writeFileSync(path.join(out, f), JSON.stringify(o, null, 1) + '\n');
}
fs.writeFileSync(path.join(repo, 'app', 'i18n', 'COVERAGE.txt'), report.join('\n') + '\n');
console.log(`keys ${sorted.length}, languages ${langs.length}`);
console.log(report.filter(l => l.startsWith('en:') || l.startsWith('ja:') || l.startsWith('ar:')).join('\n'));
