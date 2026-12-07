# Users (`users_api`)

A multi-screen Flutter client for a REST API with `Provider` state management, offline JSON cache, secure token storage, environment configs, and a signed, obfuscated release APK.

## Screenshots

| Users list | Offline cache banner |
| --- | --- |
| ![Users list](docs/list.png) | ![Offline mode](docs/offline.png) |

> **Note:** Screenshots are pending capture on a physical Android device or emulator (none connected during build). Capture them with:
> ```sh
> adb install -r releases/1.0.1+2/app-arm64-v8a-release.apk
> adb exec-out screencap -p > docs/list.png
> # Enable airplane mode to trigger offline cache banner, then:
> adb exec-out screencap -p > docs/offline.png
> ```

## Run it

```sh
flutter pub get

# Offline / fake repository (no network needed)
flutter run --dart-define=USE_FAKES=true

# Real API with local env
flutter run --dart-define-from-file=env/local.json

# Signed, obfuscated split release APKs with prod env
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

**Release APK:** [`releases/1.0.1+2/app-arm64-v8a-release.apk`](releases/1.0.1+2/app-arm64-v8a-release.apk) · GitHub Release (pending push): `https://github.com/m0nkrus1/mobile-development-labs/releases/tag/v1.0.1+2`

## Architecture (five lines)

1. `lib/main.dart` wires dependencies at startup (`Env`, `SharedPreferencesAsync`, `FlutterSecureStore`, `ApiClient`, `FileUsersCache`, and `HttpUserRepository` or `FakeUserRepository`) into a root `MultiProvider`.
2. `lib/core/` holds cross-feature infrastructure: compile-time `Env` (`lib/core/env.dart`), `ApiClient` + typed `ApiException` hierarchy (`lib/core/api/`), and `SecureStore` / `FlutterSecureStore` (`lib/core/storage/`).
3. `lib/features/users/` implements the `UserRepository` interface (`HttpUserRepository` with `FileUsersCache` fallback on `NoConnectionException`), `UsersModel` (`ChangeNotifier`), and `UsersScreen` + extracted widgets.
4. `lib/features/auth/`, `profile/`, and `settings/` encapsulate login (`AuthModel` + `LoginScreen`), avatar picking (`ProfileScreen`), theme/city/dev-host preferences (`SettingsModel` + `SettingsScreen`), and `AboutScreen`.
5. `test/` verifies JSON parsing, repository error/cache behavior, `UsersModel` state transitions, and `UsersScreen` offline retry UI using fakes (`15` tests passing via `flutter test`).

## Tests

```sh
flutter test   # 15 tests passing
flutter analyze # 0 issues
```

## Team

| Role | Name |
| --- | --- |
| Owner | Rauan |
| Reviewer | *TBD (classmate)* |
