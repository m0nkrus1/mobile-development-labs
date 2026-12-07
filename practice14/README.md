# users_api (Users)

Practice 14 — app identity, environment config, launcher icon & splash screen, About screen, obfuscated & signed split release APKs.

## Run & Build Commands

```sh
# 1. Default (local env, real API)
flutter run

# 2. Offline / fake data
flutter run --dart-define=USE_FAKES=true

# 3. Local env file
flutter run --dart-define-from-file=env/local.json

# 4. Signed release APK with prod env
flutter build apk --release --dart-define-from-file=env/prod.json
```

## 14-Box Pre-Release Checklist

- [x] `applicationId` & `namespace` set to `kz.rauan.users` (`build.gradle.kts`)
- [x] `version` bumped to `1.0.1+2` (`pubspec.yaml`)
- [x] Upload keystore outside repo and gitignored (`.gitignore`)
- [x] `key.properties` gitignored and never in git history (`git log`)
- [x] Release signing config wired (`signingConfigs.create("release")`)
- [x] `isMinifyEnabled = true` and `isShrinkResources = true` (`build.gradle.kts`)
- [x] `INTERNET` permission declared (`AndroidManifest.xml`)
- [x] App label set to `"Users"` (`AndroidManifest.xml` & `Info.plist`)
- [x] `fromEnvironment` isolated to `lib/core/env.dart` (`grep`)
- [x] `env/local.json` and `env/prod.json` present (`env/`)
- [x] `AboutScreen` with `package_info_plus` & `showLicensePage` (`about_screen.dart`)
- [x] Developer host switch gated by `kDebugMode` (`settings_screen.dart`)
- [x] Launcher icon & Android 12 splash generated (`flutter_launcher_icons` / `flutter_native_splash`)
- [x] Split release APK built with `--obfuscate --split-debug-info` & verified (`apksigner`)

## GitHub Release

Pending push and tag creation:
`https://github.com/m0nkrus1/mobile-development-labs/releases/tag/v1.0.1+2`
