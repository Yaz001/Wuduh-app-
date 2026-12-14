# Validation record

Target: existing Rawq app, Flutter 3.47.9, version 1.1.0+4.

Local checks completed:

- `dart format` on changed Dart files and tests.
- `flutter analyze --no-pub`: clean after resolving all introduced errors/lints.
- `flutter test --no-pub`: 21 passing tests, with the optional visual capture test skipped in the default suite.
- Opt-in visual capture suite: passed and generated 26 screenshots from the actual Flutter UI, using isolated API fixtures that exist only under `test/`.
- `node --test test/*.test.mjs`: 18 passing backend tests, including the original 14 and username/migration/setup tests.
- Text/selected-tab contrast checks for light, dark and high contrast.
- Arabic RTL and English LTR; Android and iOS variants; 360×640 and enlarged text at 390×844; compact 320×568 at 160% text size.
- No vertical page scroll on Properties or Reports; compact layouts keep editing/export reachable.
- Real sign-in request dispatch, legacy demo-token migration, no demo credential bypass, saved real sessions, expense save with exact baisa.
- Additive username migration preserves legacy accounts; real username/email sign-in; new-registration password policy retained; test-account setup cannot silently overwrite a user or run during server startup.

CI build validation passed for source commit `8412cdaecd872a378c8e060c1618925622b2be78`:

- Android arm64 debug APK: built and uploaded successfully.
- iOS device profile build without codesigning: built and packaged successfully as an unsigned IPA on macOS.
- Web release build: passed.
- Formatting, analyzer, Flutter tests and backend tests: passed.

[Successful GitHub Actions run](https://github.com/Yaz001/new-app/actions/runs/43842341222). Android uses a fresh CI development signing key; it is a test build, not a verified in-place update for the previously installed APK. The IPA requires Apple signing before installation.

Not established by these checks: physical-device frame rates, VoiceOver/TalkBack usability sessions, gallery permissions on a phone, original Android signing-key availability, public backend hosting or a production deployment. No production data has been imported into previews and no device was installed or modified.

## 1.1.1 typography and Omani rial follow-up

Arabic-capable Cupertino text/picker/action styles, explicit search placeholder fonts, and bundled Latin fallback in headless captures correct the previously visible missing glyphs. All UI amounts use the currency glyph medium artwork, including inline summaries and form currency indicators. The symbol remains left of numerals in both directions and scales with system text; constrained amount groups scale down together instead of overflowing. CSV retains a plain ISO `OMR` currency header.

Asset provenance and unchanged-image source are documented in `mobile/assets/currency/README.md`. Direct currency glyph requests returned HTTP 503; the original currency glyph-attributed PNG was retrieved from the linked Commons mirror, not redrawn. The image is bundled for offline use; no new dependency or device Unicode support is required.

New regression coverage verifies sign position in RTL/LTR, bundled artwork, accessible amount labels with enlarged text, and Cupertino Arabic font fallback. Screenshots are refreshed from real rendered widgets. Version is 1.1.1+5; CI results for this follow-up are recorded separately below when available.

Local follow-up checks: **26 passing Flutter tests**, clean `flutter analyze --no-pub`, passing capture suite with 26 refreshed screenshots, and `git diff --check`. Additional RTL/LTR form tests verify symbol placement inside editable price fields as well as rendered money. Final source commit: `3cd6b13c8d5729bf4ce480b6e31717497ead678b`.

1.1.1 build results: **Android arm64 APK, unsigned iOS device profile IPA, and web release all succeeded** in [run 43919779610](https://github.com/Yaz001/new-app/actions/runs/43919779610). CI formatting, analysis and 26 Flutter tests also passed. All **18 backend tests passed locally and in CI**. The backend checkout delay resolved, and **all four CI jobs completed successfully**. Original Android signing-key and physical-device validation limits above still apply.

## 1.1.2 local JSON sample account

The owner's latest request adds fictional records for the explicit local test account. Mobile review builds enable `RAWQ_LOCAL_TEST_ACCOUNT=true`; normal builds default to server authentication. Local-account requests never reach the network; a normal account's network failure never switches into sample mode. User data and server APIs are unchanged.

Local verification: clean analyzer; **31 passing Flutter tests with the review-build flag enabled**, including offline username/password UI login, live HTTP isolation, incorrect password rejection, exact-baisa expense create/edit/delete, logout persistence, session restoration, notifications, quote/season/overlap/cancellation calculations, and unchanged RTL/LTR currency/accessibility coverage. The optional capture suite passed and produced 26 real renders from the actual local sample account. Mobile build validation is tracked by the new CI run.

1.1.2 final build validation: **all four jobs passed** in [run 43923593809](https://github.com/Yaz001/new-app/actions/runs/43923593809), using app source `5619c0df84281597dd9eac618f88cf97ae15d79d`: Android arm64 test APK and unsigned iOS device profile IPA (both with the local-account flag), web release, formatting/analyzer/31 Flutter tests, and 18 backend tests. A separately queued Intel fallback run was cancelled after the primary iOS build succeeded; no duplicate build is required. The source includes that fallback workflow for future runner-capacity issues.
