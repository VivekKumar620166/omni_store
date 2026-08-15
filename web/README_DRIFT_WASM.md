# Flutter Web Drift SQLite WASM Setup

`custom_service_worker.js` currently handles service-worker lifecycle only. Background network dispatch is intentionally disabled until the order/visit API contract is available; local outbox rows remain in Drift and are not sent by the service worker.

Before running a production Flutter Web build (`flutter build web`), place the two matching SQLite WebAssembly runtime files inside this `web/` directory:

1. `web/sqlite3.wasm` (matching `sqlite3` `2.9.x` release from https://github.com/simolus3/sqlite3.dart/releases)
2. `web/drift_worker.js` (matching `drift` `2.21.x` release from https://github.com/simolus3/drift/releases)

Recommended Web Server Headers for multi-tab OPFS performance:
- MIME type for `.wasm`: `application/wasm`
- `Cross-Origin-Opener-Policy: same-origin`
- `Cross-Origin-Embedder-Policy: require-corp`

(If OPFS headers are absent or the browser is in private/incognito mode, `drift_flutter` automatically falls back to IndexedDB.)
