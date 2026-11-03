# iOS artifact status and build paths

No iPhone is paired, connected or installed to by this project. Distribution is by downloadable build files only.

## xtool

The requested tool is https://github.com/xtool-org/xtool. Its documented app-build input is a SwiftPM project. Rawq is a Flutter project with `ios/Runner.xcodeproj`; xtool is not a drop-in `flutter build ipa` replacement. The project's Flutter discussion is https://github.com/xtool-org/xtool/discussions/307. Its signing/installation utilities do not themselves compile Flutter's Dart AOT and native plugin build.

## xcross

The related https://github.com/arxdeus/xcross explicitly targets Flutter iOS on Linux/Windows. Requirements inspected on 2026-11-03 include Swift 6.4+, LLVM/ld64.lld, and an Apple SDK extracted from `Xcode.xip`. See https://xcross.sh/docs/requirements/ and https://xcross.sh/docs/quick-start/ . Those Apple SDK and signing inputs are not configured in this workspace. No claim is made that merely generating this note produces an IPA, or that xcross was installed or validated with Rawq's plugins.

## Reproducible macOS artifact route

`.github/workflows/mobile-builds.yml` contains a manually triggered macOS job. It resolves this Flutter project's native dependencies, compiles an iPhoneOS release application without code signing, then packages `Runner.app` under `Payload/` into `rawq-unsigned.ipa`. It does not install on a phone. The workflow must be placed in a GitHub repository and actually run; it has not been run from this workspace.

To create the same unsigned artifact locally on a Mac:

```sh
cd mobile
flutter pub get
flutter build ios --release --no-codesign --dart-define=API_BASE_URL=https://YOUR-API-HOST/v1
mkdir -p build/ios/package/Payload
cp -R build/ios/iphoneos/Runner.app build/ios/package/Payload/
cd build/ios/package
zip -qry ../rawq-unsigned.ipa Payload
```

An unsigned IPA is a compiled distribution artifact, not an installable release. A signed device/App Store build still requires the appropriate Apple signing certificate, provisioning profile and matching bundle identifier. Use Xcode automatic signing or your own signing CI; do not commit private keys or signing passwords.
