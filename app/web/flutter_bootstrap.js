{{flutter_js}}
{{flutter_build_config}}

// Shows a splash screen, the app icon on a matching background, while the
// app loads, removing it once the app has started. See:
// https://docs.flutter.dev/platform-integration/web/initialization
//
// The background is the theme's primary container colour, from
// `ColorScheme.fromSeed` in app/lib/main.dart, as are the background in
// app/assets/icon/icon.svg and the colours in manifest.json. Keep them in
// step.
const background = '#EBDDFF';

// The page shares the splash's background, so that nothing flashes if the
// splash is removed a moment before the app's first frame.
document.body.style.backgroundColor = background;

const splash = document.createElement('div');
Object.assign(splash.style, {
  position: 'fixed',
  inset: '0',
  display: 'flex',
  alignItems: 'center',
  justifyContent: 'center',
  backgroundColor: background,
});

// The 512px icon, shown at 192px, so that it stays sharp on high-density
// screens.
const icon = document.createElement('img');
icon.src = 'icons/Icon-512.png';
icon.alt = 'Spoiled Supper';
icon.width = 192;
icon.height = 192;

splash.appendChild(icon);
document.body.appendChild(splash);

_flutter.loader
  .load({
    serviceWorkerSettings: {
      serviceWorkerVersion: {{flutter_service_worker_version}},
    },
    onEntrypointLoaded: async function (engineInitializer) {
      try {
        const appRunner = await engineInitializer.initializeEngine();
        await appRunner.runApp();
      } finally {
        // Also removed if the app fails to start, so that the splash
        // doesn't hide the failure.
        splash.remove();
      }
    },
  })
  .catch(function (error) {
    splash.remove();
    throw error;
  });
