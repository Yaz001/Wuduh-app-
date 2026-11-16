# Local sample account · 1.1.2

At the owner's explicit request, the downloadable 1.1.2 mobile review builds include a local sample account:

- Username: `Yazan1`
- Password: `Yazan1231`
- No backend, server URL, internet connection or Apple/account network login is needed inside Rawq for this sample account.

The data is fictional. The seed lives at `mobile/assets/test-data/sample-account.json`: two properties, six bookings including cancelled/maintenance records, five expenses, a seasonal price rule and three notices. Dates are resolved relative to the first opening. Booking quotes use weekday/weekend and seasonal rates; reports use the records' integer-baisa values. Edits, added records, cancelled bookings and read notices are saved separately on the device under `rawq_test_data_v1`. Logout preserves those changes; local account deletion resets the fictional data and signs out.

Only builds explicitly using `--dart-define=RAWQ_LOCAL_TEST_ACCOUNT=true` enable the requested local username. Ordinary builds default to real HTTP authentication. The account does not authenticate to a real backend. Wrong passwords are rejected locally; normal usernames/email accounts retain HTTP behavior; a network failure never silently substitutes sample records. The local token is never sent to the real API, and sample JSON is never uploaded as production data. A local session restored in a build with this feature disabled is signed out.

The requested real account from earlier backend bundles remains separate. Download **1.1.2** to use these local sample records; 1.1.1 does not include them.

The visual design, official Omani rial artwork, localization and existing navigation remain intact. Actual renders from the local sample account are in `local-sample-previews/`.

Builds:

```sh
flutter build apk --debug --target-platform android-arm64 --dart-define=RAWQ_LOCAL_TEST_ACCOUNT=true
flutter build ios --profile --no-codesign --dart-define=RAWQ_LOCAL_TEST_ACCOUNT=true
```

The IPA needs Apple signing before installation. The Android review APK uses a CI development key; compatibility with the original installed app's signing key is not established.
