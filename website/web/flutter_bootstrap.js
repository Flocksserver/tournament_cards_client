{{flutter_js}}
{{flutter_build_config}}

// Render Flutter into #app below the TT-Hub header (embedded mode) and start it
// once the header has picked the language, so the app opens in the same one.
const shellReady = Promise.race([
  customElements.whenDefined('tt-header'),
  new Promise((resolve) => setTimeout(resolve, 2000)),
]);

// No service worker: the server answers with no-cache, so a deploy is live at the next visit.
window.addEventListener('flutter-first-frame', () => document.querySelector('.app-loading')?.remove(), { once: true });

_flutter.loader.load({
  onEntrypointLoaded: async (engineInitializer) => {
    await shellReady;
    const appRunner = await engineInitializer.initializeEngine({
      hostElement: document.querySelector('#app'),
    });
    await appRunner.runApp();
  },
});
