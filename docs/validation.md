# Validation — 2026-11-03

- Backend: 14 passing tests using an actual HTTP server and file-backed SQLite.
- Flutter: seven passing tests.
- Flutter analysis: no issues found.

Backend coverage includes account authentication, owner isolation, exact prices, invalid dates, concurrent overlap prevention, maintenance/cancellation, cross-month reports, expenses, notifications, hashing/logout, deletion and persistence across restart.

Flutter coverage includes Arabic/Persian monetary input, CSV formula protection, expired-session clearing, retaining loaded records after network failure, navigation and saving an expense, enlarged system text and input validation. Widget tests use a mock HTTP transport.

Native photo selection, Keychain/Keystore persistence and share-sheet behaviour still require device acceptance testing. No iPhone has been paired or used. In-app notifications are implemented; background OS push is not. The backend is not publicly hosted.

The iOS workflow is supplied but has not run. There is no generated IPA because no compatible Apple SDK/macOS builder is configured in this workspace. See `ios-build.md` for checked xtool/xcross prerequisites. Android signature and archive have been verified; build details are in docs/build-status.json.

Android APK build succeeded. APK Signature Scheme v2 verification passed. Its Flutter engine targets ARM64; native-device execution has not been performed.
