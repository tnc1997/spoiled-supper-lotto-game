{{flutter_js}}
{{flutter_build_config}}

// Shows a splash screen, the app icon on a matching background, while the
// app loads, removing it once the app has started. See:
// https://docs.flutter.dev/platform-integration/web/initialization
const splash = document.createElement('div');
splash.style.cssText =
  'position: fixed; inset: 0; display: flex; align-items: center; ' +
  'justify-content: center; background-color: #EBDDFF;';

const icon = document.createElement('img');
icon.src = 'icons/Icon-192.png';
icon.alt = 'Spoiled Supper';
icon.width = 192;
icon.height = 192;

splash.appendChild(icon);
document.body.appendChild(splash);

_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
    splash.remove();
  },
});
