# Wuduh - وضوح

Wuduh is a private, login-free expense tracker for Android and iOS. Its name
means "clarity" in Arabic. It
turns bank transaction messages into a clean ledger, then summarizes income,
expenses, categories, and month-to-month trends.

Wuduh is an independent personal budgeting app, designed and developed by Yazan Al Hasani.

## A closer look at the interface

These captures come from the implemented Flutter interface. All amounts,
transactions and account labels are fictional demonstration data.

| Overview | Ledger |
|---|---|
| ![Wuduh overview with fictional demo data](docs/screenshots/wuduh-dashboard.png) | ![Searchable local ledger](docs/screenshots/wuduh-ledger.png) |
| Reports | Dark mode |
| ![Category reports](docs/screenshots/wuduh-reports.png) | ![Dark-mode dashboard](docs/screenshots/wuduh-dark.png) |

[Transaction import screen](docs/screenshots/wuduh-import.png)

The interface brings together a balance overview, weekly spending, account-aware
transactions, category reports and an explicit message-import flow. The same
layout adapts to light and dark modes, with reusable cards and amount labels.

## What is included

- Animated splash and three-step onboarding
- Dashboard with balance, monthly totals, category donut, weekly bars, and
  recent activity
- On-device bank SMS parser for common English and Arabic transaction wording
- Amount, currency, direction, payee, date, and category extraction
- Bank sender, account/card type, and masked-digit extraction
- Automatic separation of multiple accounts or cards at the same bank
- Local account management and account-based ledger filtering
- Offline branded badges for popular Oman fuel, retail, telecom, café, delivery,
  transport, online-shopping, and banking names
- In-app supported-brand gallery backed by locally bundled, verified logo assets
- Android text-share, paste import, and optional notification-based automatic
  import without `READ_SMS`
- iOS Shortcut handoff through `wuduh://sms?body=[URL-encoded message]`
- Manual add, edit, details, and delete flows
- Search and filters for month, category, income, and expense
- Reports with category breakdowns and friendly smart insights
- Light/dark themes, currency selection, demo data, and local-data controls
- Custom Android adaptive/legacy and iOS launcher icons
- Consistent currency typography with light, medium, and bold weights

## Interface design

A calm mint-and-cream palette, readable money typography and account-aware
charts keep everyday finances easy to scan. The same visual language carries
through the dashboard, ledger, reports and import flow. Light and dark modes
are available.

## Privacy model

Wuduh does not contain a network client or analytics SDK. SMS parsing is
deterministic code that runs on the device. Extracted transactions and
preferences are stored in the app's private local preferences as JSON. Full SMS
bodies are discarded after extraction; a one-way local fingerprint is retained
only to prevent duplicate imports.

There is no registration, email, password, user account, or cloud
synchronization. The app opens directly into the local experience.

Android does not request SMS inbox access in the public store build. Users can
share or paste one bank alert into Wuduh, or optionally enable Android
Notification Access so matching bank SMS notifications are queued locally and
imported when Wuduh opens. iOS does not provide inbox access to third-party
apps, so Wuduh uses an explicit Shortcuts URL handoff.

Wuduh is a personal budgeting tool, not a bank or financial institution.
Merchant and bank names are used only to help users recognize transactions and
do not imply sponsorship or endorsement.

## Publishing

Draft store copy, a hostable privacy policy, the SMS automation strategy, the
iOS Shortcut blueprint, and the release checklist are in `store/`. Release signing is
configured to require the publisher's private credentials instead of silently
using a debug certificate.

The reviewed logo-source register and trademark note are in
`store/brand-assets.md`.

## Project structure

```text
lib/
  app/                 Application bootstrap
  core/                Theme and formatters
  data/
    local/             Local persistence
    repositories/      Transaction storage
    services/          Native message handoff bridge
  domain/
    models/            Finance entities
    services/          On-device SMS parser
  presentation/
    screens/           Product screens
    state/             App state and derived insights
    widgets/           Reusable cards, charts, and tiles
android/               Kotlin text-share and deep-link bridge
ios/                   Swift Shortcut/deep-link bridge
test/                  Parser, state, persistence, and UI smoke tests
```

## Run locally

Requirements: a Flutter SDK bundling Dart 3.10.8 or a compatible newer Dart 3.x SDK, plus a configured Android or iOS toolchain.

```bash
flutter pub get
flutter run
```

Useful verification commands:

```bash
flutter analyze
flutter test
flutter build apk --debug
```

Regenerate launcher icons after changing `assets/icons/app_icon.png`:

```bash
dart run flutter_launcher_icons
```

Regenerate the Omani rial font after updating the bundled source vectors:

```bash
python -m pip install fonttools
python tool/generate_omr_font.py
```

## iOS Shortcut setup

1. Add each account/card in Wuduh with bank name, nickname, and last 4 digits.
2. Create or install a Shortcut that receives message text.
3. URL-encode the incoming message content.
4. Open `wuduh://sms?body=[Encoded Text]`.

The app opens the analyzer with the extracted message ready for review.
The exact build steps for the shareable Shortcut are in
`store/ios-shortcut-blueprint.md`.

## Android import setup

1. Add each account/card in Wuduh with bank name, nickname, and last 4 digits.
2. For automatic import, open Settings → Automatic SMS setup and enable
   **Wuduh automatic import** in Android Notification Access.
3. Keep bank SMS previews visible in notifications.
4. Wuduh queues matching bank notification text locally and imports it when the
   app opens.

Manual share/copy import remains available. Both flows avoid reading the full
SMS inbox and keep the public Android build easier to explain in store review.

## Repository identity

The repository is named `new-app`; the application/package name is **Wuduh (وضوح)**. The package manifest requires Dart `^3.10.8`; use a Flutter SDK containing a compatible Dart version.

## Screenshots

The following captures were already present in this private repository. They show earlier UI states and sample-looking ledger values; their data provenance was not independently verified and the app was not rerun for this review.

| Home | Reports |
| --- | --- |
| <img src="docs/screenshots/wuduh-dashboard-current.png" alt="Existing Wuduh home capture" width="300"> | <img src="docs/screenshots/wuduh-onboarding-current.png" alt="Existing Wuduh reports capture" width="300"> |

Current captures are in [docs/screenshots](docs/screenshots). Earlier unverified design captures are excluded from the maintained source. 

```mermaid
flowchart LR
    Input[Share / paste / native notification handoff] --> Parser[On-device SMS parser]
    Parser --> Review[Transaction review and deduplication]
    Review --> Local[(Local preferences)]
    Local --> Ledger[Accounts and ledger]
    Local --> Reports[Dashboard and reports]
```

## Current interface verification

<img src="docs/screenshots/wuduh-dashboard-current.png" alt="Wuduh dashboard from a fresh local web session using repository-seeded sample transactions" width="320">

A new local Flutter web capture after onboarding. Displayed transactions come from the repository's sample seed in a fresh browser profile; no bank account was connected. The dashboard image is kept in this private repository.

Card actions now have keyboard/focus feedback and the shared muted-text color has stronger contrast. Flutter 3.50.3 web compilation passes; 23 tests pass with one existing test skipped. Static analysis has no errors/warnings but retains Material-import deprecation info. Native Android/iOS import flows were not rerun on devices.
