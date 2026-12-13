// Spark Lingo's web loader. The fallback fonts the engine draws text with
// (Roboto, Noto for every script, emoji) come from our own site, never from a
// font CDN: scripts/build_flutter_web.sh places them in
// fonts/fallback/ and scripts/check_flutter_web.mjs fails a build without them.
{{flutter_js}}
{{flutter_build_config}}
_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: "fonts/fallback/",
  },
});
