# Rawq 1.1.0 review builds

Built from commit `8412cdaecd872a378c8e060c1618925622b2be78`.

Sign in to GitHub as an account with access to this private repository before opening the links.

- [Android arm64 test APK (ZIP)](https://github.com/Yaz001/new-app/actions/runs/43842341222/artifacts/14213682515)
- [Unsigned iPhone IPA (ZIP)](https://github.com/Yaz001/new-app/actions/runs/43842341222/artifacts/14212834287)
- [Backend with the requested real test account](../../downloads/Rawq-Backend-1.1.0-Test-Account.zip)
- [Full Flutter and backend source](../../downloads/Rawq-Source-1.1.0.zip)
- [Rendered screen gallery](preview-gallery.md)

CI artifacts expire November 30, 2026. Extract the downloaded ZIP to obtain the APK or IPA. These are review builds, not a production deployment.

The Android APK uses a new CI development key. The old installed application's original keystore is unavailable; this APK is not established to support an in-place upgrade. Preserve existing data and obtain that keystore before distributing an update under the old signature. Do not uninstall a data-containing application simply to bypass a mismatch.

The IPA is unsigned; sign it with your Apple account using Sideloadly before installing. No Apple credentials are embedded in these files.

The backend ZIP includes only the requested real user `Yazan1`, with the password supplied by the owner stored as a salted hash, and no business records. Extract into a new directory and run `npm start` using Node 24. Do not overwrite an existing database. For an existing backend, use the explicit setup script documented in [README](README.md). The mobile app still requires that backend to be running and reachable at its configured API URL. No online backend was deployed.
