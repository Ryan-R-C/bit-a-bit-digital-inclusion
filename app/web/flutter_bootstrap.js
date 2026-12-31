{{flutter_js}}
{{flutter_build_config}}

// Offline use (app/web/service_worker.js). Registered after the first frame, so
// that caching does not compete with the first load on a weak connection. The
// relative URL resolves against <base href>, so any base path works.
if ("serviceWorker" in navigator) {
  window.addEventListener(
    "flutter-first-frame",
    async () => {
      try {
        const registration =
          await navigator.serviceWorker.register("service_worker.js");
        // Sent without waiting for the install to end: on a slow connection
        // the app may be closed before that.
        const loaded = performance.getEntriesByType("resource").map((e) => e.name);
        const { installing, waiting, active } = registration;
        for (const worker of [installing, waiting, active]) {
          worker?.postMessage({ loaded });
        }
      } catch (error) {
        console.warn("Offline cache unavailable:", error);
      }
    },
    { once: true },
  );
}

// The app bundles its own font (design_system). A glyph missing from it must
// not be fetched from Google's font server (privacy and weak school
// internet, CLAUDE.md rules 1 and 3), so the fallback points at the app.
_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: "assets/fallback-fonts/",
  },
});
