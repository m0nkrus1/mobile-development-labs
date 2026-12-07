# Practice 13 — NOTES

## Move log (one move per commit)
1. add lib/core and lib/features folders
2. move api_client to core/api
3. move api_exception to core/api
4. move secure_store to core/storage
5. move user to features/users
6. move user_repository to features/users
7. move users_cache to features/users
8. move users_model to features/users
9. move users_screen to features/users
10. move user_detail_screen to features/users
11. move auth_model and login_screen to features/auth
12. move settings_model and settings_screen to features/settings
13. move profile_screen to features/profile
14. add tool/check_layers.sh
15. delete utils.dart (contents moved to the owning feature)

## Level 2 — why the old model could not be tested
The first line I cannot write is the arrange step: the old UsersModel built its own HttpUserRepository inside its constructor, so there is no place to hand it a fake and no way to make it fail without a real network.

## Level 4 — widget vs. method
A widget class can be const (Flutter skips rebuilding it), has its own rebuild scope and its own name in DevTools, and can be pumped and tested alone.
A `_buildHeader()` method does none of that: it rebuilds with its parent and is invisible in the widget tree.

## Level 5 — the planted lat bug
Planted: swap the two commented lines in main.dart (`ApiClient(plantedLatClient(), store)`), run the app, then paste the full trace here and annotate:

```
<paste the full trace>
```

- Message: `type 'double' is not a subtype of type 'String' in type cast`
- First frame: `#0 Geo.fromJson (package:users_api/features/users/user.dart:<LL>:<CC>)`
- Path down: Geo.fromJson ← Address.fromJson ← User.fromJson ← HttpUserRepository.getAll ← UsersModel.load `<asynchronous suspension>`
- Data that went in: user id 1, field address.geo.lat, `-37.3159` sent as a number instead of the string `"-37.3159"`.
- Why #0 was the right place to throw and the wrong place to fix: the cast is exactly where the contract is checked, so the error names the field; but Geo does not know who sent the data, so the fix (map to BadResponseException, show the generic error) belongs in the repository, the layer that talks to the server.


## Level 3: Environments

- Developer switch нельзя сделать через fromEnvironment, потому что fromEnvironment — compile-time const, а switch меняет хост в runtime.
- Developer switch не должен быть в release, потому что тестер не должен менять прод-хост.


## Level 1: Identity and version

- 1.0.0+1: 1.0.0 — versionName, его видят люди в сторе. +1 — versionCode, его видит стор, обязан расти при каждой загрузке.
- При каждой загрузке меняется versionCode (+N). versionName можно оставить, если фичи не менялись.


---

# Practice 14 — NOTES

## Identity, Versioning, and Keystore
- **Version halves (`1.0.1+2`)**: `1.0.1` (`versionName`) is the human-readable string shown to users in the Play Store and About screen. `+2` (`versionCode`) is the integer read by Android / Google Play to enforce monotonic updates. `versionCode` **must** increase on every store upload; `versionName` can stay the same for internal/hotfix builds or bump for user-facing releases.
- **Keystore backup**: `/Users/rauan/upload-keystore.jks` is stored outside the repository and backed up to an encrypted external drive / password manager vault (passwords are never stored in git).
- **`apksigner` verification output** (`releases/1.0.1+2/app-arm64-v8a-release.apk`):
  ```
  Signer #1 certificate DN: CN=Rauan, OU=Mobile, O=Rauan Dev, L=Almaty, ST=Almaty, C=KZ
  Signer #1 certificate SHA-256 digest: 1fe8ea372ae2436cb9022d3e991577dd0cb7068512831ac5025971d683ec3770
  ```
- **Risk of leaked key + `applicationId`**: Anyone with both the signing key and `kz.rauan.users` can sign a modified/malicious APK that Android accepts as an official update, overwriting the app in place and gaining access to its sandboxed data/tokens.
- **What Play App Signing changes**: Google holds the actual distribution signing key in Play's infrastructure while the developer only holds an upload key. If the upload key is lost or compromised, Google Play Support can reset/rotate the upload key without breaking app updates.
- **Two commands to scrub a file from git history**:
  1. `git filter-repo --invert-paths --path android/key.properties` (modern, recommended)
  2. `git filter-branch --force --index-filter "git rm --cached --ignore-unmatch android/key.properties" --prune-empty --tag-name-filter cat -- --all` (legacy), followed by `git push --force --all`.

## APK Sizes & Obfuscation
- **Observed APK sizes**:
  - Universal release (`app-release.apk`, before split): 53.1 MB (`53,127,024` bytes)
  - Split `arm64-v8a` release (`app-arm64-v8a-release.apk`): 17.6 MB (`17,563,918` bytes)
  - Split `armeabi-v7a` release (`app-armeabi-v7a-release.apk`): 14.9 MB (`14,776,026` bytes)
  - Split `x86_64` release (`app-x86_64-release.apk`): 19.1 MB (`19,047,694` bytes)
  - Debug APKs are even larger because they bundle all ABIs, unstripped native symbols, and the Dart JIT/service-protocol runtime.
- **Crash log without symbols + `flutter symbolize`**:
  Without symbols, an obfuscated release crash looks like:
  ```
  *** *** *** *** *** *** *** *** *** *** *** *** *** *** *** ***
  pid: 12345, tid: 12367, name: 1.ui
  #00 abs 0000007a4b2c1940 virt 00000000001e3940 _kDartIsolateSnapshotInstructions+0x1e3940
  ```
  De-obfuscate using the matching ABI symbol file saved in `releases/1.0.1+2/symbols/` (gitignored):
  ```sh
  flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
  ```

## Environments & Runtime Host Switch
- `String.fromEnvironment` / `bool.fromEnvironment` are evaluated at **compile time** (`const`), so they cannot be changed at runtime by a UI switch.
- The developer host switch in `SettingsScreen` is gated by `if (kDebugMode)` (and ignored in `main.dart` when `!kDebugMode`), so Dart's tree-shaker removes it completely from release builds and end-users cannot redirect production traffic to an arbitrary host.

## Pending Device Installation & Screenshots
No physical Android device or AVD emulator was connected during this session. Run the following on a connected device to install and capture screenshots:
```sh
adb install -r releases/1.0.1+2/app-arm64-v8a-release.apk
# Navigate to Users list, then capture:
adb exec-out screencap -p > docs/list.png
# Navigate to Settings -> About, then capture:
adb exec-out screencap -p > docs/screenshot_about_release.png
# Toggle airplane mode / offline cache banner, then capture:
adb exec-out screencap -p > docs/offline.png
```
After pushing to GitHub and creating the `v1.0.1+2` release, capture the release page screenshot:
```sh
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --screenshot=docs/screenshot_release_page.png --window-size=1280,900 https://github.com/m0nkrus1/mobile-development-labs/releases/tag/v1.0.1+2
```


---

# Practice 15 — Interview Day NOTES

## GitHub Profile Checklist (Action Required by Rauan)
- [ ] **Name**: Set display name to `Rauan` (or full name) on GitHub.
- [ ] **Photo**: Upload a clear, well-lit headshot.
- [ ] **Bio**: Set one-line bio to `Flutter developer · KBTU · 2026`.
- [ ] **Pinned repositories**: Pin `mobile-development-labs` (or `practice14` if split) + one cleaned practice repo with a clear README and screenshots.
- [ ] **Contribution graph**: Check how the last 6 months look in a private/incognito window; ensure commits are linked to your GitHub email.

## 90-Second Profile Notes (Private Window)
- **My profile (`https://github.com/m0nkrus1`)**:
  - First impression in 5 seconds: `<fill after viewing in private window>`
  - Pinned repos clear? `<yes/no + what to fix>`
  - Bio & photo present? `<yes/no>`
- **Classmate's profile (`https://github.com/<classmate>`)**:
  - What stood out immediately: `<fill after peer review>`
  - One thing they did well that I should copy: `<fill>`
  - One thing that was confusing or missing: `<fill>`

## Recording Notes (Two Things to Change)
1. `<Change 1 after watching my 1-minute story recording — e.g., pacing / filler words / eye contact>`
2. `<Change 2 after watching my 1-minute story recording — e.g., name the concrete file/metric earlier>`

## Warm-Up Timings (20-Minute Drills)
- **Warm-up 1 (`warmups/warmup1_counter`)**: `<time> min — how far I got / where I stalled>`
- **Warm-up 2 (`warmups/warmup2_list`) — Attempt 1**: `<time> min`
- **Warm-up 2 (`warmups/warmup2_list`) — Attempt 2**: `<time> min` (difference: `<diff> min`)
- **Warm-up 3 (`warmups/warmup3_form`)**: `<time> min — how far I got / where I stalled>`
- **Minute-18 interviewer line**: *"With two minutes left, I have the four-state switch, repository injection, and retry wired up; the only remaining piece is adding the widget test for the error state, which I can outline or finish next."*


## Screenshots
Captured from Android emulator AVD practice14_test (API 35, arm64-v8a) on 2026-12-07. Real-phone screenshots pending if required by the course.
