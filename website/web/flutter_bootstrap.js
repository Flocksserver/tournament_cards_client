{{flutter_js}}
{{flutter_build_config}}

// Render Flutter into #app below the TT-Hub header (embedded mode) and start it
// once the header has picked the language, so the app opens in the same one.
const shellReady = Promise.race([
  customElements.whenDefined('tt-header'),
  new Promise((resolve) => setTimeout(resolve, 2000)),
]);

_flutter.loader.load({
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}},
  },
  onEntrypointLoaded: async (engineInitializer) => {
    await shellReady;
    const appRunner = await engineInitializer.initializeEngine({
      hostElement: document.querySelector('#app'),
    });
    await appRunner.runApp();
  },
});
