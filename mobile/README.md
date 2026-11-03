# Rawq Flutter app

Arabic RTL iOS and Android client for chalet management. See [the project README](../README.md) for setup, backend configuration, build commands and distribution status.

Entry point: `lib/main.dart`. Authenticated JSON transport and secure native session storage: `lib/api.dart`. Synced account data: `lib/controller.dart`. Real pages and editors: `lib/screens/`.

The bundled font works offline. Actual data is stored by the backend. Debug APKs include a backend connection setting on the login page. Production builds require an HTTPS endpoint supplied with `--dart-define=API_BASE_URL=...`. There is no demo login or pre-created account.
