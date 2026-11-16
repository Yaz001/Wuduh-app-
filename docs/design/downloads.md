# Rawq 1.1.1 review builds

Built from source commit `3cd6b13c8d5729bf4ce480b6e31717497ead678b`, version **1.1.1+5**. This build fixes missing Arabic/Latin glyphs and uses the original Omani rial symbol artwork throughout displayed money and form indicators.

Sign in to GitHub with access to this private repository before opening the links.

- [Android arm64 test APK (ZIP)](https://github.com/Yaz001/new-app/actions/runs/43919779610/artifacts/14252309401)
- [Unsigned iPhone IPA (ZIP)](https://github.com/Yaz001/new-app/actions/runs/43919779610/artifacts/14252063763)
- [Full Flutter and backend source](../../downloads/Rawq-Source-1.1.1.zip)
- [Backend with the requested real test account](../../downloads/Rawq-Backend-1.1.0-Test-Account.zip) — backend account setup is unchanged by the UI follow-up.
- [Updated rendered screen gallery](preview-gallery.md)
- [Build run](https://github.com/Yaz001/new-app/actions/runs/43919779610)

CI artifacts expire November 30, 2026. Extract the downloaded ZIP to obtain the APK or IPA. These are review builds; no production deployment was performed.

The Android APK uses a new CI development key. The old installed application's original keystore is unavailable; this APK is not established to support an in-place upgrade. Preserve existing data and obtain that keystore before distributing an update under the old signature. Do not uninstall a data-containing application simply to bypass a mismatch.

The IPA is unsigned; sign it with your Apple account using Sideloadly before installing. No Apple credentials are embedded in these files.

The backend ZIP includes only the requested real user `Yazan1`, with the supplied password stored as a salted hash, and no business records. Extract into a new directory and run `npm start` using Node 24. Do not overwrite an existing database. For an existing backend, use the explicit setup script documented in [README](README.md). The mobile app requires that backend to be running and reachable at its configured API URL. No online backend was deployed.
