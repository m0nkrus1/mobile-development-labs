# users_api

Practice 13: Where Things Go.

Run before every commit:

```sh
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
./tool/check_layers.sh
```

## Output

`flutter analyze`:

```
Analyzing practice-13...
No issues found! (ran in 0.9s)
```

`dart format --output=none --set-exit-if-changed .`:

```
Formatted 23 files (0 changed) in 0.01 seconds.
```

`flutter test`:

```
00:00 +13: All tests passed!
```

`./tool/check_layers.sh`:

```
(no output, exit code 0)
```
