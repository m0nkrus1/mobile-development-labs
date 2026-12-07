# Interview Prep — Junior Flutter (`users_api`)

## 20 Junior Questions (3 Sentences Each)

### 1. StatelessWidget vs StatefulWidget
A `StatelessWidget` is an immutable widget whose UI depends only on its constructor arguments and inherited context, whereas a `StatefulWidget` owns a mutable `State` object that persists across rebuilds. In this repo, `UsersScreen` in `lib/features/users/users_screen.dart` is stateless because it reads `UsersModel` from `Provider`, while `LoginScreen` in `lib/features/auth/login_screen.dart` is stateful because it owns `TextEditingController`s and a local `_busy` flag. Separating ephemeral UI state into `State` and shared app state into `ChangeNotifier` keeps widget trees predictable and easy to test.

### 2. `setState`
`setState` notifies the Flutter framework that a `State` object's internal fields changed, scheduling a `build` pass on the next frame. In `lib/features/auth/login_screen.dart`, `_submit` wraps `_busy = true` and `_busy = false` in `setState` to disable the button and show a `CircularProgressIndicator` during login. Calling `setState` only updates that `State` subtree rather than the whole app, and mutating fields outside `setState` leaves the screen stale until another rebuild happens.

### 3. `BuildContext`
`BuildContext` is a handle to a widget's location in the element tree, used to look up inherited data like themes, navigators, and providers above it. In `lib/features/users/users_screen.dart`, `build` passes `context` to `context.watch<UsersModel>()` and `Navigator.of(context).push(...)` to resolve ancestors. A `BuildContext` is only valid while its element is mounted, which is why reading ancestors before an `await` or checking `mounted` afterward prevents stale-context crashes.

### 4. Keys (`ValueKey`, `GlobalKey`)
Keys give Flutter's reconciliation algorithm an explicit identity for elements so it preserves or resets `State` when widgets move, reorder, or change parameters. In `lib/features/settings/settings_screen.dart`, `DropdownButtonFormField` uses `key: ValueKey(current)` so the dropdown resets cleanly when the selected city changes, while `lib/features/auth/login_screen.dart` uses `GlobalKey<FormState>` to call `_form.currentState?.validate()`. Without a `ValueKey`, Flutter matches elements by runtime type and position, which can keep outdated internal form state.

### 5. `Provider`: `watch` vs `read` vs `select`
`context.watch<T>()` subscribes the widget to every `notifyListeners()` call, `context.select<T, R>()` rebuilds only when the projected value changes, and `context.read<T>()` fetches the instance once without subscribing. In `lib/app.dart`, `App.build` uses `context.watch<SettingsModel>()` for theme changes and `context.select<AuthModel, bool>((a) => a.signedIn)` for auth state, whereas `LoginScreen._submit` in `lib/features/auth/login_screen.dart` uses `context.read<AuthModel>()` inside a callback. Using `watch` inside an event handler throws a Provider assertion error because callbacks execute outside `build`.

### 6. `FutureBuilder` vs `StreamBuilder`
`FutureBuilder` renders UI from a single asynchronous result that completes once, while `StreamBuilder` subscribes to a `Stream` and rebuilds on each emitted event over time. In `lib/features/settings/about_screen.dart`, `AboutScreen` uses `FutureBuilder<PackageInfo>` to display `PackageInfo.fromPlatform()`, and this repo does not use `StreamBuilder` anywhere because all data fetches are one-shot futures. When using `FutureBuilder`, the `Future` should be cached or stable so parent rebuilds do not accidentally re-trigger the async call.

### 7. `async` / `await`
`async` marks a function as returning a `Future`, and `await` suspends that function's execution until the awaited `Future` completes while letting the UI event loop keep rendering frames. In `lib/features/users/users_model.dart`, `UsersModel.load()` is `async` and awaits `_repo.getAll()` so the spinner animates smoothly instead of freezing the main isolate. Any exception thrown by the awaited `Future` resumes at the `await` point and can be caught with a normal `try`/`catch` block.

### 8. `try` / `catch` and `ApiException`
`try`/`catch` intercepts runtime exceptions so a layer can either recover or translate low-level failures into domain errors. In `lib/core/api/api_client.dart`, `_send` catches `SocketException`, `TimeoutException`, and `http.ClientException` and maps them to `NoConnectionException`, a subtype of the sealed `ApiException` class in `lib/core/api/api_exception.dart`. Because `UsersModel.load` in `lib/features/users/users_model.dart` catches `ApiException` specifically, unexpected programming bugs still surface instead of being silently swallowed.

### 9. JSON `int` vs `double` (and type casts)
Dart's `jsonDecode` returns JSON numbers as `int` or `double` and JSON strings as `String`, and strict `as` casts fail immediately with a `TypeError` if the backend violates the schema. In `lib/features/users/user.dart`, `Geo.fromJson` parses `j['lat'] as String` with `double.parse`, and `HttpUserRepository._parse` in `lib/features/users/user_repository.dart` catches `TypeError` to throw `BadResponseException`. Catching `TypeError` in the repository rather than inside `Geo.fromJson` keeps the model strict while giving the UI a clean error message.

### 10. `ListView.builder` vs `Column`
`Column` lays out all of its children eagerly at once and does not scroll, whereas `ListView.builder` lazily builds and recycles only the items currently visible in the viewport. In `lib/features/users/widgets/users_body.dart`, `UsersBody` renders the filtered list with `ListView.builder` inside an `Expanded` widget inside `UsersScreen`'s `Column` in `lib/features/users/users_screen.dart`. Using `Column` for an unbounded API list would risk both layout overflow and wasted memory on off-screen rows.

### 11. `dispose`
`dispose` is the `State` lifecycle hook called permanently when a stateful widget is removed from the tree, used to release controllers, streams, and listeners. In `lib/features/auth/login_screen.dart`, `_LoginScreenState.dispose()` disposes `_email` and `_password` `TextEditingController`s before calling `super.dispose()`. Forgetting to dispose controllers leaks native/platform text-input listeners and memory across screen navigations.

### 12. `mounted`
`mounted` is a boolean on `State` (and `BuildContext`) that becomes `false` once the widget is permanently unmounted from the tree. In `lib/features/profile/profile_screen.dart`, `_take` and `_pick` check `if (!mounted) return;` after awaiting `Permission.camera.request()` or `ImagePicker.pickImage()` before touching `context` or showing a `SnackBar`. Skipping that check after an async gap causes a framework exception if the user navigated back before the future completed.

### 13. `const` constructors
A `const` constructor creates a canonical compile-time constant widget instance whose identity never changes between rebuilds. In `lib/features/users/users_screen.dart` and `lib/features/users/widgets/users_empty_view.dart`, `const` widgets like `const UsersEmptyView()` and `const Icon(Icons.settings)` let Flutter short-circuit element updates when parent state changes. Marking leaf widgets and their constructors `const` also documents that the widget holds no mutable state.

### 14. Hot reload vs hot restart
Hot reload injects updated Dart source code into the running Dart VM while preserving the current `State` and provider values in memory, whereas hot restart resets the VM and runs `main()` from scratch. Changing a widget's `build` method in `lib/features/users/users_screen.dart` applies instantly with hot reload, while changing `Env` `--dart-define` values in `lib/core/env.dart` or `main()` initialization in `lib/main.dart` requires a hot restart or full rebuild. Knowing which changes preserve state saves debugging time when testing login or theme flows.

### 15. `pubspec.yaml` vs `pubspec.lock`
`pubspec.yaml` declares the package metadata, asset paths, and allowed dependency version ranges, while `pubspec.lock` records the exact resolved versions for every direct and transitive package. In `practice14/pubspec.yaml`, dependencies like `provider: ^6.1.5+1` and `package_info_plus: ^10.2.2` use caret constraints, and `pubspec.lock` pins the exact versions installed by `flutter pub get`. Committing `pubspec.yaml` (and `pubspec.lock` for app repos) ensures every developer and CI run builds against identical package code.

### 16. `git branch` / `git merge`
`git branch` creates an isolated pointer to a commit so features or fixes can be developed without destabilizing `main`, and `git merge` integrates those commits back into a target branch. In this repository's history (`git log`), Practice 12 and Practice 13 changes were developed and merged onto `main` as discrete commits. Keeping branches small and focused makes code review and `git revert` straightforward if a regression is discovered later.

### 17. REST verbs (`GET`, `POST`, `PUT`/`PATCH`, `DELETE`)
REST verbs express the intent of an HTTP request: `GET` reads a resource safely, `POST` creates a new resource, `PUT`/`PATCH` replaces or partially updates one, and `DELETE` removes it. In `lib/core/api/api_client.dart`, `ApiClient` implements `getJson` (`GET`) and `postJson` (`POST`), which `HttpUserRepository` in `lib/features/users/user_repository.dart` uses for `/users` and creating drafts; `PUT`, `PATCH`, and `DELETE` are not implemented in this repo. Mapping each verb to idempotency rules prevents duplicate mutations on network retries.

### 18. HTTP status codes (`2xx`, `401`, `404`, `5xx`)
HTTP status codes tell the client whether a request succeeded (`2xx`), failed authentication (`401`), hit a missing resource (`404`), or encountered a server failure (`5xx`). In `lib/core/api/api_client.dart`, `_check` returns on `200–299` and maps `401` to `UnauthorizedException`, `404` to `NotFoundException`, and `>= 500` to `ServerException(status)`. Translating raw integers into sealed exception classes keeps UI widgets decoupled from HTTP transport details.

### 19. `shared_preferences` vs `flutter_secure_storage`
`shared_preferences` stores unencrypted key-value pairs in plain XML/plist files for non-sensitive preferences, whereas `flutter_secure_storage` encrypts values using Android Keystore and iOS Keychain. In `lib/main.dart`, `SettingsModel` (`lib/features/settings/settings_model.dart`) uses `SharedPreferencesAsync` for `darkMode` and `cityFilter`, while `AuthModel` (`lib/features/auth/auth_model.dart`) stores the auth token via `FlutterSecureStore` (`lib/core/storage/flutter_secure_store.dart`). Never putting tokens or passwords in `shared_preferences` protects credentials on rooted devices or backups.

### 20. Release signing
Release signing proves an APK's author identity using a private upload keystore so Android allows in-place app updates and rejects tampered binaries. In `android/app/build.gradle.kts`, `signingConfigs.create("release")` reads `/Users/rauan/upload-keystore.jks` via gitignored `android/key.properties`, and `apksigner verify --print-certs` confirms the `CN=Rauan` SHA-256 certificate on `releases/1.0.1+2/app-arm64-v8a-release.apk`. With Google Play App Signing, Google holds the final distribution key while the developer keeps only a rotatable upload key.

---

## Three One-Minute Stories

### A bug in five beats
- **Symptom:** The users list crashed with a `TypeError: type 'double' is not a subtype of type 'String' in type cast` whenever the API returned user 1's `address.geo.lat` as `-37.3159` instead of `"-37.3159"` (reproduced via `test/fakes/planted_lat_client.dart`).
- **Wrong first guess:** My first instinct was to loosen `Geo.fromJson` in `lib/features/users/user.dart` to accept both `num` and `String` with `.toString()`.
- **What found it:** Reading the stack trace (`Geo.fromJson` ← `Address.fromJson` ← `User.fromJson` ← `HttpUserRepository.getAll` ← `UsersModel.load`) showed that `#0` was the right place to detect the contract violation, but the wrong place to hide it.
- **The fix:** I kept `Geo.fromJson` strict and wrapped the parsing call in `HttpUserRepository._parse` (`lib/features/users/user_repository.dart`) to catch `TypeError`, log the stack trace, and throw `BadResponseException`, which `UsersModel` maps to a clean error screen (`test/features/users/user_repository_test.dart`).
- **The habit:** Keep JSON models strict at the boundary and translate `TypeError` into a typed `ApiException` in the repository layer, backed by a regression test.

### A design decision
In `practice14`, I put `UserRepository` behind an `abstract interface class` in `lib/features/users/user_repository.dart` and injected it into `UsersModel(this._repo)` (`lib/features/users/users_model.dart`) from `lib/main.dart`, instead of letting `UsersModel` construct `HttpUserRepository` directly inside its constructor. The alternative—instantiating `HttpUserRepository` inside `UsersModel`—would have saved two lines of wiring in `main.dart`, but its cost was immediate: in Practice 13 (`NOTES.md`), I could not even write the arrange step of a unit test for `UsersModel` without hitting the real network. With constructor injection and `UserRepository`, `UsersModel` has zero dependency on `package:http`, `FakeUserRepository` powers both `--dart-define=USE_FAKES=true` and `test/features/users/users_model_test.dart`, and all 15 tests run deterministically offline.

### One thing I would do differently in Lab 2
If I redid Lab 2 from scratch, I would clean up two small wiring rough edges early: first, `ApiClient.live(store)` in `lib/core/api/api_client.dart` does not accept a `host` parameter, so `lib/main.dart` had to import `package:http/http.dart` directly to pass `host: host`—which causes `tool/check_layers.sh` to flag `lib/main.dart` for importing `http`. Adding `{String host = defaultHost}` to `ApiClient.live` would keep `package:http` strictly inside `core/api` and make `check_layers.sh` pass cleanly. Second, I would align the Android `MainActivity.kt` package directory with `kz.rauan.users` instead of leaving the template `com/example/users_api` folder path.
