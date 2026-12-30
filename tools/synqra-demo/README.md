# SYNQRA Scholar Portfolio Demo

Built from https://github.com/nithishkumar2022020/Synqra (`05ac6e2`).

`demo_main.dart` launches the completed **SYNQRA Scholar** 4-module studio (`Sources`, `Ask`, `Verify`, `Keys` across **Obsidian Dark** and **Archival Vellum Light**) in deterministic `$0.00` offline showcase mode:
- Zero Firebase initialization and an offline HTTP client (`_OfflineShowcaseHttpClient`) so zero external network calls are made.
- Locally bundled `Roboto` (Regular/Italic/Medium/Bold, also aliased as `Helvetica Neue`), `Newsreader` (also aliased as `Iowan Old Style`), `JetBrainsMono` (also aliased as `SF Mono`), `Fraunces`, and `NotoSansSymbols2` fonts (`GoogleFonts.config.allowRuntimeFetching = false`) so strict CSP blocks zero font fetches and all UI text renders crisply offline.
- Pre-seeded showcase data on the **`Keys`** tab (`AIza••••9Q2` Gemini session key, `gsk_••••7Kp` Groq `Research Lab Vault` key, `csk-••••4Mx` Cerebras `Fast Synthesis Slot` key, 4 `$0.00` inference pool slots, and 5 W3C `traceparent` OpenTelemetry spans in `ShowcaseOtelTelemetryService`, filtering out offline `/health` probe noise).

## Rebuild Steps (in an isolated staging copy)

1. Stage a clean copy of `Synqra` (e.g. `/tmp/synqra_demo_fix`), copy `demo_main.dart` to `lib/demo_main.dart`, and copy `fonts/*.ttf` to `assets/fonts/` (registered in `pubspec.yaml`, including `Roboto`, `Helvetica Neue`, `Iowan Old Style`, `SF Mono`, `Newsreader`, `JetBrainsMono`, `Fraunces`, and `NotoSansSymbols2`).
2. Build the offline web bundle:
   ```bash
   flutter build web --release --target lib/demo_main.dart --base-href /synqra-preview/ --no-web-resources-cdn
   ```
3. Copy `build/web/` (excluding `*.symbols`) into `synqra-preview/`, keep `demo-cache-reset.js` (`synqra-demo-ready` postMessage handshake on `flutter-first-frame`), disable PWA service worker caching in `flutter_bootstrap.js` (`_flutter.loader.load();`), and retain the strict `Content-Security-Policy` meta tag in `synqra-preview/index.html`.
