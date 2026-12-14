> **1.1.2 update:** At the owner's latest request, review mobile builds enable the separate offline JSON sample account. See [local test account](local-test-account.md). Earlier real-only statements below describe 1.1.0–1.1.1; normal builds still use real API authentication.

# Rawq Apple-inspired UI · 1.1.0

This redesign modifies the existing Flutter app on `design/apple-ui-20261116`, based on `ab9bf41`. It retains the five tabs, all forms and detail views, all existing API routes, real authentication, SQLite backend, integer-baisa calculations. No package upgrades or third-party packages were added. Flutter stays at 3.47.9.

## Completed presentation coverage

| Screen or flow | Changes |
| --- | --- |
| Sign in / registration | Updated type hierarchy, adaptive inputs and progress, locale/appearance access; existing validation retained; demo action removed |
| Test API connection dialog | Localized, theme-aware fields and validation; endpoint behavior retained |
| Home | Direction-aware photographic summary with readable inverse colors, grouped cards and press feedback; existing content/actions retained |
| Bookings | Adaptive property selector, localized dates/weekdays, RTL/LTR arrows, searchable booking list; calendar and per-day availability logic retained |
| Day / booking details | Rounded interactive sheets and adaptive cancellation confirmation; edit/cancel requests retained |
| Properties | Non-scrolling, paged property cards, original photo/prices/actions; compact accessible arrangement on short screens |
| Seasonal prices | Adaptive action menu, themed season list and confirmation; original season creation/deletion retained |
| Expenses / expense details | Quiet monthly total, searchable grouped rows and interactive edit/delete sheet; totals and filters remain independent |
| Reports | Original four-card hierarchy; no vertical page scroll; export remains accessible in the header on cramped layouts |
| Property report details | Separate paged sheet, original figures and occupancy retained |
| Property / booking / maintenance / expense / season editors | Grouped compact field rows with pinned Save actions, neutral sheet backgrounds, property/category choices and adaptive date pickers; original controllers and saving logic retained |
| Account | Theme-aware sheet, presentation preferences, logout/delete actions retained; demo action removed |
| Account deletion | Scrollable, localized password-confirmed dialog; original backend confirmation retained |
| Notifications | Grouped typography/colors, existing unread logic and notices retained; Cupertino navigation supports edge-swipe back |
| Empty, busy and failure states | Consistent iconography, colors, progress and localized feedback |

## Design system and motion

`mobile/lib/ui.dart` provides semantic light/dark/high-contrast colors, typography, 44-point minimum control targets, surfaces, press feedback, supported haptics, adaptive menus/selectors/date pickers/sheets/confirmations and tab bar. `presentation.dart` provides Arabic/English UI copy and separate stored appearance preferences. User-entered names, API category IDs and server records are not translated or mutated. Formatting and presentation are localized; API payloads, CSV business data and date keys remain unchanged.

The floating control bar uses one clipped Flutter `BackdropFilter` with a modest blur. It is a **Flutter glass simulation**, not native SwiftUI Liquid Glass. High Contrast or Accessible Navigation uses an opaque fallback. Content cards remain solid. Custom motion durations and press transforms honor Reduce Motion. Native-feeling components are Flutter Cupertino components, not claims of native SwiftUI views.

## Validation and previews

See `validation.md` for final check results. `previews/` contains real Flutter render captures using isolated API test fixtures, not generated UI mockups. The capture suite can be reproduced with:

```sh
cd mobile
flutter test test/visual_capture_test.dart \
  --dart-define=RAWQ_CAPTURE_DIR=/absolute/output/path \
  --dart-define=RAWQ_SDK=/path/to/flutter
```

The opt-in capture uses Roboto as the headless test substitute for the iOS system font; device font rendering can differ. Arabic uses the bundled app font.

## Practical limits

- Physical VoiceOver/TalkBack, keyboard behavior, photo permissions, device haptics and sustained GPU/frame performance require device verification; widget tests do not establish them.
- UIKit/SwiftUI native Liquid Glass is not bridged by this Flutter project. The documented fallback is used on all supported platforms.
- The iOS build is unsigned and needs the user's Apple signing. The Android CI artifact uses its CI development key. The previous installed app's original development keystore is not present in this new workspace; that key is required to deliver a compatible Android update under the existing signature. Do not uninstall an app containing local demo data just to bypass a signature mismatch.

## Real account mode and requested test login

At the owner's explicit request during implementation, the old demo buttons, sample repository and authentication bypass were removed. A legacy demo token signs out locally; its old snapshot is not uploaded or relabelled as live data. Real sessions and API routes stay intact.

The owner requested username `Yazan1` for testing. Login accepts an email or an optional unique username. An additive SQLite migration preserves existing accounts and creates a nullable username column plus case-insensitive unique index. Login checks the stored password hash; it does not apply the registration minimum to existing credentials. New email registrations still require at least 10 password characters.

`backend/scripts/create-test-account.mjs` creates a real account only when explicitly run. It takes `--username` and reads `RAWQ_TEST_PASSWORD` from the server environment. It never embeds the password in the app, prints it, creates business records, overwrites an existing account, or runs during server startup. Production setup additionally requires `RAWQ_ALLOW_TEST_ACCOUNT=1`. The requested account is created and verified in this workspace's local backend database; a different deployed/laptop database requires running this explicit setup there after updating the backend. No remote deployment or user device was modified.

Example PowerShell setup on the backend machine (enter the password supplied by the owner):

```powershell
cd PATH_TO_EXISTING_BACKEND
$env:RAWQ_TEST_PASSWORD = Read-Host 'Test account password'
node scripts/create-test-account.mjs --username Yazan1
Remove-Item Env:RAWQ_TEST_PASSWORD
npm start
```

The existing API configuration is preserved. No production hostname or hosting was invented, and no new server was deployed by the UI redesign.

## Latest visual revision

After the owner rejected the initial heavy form layout, all four editor forms were restructured rather than merely recolored. Expense editing now has a compact top Save action, a separate amount entry, one description row and one grouped property/category/date section. Property, booking/maintenance and seasonal-rate forms use grouped rows with a pinned header. Dark surfaces are neutral charcoal rather than a green background. The newer captures in `previews/` replace the rejected intermediate captures and have no demo banner.

## 1.1.1 follow-up

Corrected missing Arabic glyphs in Cupertino search, selector labels and actions, and Latin CSV glyph fallback in capture tests. All displayed money uses the original currency glyph Omani rial artwork, with preserved proportions, offline rendering, light/dark tint, left-of-numeral placement and accessible currency labels. Form amounts keep the same parsing and baisa values. Original artwork provenance is in `mobile/assets/currency/README.md`; no packages were added. Updated builds are version 1.1.1+5.
