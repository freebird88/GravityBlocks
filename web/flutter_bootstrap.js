{{flutter_js}}
{{flutter_build_config}}

(async () => {
  // GitHub Pages may keep an older Flutter service worker active on mobile.
  // Remove it and give the compiled app a fresh URL on every page load so a
  // newly deployed control layout is visible immediately.
  if ('serviceWorker' in navigator) {
    const registrations = await navigator.serviceWorker.getRegistrations();
    await Promise.all(registrations.map((registration) => registration.unregister()));
  }

  const cacheKey = Date.now();
  for (const build of _flutter.buildConfig.builds) {
    if (build.mainJsPath) {
      build.mainJsPath = `${build.mainJsPath}?v=${cacheKey}`;
    }
  }

  await _flutter.loader.load();
})();
