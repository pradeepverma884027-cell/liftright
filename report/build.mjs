// Inline the Dart pipeline's exported demo sessions into the report template
// -> dist/ single file. Regenerate the data first with `npm run demo-data`.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const read = (p) => readFileSync(join(root, p), 'utf8');
const data = JSON.stringify(JSON.parse(read('report/demo_sessions.json')));
const html = read('report/template.html')
  .replace('/*__DEMO__*/', () => data.replace(/<\//g, '<\\/'));
mkdirSync(join(root, 'dist'), { recursive: true });
const out = join(root, 'dist', 'LiftRight_PRD_v2.0.html');
writeFileSync(out, html);
console.log('wrote', out, (html.length / 1024).toFixed(1) + ' KiB');
