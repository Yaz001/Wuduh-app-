> **1.1.2:** The owner requested local sample data again, restricted to the explicit review-build account. Current behavior and credentials: [local test account](design/local-test-account.md). The older implementation below is historical.

> Historical 1.0.2 documentation. Offline demo mode was removed in 1.1.0 at the owner's request. Current builds use real backend authentication and contain no demo records or login bypass.

# Offline demonstration account (1.0.2)

Tap **تجربة بدون إنترنت** on the welcome screen. You can also log in with `demo@rawq.app` / `RawqDemo123`. Existing signed-in users can open the account menu and choose **فتح حساب التجربة بدون إنترنت**. This switches the local session only; existing server data stays on the backend.

Demo requests are dispatched to an on-device repository before HTTP. No laptop, adb reverse, backend process, hosted API, Apple ID or internet connection is required to explore the demo. It starts with two chalets, bookings and expenses. Property editing/photos, bookings/cancellation/conflict checks, seasonal pricing/quotes, expenses, month reports, in-app notices and CSV export use this local dataset. CSV export invokes the platform share sheet.

The demo JSON snapshot and demo session are stored using Flutter Secure Storage. Changes survive closing/reopening the application and logout/login. Data is local to that installation; it is not synchronized, backed up remotely, migrated to a real account or shared across devices. Uninstalling the app can remove the local data. Demo account deletion resets the sample dataset. Normal backend accounts remain separate and require their configured backend.

Reports retain the original four-card style. The main Reports and Properties pages have bounded height and no vertical scroll. Chalet performance opens in a separate sheet with explicit previous/next navigation. Forms and other tabs keep their existing scrolling where needed.

Validation: Flutter analyzer clean and 11 tests pass, including a deliberately unreachable HTTP client, demo CRUD/season quotes/conflict rollback, integer baisa reports, persistence/reopen/logout/re-entry, one-tap offline entry, fixed mobile layouts and 160% system text tests. A separate capture test also rendered the actual offline pages with the Arabic font.

Android APK is signed for installation using the existing development certificate, not a Play Store production upload key. The iOS IPA is an ARM64 profile build and still requires Apple signing for the selected device.
