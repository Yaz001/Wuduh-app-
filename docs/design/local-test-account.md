# Local sample account · 1.1.2

At the owner's explicit request, the downloadable 1.1.2 mobile review builds include a local sample account:

- Username: `Yazan1`
- Password: supplied locally through `RAWQ_LOCAL_TEST_PASSWORD`; there is no built-in password.
- No backend, server URL, internet connection or Apple/account network login is needed inside Rawq for this sample account.

The data is fictional. The seed lives at `mobile/assets/test-data/sample-account.json`: two properties, six bookings including cancelled/maintenance records, five expenses, a seasonal price rule and three notices. Dates are resolved relative to the first opening. Booking quotes use weekday/weekend and seasonal rates; reports use the records' integer-baisa values. Edits, added records, cancelled bookings and read notices are saved separately on the device under `rawq_test_data_v1`. Logout preserves those changes; local account deletion resets the fictional data and signs out.

Only builds explicitly using `--dart-define=RAWQ_LOCAL_TEST_ACCOUNT=true` enable the requested local username. Ordinary builds default to real HTTP authentication. The account does not authenticate to a real backend. Wrong passwords are rejected locally; normal usernames/email accounts retain HTTP behavior; a network failure never silently substitutes sample records. The local token is never sent to the real API, and sample JSON is never uploaded as production data. A local session restored in a build with this feature disabled is signed out.

The requested real account from earlier backend bundles remains separate. Download **1.1.2** to use these local sample records; 1.1.1 does not include them.

The visual design, consistent local currency typography, localization and existing navigation remain intact. Actual renders from the local sample account are in `local-sample-previews/`.

Builds:

```sh
flutter build apk --debug --target-platform android-arm64 --dart-define=RAWQ_LOCAL_TEST_ACCOUNT=true
flutter build ios --profile --no-codesign --dart-define=RAWQ_LOCAL_TEST_ACCOUNT=true
```

The IPA needs Apple signing before installation. The Android review APK uses a CI development key; compatibility with the original installed app's signing key is not established.


Local sample builds require both `--dart-define=RAWQ_LOCAL_TEST_ACCOUNT=true`
and `--dart-define=RAWQ_LOCAL_TEST_PASSWORD=YOUR_THROWAWAY_VALUE`. A missing
value rejects local sample login without making an HTTP request. Use a fictional
throwaway value, never a real password: build-time values are embedded in the app.
Unit/widget tests inject their own fictional fixture and need no private credential.
