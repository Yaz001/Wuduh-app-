# Wuduh Release Checklist

## Completed in the project

- Stable Android and iOS identifier: `app.wuduh.finance`
- Version: `1.0.0+1`
- Android minification and resource shrinking configured
- Android release signing no longer falls back to a debug certificate
- Private signing files ignored by Git
- Android text-share plus optional notification-based automatic import without
  `READ_SMS`
- iOS Shortcut/deep-link alternative
- No login, network client, advertising, analytics, or cloud SDK
- Local deletion controls and in-app privacy disclosure
- Launcher icons for Android, iOS, and web
- Portrait layouts and light/dark appearance
- Store description, privacy-policy page, and SMS automation strategy
- Automated parser, state, persistence, money-formatting, and UI tests

## Publisher input still required

- Confirm legal ownership/clearance for the **Wuduh · وضوح** name.
- Confirm the final Android application ID and Apple bundle ID before the first
  store upload; identifiers cannot be reused casually after publication.
- Supply the publisher's legal name, address, support email, and website.
- Host `store/privacy-policy.html` on a public HTTPS URL.
- Review bank and merchant trademark usage with counsel or replace any cue the
  publisher is not authorized to display.
- Create and securely back up an Android upload keystore.
- Copy `android/key.properties.example` to `android/key.properties` and fill in
  the real private values.
- Configure the Apple Developer Team and production signing in Xcode.
- Create App Store Connect and Google Play Console app records.
- Confirm Google Play Data safety states that SMS permission is not requested in
  the public Android build, and disclose optional Notification Access if enabled
  in the published build.
- Add the publisher-owned iCloud Shortcut URL through
  `--dart-define=WUDUH_IOS_SHORTCUT_URL=...` before the final iOS release.
- Complete Google Play Data safety and Apple App Privacy questionnaires using
  the privacy policy as the source of truth.
- Capture final phone screenshots and optional preview video on release builds.
- Test real anonymized SMS samples from each supported bank; wording changes are
  controlled by banks and cannot be guaranteed from synthetic samples alone.
- Run closed/internal store testing before production rollout.

## Release commands

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release
flutter build ipa --release
```

The Android release command intentionally fails until a private signing
configuration exists. The iOS release command requires macOS, Xcode, an Apple
Developer membership, and the publisher's signing team.
