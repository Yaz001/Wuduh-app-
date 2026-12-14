# Rawq 1.1.2 · offline JSON sample account

Mobile builds compiled from app source `5619c0df84281597dd9eac618f88cf97ae15d79d`, version **1.1.2+6**, with `RAWQ_LOCAL_TEST_ACCOUNT=true`.

Sign in to GitHub with access to this private repository before downloading. Extract the downloaded ZIP to obtain the APK or IPA.

- [Android arm64 APK (ZIP)](https://github.com/Yaz001/new-app/actions/runs/43923593809/artifacts/14257075253)
- [Unsigned iPhone IPA (ZIP)](https://github.com/Yaz001/new-app/actions/runs/43923593809/artifacts/14256820079)
- [Full Flutter and backend source](../../downloads/Rawq-Source-1.1.2.zip)
- [Actual sample-account screenshots](local-sample-gallery.md)
- [Successful build and verification run](https://github.com/Yaz001/new-app/actions/runs/43923593809)

## Sign in without a backend

Username: `Yazan1`

Password: supplied locally through `RAWQ_LOCAL_TEST_PASSWORD`.

These builds include fictional local JSON records: two properties, six bookings (including maintenance and cancelled records), five expenses, one seasonal rate and three notifications. Local edits persist on the device. No server, USB reverse or API URL setup is needed for this account. Normal builds default to real server authentication; the test account does not grant real backend access. See [account behavior](local-test-account.md).

## Installation limits

The IPA needs Apple signing, for example with Sideloadly. No Apple credentials are embedded. Android uses a fresh CI development key, so compatibility as an update over a previously installed APK is not established. Preserve existing app data; do not uninstall a data-containing app simply to bypass a signature mismatch.

CI artifact links expire November 30, 2026. These are review builds, not a production deployment. No device was installed or modified.


Local sample builds require both `--dart-define=RAWQ_LOCAL_TEST_ACCOUNT=true`
and `--dart-define=RAWQ_LOCAL_TEST_PASSWORD=YOUR_THROWAWAY_VALUE`. A missing
value rejects local sample login without making an HTTP request. Use a fictional
throwaway value, never a real password: build-time values are embedded in the app.
Unit/widget tests inject their own fictional fixture and need no private credential.
