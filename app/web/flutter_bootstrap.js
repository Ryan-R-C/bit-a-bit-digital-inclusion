{{flutter_js}}
{{flutter_build_config}}

// The app bundles its own font (design_system). A glyph missing from it must
// not be fetched from Google's font server (privacy and weak school
// internet, CLAUDE.md rules 1 and 3), so the fallback points at the app.
_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: "assets/fallback-fonts/",
  },
});
