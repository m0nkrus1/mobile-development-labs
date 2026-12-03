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
