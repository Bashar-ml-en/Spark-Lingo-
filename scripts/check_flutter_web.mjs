#!/usr/bin/env node
// Fails when a Flutter web build would make learners' browsers ask another
// site: CanvasKit must be bundled, the loader must point fonts at our site,
// and every font the engine may ask for must be there.
//   node scripts/check_flutter_web.mjs [build dir] [--flutter-root DIR]
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { execFileSync } from 'node:child_process';
import { fallbackFontPaths } from './fallback_fonts.mjs';

const args = process.argv.slice(2);
const i = args.indexOf('--flutter-root');
const flutterRoot = resolve(
  i >= 0 ? args.splice(i, 2)[1] : dirname(dirname(execFileSync('which', ['flutter']).toString().trim())),
);
const build = resolve(args[0] ?? 'build/flutter_web');
const problems = [];

const bootstrap = existsSync(join(build, 'flutter_bootstrap.js')) ? readFileSync(join(build, 'flutter_bootstrap.js'), 'utf8') : '';
if (!bootstrap) problems.push('flutter_bootstrap.js is missing');
if (!/fontFallbackBaseUrl:\s*"fonts\/fallback\/"/.test(bootstrap)) {
  problems.push('flutter_bootstrap.js does not set fontFallbackBaseUrl to "fonts/fallback/" (is web/flutter_bootstrap.js in use?)');
}
if (!/"useLocalCanvasKit":\s*true/.test(bootstrap)) {
  problems.push('CanvasKit is not local: build with --no-web-resources-cdn');
}
const canvaskit = join(build, 'canvaskit');
if (!existsSync(canvaskit) || !readdirSync(canvaskit).some((f) => f.endsWith('.wasm'))) {
  problems.push('canvaskit/*.wasm is missing from the build');
}
const missing = fallbackFontPaths(flutterRoot).filter((p) => !existsSync(join(build, 'fonts/fallback', p)));
if (missing.length) problems.push(`${missing.length} fallback fonts missing, e.g. ${missing[0]} (run scripts/fetch_fallback_fonts.mjs)`);
if (!existsSync(join(build, 'fonts/fallback/LICENSES.md'))) problems.push('fonts/fallback/LICENSES.md is missing');

if (problems.length) {
  console.error(`Flutter web build ${build} is not self-contained:\n- ${problems.join('\n- ')}`);
  process.exit(1);
}
console.log(`Flutter web build ${build}: CanvasKit and all fallback fonts are served locally.`);
