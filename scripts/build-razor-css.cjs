// Build backend/wwwroot/css/site.css (Razor console) with the Tailwind v4 compiler
// installed in frontend/node_modules (run `npm ci` in frontend/ once). Same output as
// `@tailwindcss/cli -i input.css -o site.css --minify`. Usage: node scripts/build-razor-css.cjs
const path = require('path');
const fs = require('fs');
const repo = path.resolve(__dirname, '..');
const nm = path.join(repo, 'frontend', 'node_modules');
const req = require('module').createRequire(path.join(nm, '..', 'package.json'));
const { compile, optimize } = req('@tailwindcss/node');
const { Scanner } = req('@tailwindcss/oxide');

(async () => {
  const backend = path.join(repo, 'backend');
  const input = path.join(backend, 'wwwroot', 'css', 'input.css');
  const output = path.join(backend, 'wwwroot', 'css', 'site.css');
  const css = fs.readFileSync(input, 'utf8');
  const compiler = await compile(css, {
    base: path.dirname(input),
    onDependency() {},
    // backend/ has no node_modules: resolve @import "tailwindcss" from frontend/.
    customCssResolver: async (id) => (id === 'tailwindcss' ? path.join(nm, 'tailwindcss', 'index.css') : undefined),
  });
  const sources = [];
  if (compiler.root === null) sources.push({ base: backend, pattern: '**/*', negated: false });
  else if (compiler.root !== 'none') sources.push({ ...compiler.root, negated: false });
  sources.push(...compiler.sources);
  // The committed site.css was generated from the whole repo (Razor + React
  // sources); scan frontend/src too so no existing utility disappears.
  sources.push({ base: path.join(repo, 'frontend', 'src'), pattern: '**/*', negated: false });
  const scanner = new Scanner({ sources });
  const candidates = scanner.scan();
  const built = compiler.build(candidates);
  const out = optimize(built, { minify: true }).code;
  fs.writeFileSync(output, out);
  console.log(`site.css: ${out.length} bytes from ${scanner.files.length} files, ${candidates.length} candidates`);
})().catch((e) => { console.error(e); process.exit(1); });
