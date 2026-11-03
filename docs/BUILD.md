# Mobile artifacts

The downloadable Android test build targets ARM64 Android devices, Android 7.0 / API 24 or later. It is debug-signed and includes an API connection setting. It is not a Google Play release or an emulator x86 build.

Run the backend first. On the login screen choose `إعداد اتصال التجربة` and enter the reachable API URL ending in `/v1`. An emulator can use `http://10.0.2.2:8080/v1`; a physical phone needs a reachable server/LAN address.

No IPA is supplied by this workspace. The macOS workflow can produce a real compiled unsigned IPA once run. Signing/provisioning is needed for a normally installable iOS artifact. No device installation is part of the workflow.
