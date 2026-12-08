// The font files Flutter's web engine asks for, read from the installed SDK so
// the list always matches the Flutter version that builds the app.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

export const FONT_SOURCE = 'https://fonts.gstatic.com/s/';

export function engineDir(flutterRoot) {
  return join(flutterRoot, 'bin/cache/flutter_web_sdk/lib/_engine/engine');
}

/** Paths relative to the font base, e.g. "roboto/v32/….woff2". */
export function fallbackFontPaths(flutterRoot) {
  const dir = engineDir(flutterRoot);
  const paths = new Set();
  const data = readFileSync(join(dir, 'font_fallback_data.dart'), 'utf8');
  for (const m of data.matchAll(/'([a-z0-9]+\/v\d+\/[^']+\.(?:woff2|ttf))'/g)) paths.add(m[1]);
  // Roboto, the engine's default font, sits beside the Noto list.
  for (const f of ['canvaskit/fonts.dart', 'skwasm/skwasm_impl/font_collection.dart']) {
    const src = readFileSync(join(dir, f), 'utf8');
    for (const m of src.matchAll(/fontFallbackBaseUrl\}([a-z0-9]+\/v\d+\/[^']+\.(?:woff2|ttf))'/g)) paths.add(m[1]);
  }
  if (paths.size < 100) throw new Error(`only ${paths.size} fallback fonts found in ${dir}: has the engine changed?`);
  return [...paths].sort();
}
