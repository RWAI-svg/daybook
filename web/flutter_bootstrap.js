{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine({
      // Characters the bundled fonts lack show as boxes instead of being fetched
      // from an outside host. The engine appends the font it wants after the "?",
      // so every request gets this bundled font and is not retried.
      fontFallbackBaseUrl: 'assets/assets/fonts/roboto/Roboto-Regular.ttf?missing=',
    });
    await appRunner.runApp();
  },
});
