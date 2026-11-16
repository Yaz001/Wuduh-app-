# رَوق / Rawq

Version 1.1.2 redesigns the existing application with adaptive Apple-inspired UI, Arabic/English and light/dark support. It includes the official Omani rial artwork and corrected Cupertino Arabic font fallback. Normal sign-in uses the real backend. At the owner's latest request, the 1.1.2 mobile review builds additionally enable a separate offline sample account with local JSON data; see [local test account](docs/design/local-test-account.md). See [design and validation notes](docs/design/README.md).


A real Flutter application for iOS and Android, with a Node.js API and persistent SQLite storage. This is the implementation of the approved Arabic chalet-management design, including the refined expenses page. The HTML design review is separate and is not the mobile application.

## Included

- Arabic RTL interface, bundled Arabic font, Omani rial amounts stored as integer baisa.
- Registration/login, securely stored device sessions, logout and password-confirmed account deletion.
- Multiple properties, optional JPEG/PNG property photos, weekday/weekend and seasonal prices.
- Booking creation/editing/cancellation, database-enforced overlap protection, exclusive checkout dates, maintenance blocks.
- Calendar by property and month. Friday/Saturday weekend rates; manually adjustable booking totals.
- Expense creation/editing/deletion with property, category, amount and date.
- Monthly reports, expected booking value, completed-stay revenue, occupancy and CSV sharing.
- Persistent in-app booking notifications, marked read per account; refresh every 30 seconds while the app is active.
- Compact controls, fade/slide transitions, bottom sheets and reduced-motion support.

No booking marketplace, payments, deposits, worker accounts or cleaning-task workflow is included. Notifications are **in-app only**; OS push when the app is closed requires an additional APNs/FCM integration. This backend is implemented and locally tested, not publicly hosted by default.

## Repository

- `mobile/`: Flutter source and generated iOS/Android projects; `pubspec.lock` is committed.
- `backend/`: Node 24 API, schema, tests, Dockerfile and online backup script.
- `docs/`: API, deployment and iOS build notes.
- `.github/workflows/mobile-builds.yml`: manually triggered Android APK and **unsigned** iOS IPA build jobs. The dedicated iOS workflow has now run successfully on a hosted macOS runner; see docs/ios-build.md.

## Run the backend

Requires Node 24 or newer. There are no third-party runtime npm dependencies.

```sh
cd backend
npm test
npm start
```

Default API: `http://localhost:8080/v1`; health check: `GET /health`. The SQLite database is created at `backend/data/rawq.sqlite`. Accounts start empty; no demo user or password is installed.

Environment variables:

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `8080` | HTTP port |
| `HOST` | `0.0.0.0` | Bind address |
| `DATABASE_PATH` | `data/rawq.sqlite` | Persistent database path |
| `ALLOWED_ORIGINS` | empty | Comma-separated exact browser origins; native apps do not need CORS |

Alternatively, from this directory:

```sh
docker compose up --build -d
```

Docker binds `127.0.0.1:8080` and persists the database in `rawq_data`. Put an HTTPS reverse proxy in front of it for public use. Docker configuration is supplied; local tests use Node directly.

## Run Flutter

Developed with Flutter 3.47.9 / Dart 3.13.7. Use that version or a compatible newer stable SDK.

```sh
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=https://YOUR-API-HOST/v1
```

Local development:

- Android emulator: default `http://10.0.2.2:8080/v1`.
- iOS simulator: default `http://127.0.0.1:8080/v1`.
- Physical Android test device: on the login screen select `إعداد اتصال التجربة`, and enter your reachable backend URL, such as `http://192.168.1.20:8080/v1`. The phone must be able to reach that server. This setting exists only in debug/profile builds and is saved securely.
- Release requests require HTTPS. The API URL is build configuration, not a credential.

```sh
flutter analyze
flutter test
flutter build apk --debug --target-platform android-arm64 --dart-define=API_BASE_URL=https://YOUR-API-HOST/v1
```

The debug APK is installable for testing, not a Google Play release. For a production Android release configure your own upload key, application identifier, API endpoint and store metadata.

On a Mac with Xcode, after selecting your development team:

```sh
flutter build ipa --release --dart-define=API_BASE_URL=https://YOUR-API-HOST/v1
```

For a compiled but unsigned iOS package, the supplied macOS CI job runs `flutter build ios --release --no-codesign`, then packages the actual built `Runner.app` into `Payload/`. An unsigned IPA cannot be installed on a normal iPhone until it is signed with appropriate provisioning. No device installation is performed by the workflow.

## Accounting conventions

Money is integer baisa throughout the API: `65000` = OMR 65.000. Revenue is recognised **in the checkout month, once checkout day has arrived in Oman**. A stay starting in October and ending in November therefore appears as November revenue. This is an operating report, not an audited accounting ledger or confirmation that money was collected. Expenses are recognised by their entered date. Upcoming booking value is separate. Occupancy counts booked nights intersecting the report month; maintenance and cancelled bookings are excluded.

Month filters use Oman civil dates. CSV export includes all stored bookings/expenses, clearly labelled by status, so it is not presented as a month-only report. Spreadsheet formulas in user text are neutralised.

## Backups

```sh
cd backend
node scripts/backup.mjs
```

Uses SQLite's online backup API, including committed WAL contents. Keep copies outside the running server. To restore, stop the API, replace the database with a known backup, remove obsolete `-wal`/`-shm` files belonging to the old stopped database, then start the API. A single API instance with persistent storage is the supported deployment model; do not scale replicas against separate SQLite files.

## Remaining distribution requirements

Public hosting/domain, TLS configuration, platform signing, store accounts, privacy policy/support contact and native device acceptance testing belong to deployment. No Apple account, certificate or device was connected in this workspace. See `docs/ios-build.md` for the verified iOS artifact and the xtool/xcross investigation.
