// Inline core/pipeline.js and core/synth.js into the report template -> dist/ single file.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const read = (p) => readFileSync(join(root, p), 'utf8');
const safe = (js) => js.replace(/<\/script/gi, '<\\/script');
const html = read('report/template.html')
  .replace('/*__CORE__*/', () => safe(read('core/pipeline.js')))
  .replace('/*__SYNTH__*/', () => safe(read('core/synth.js')));
mkdirSync(join(root, 'dist'), { recursive: true });
const out = join(root, 'dist', 'LiftRight_PRD_v1.1.html');
writeFileSync(out, html);
console.log('wrote', out, (html.length / 1024).toFixed(1) + ' KiB');
