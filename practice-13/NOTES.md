# Practice 11 — Notes

## Level 1: Postman

GET /users → 200, Content-Type: application/json; charset=utf-8, body is a JSON array of 10 users.
GET /users/1 → 200, a single object.
GET /users?id=3 → 200, an array with one user (not an object).
GET /users/999 → 404, body `{}`.
POST /users (JSON body, Content-Type: application/json) → 201, the server echoes the sent fields and adds `"id": 11`; nothing is persisted.

### User

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| id | number (int) | int | no |
| name | string | String | no |
| username | string | String | no |
| email | string | String | no |
| address | object | Address | no |
| phone | string | String | no |
| website | string | String? | treated as optional |
| company | object | ({String name, String catchPhrase}) | no |

### address

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| street | string | String | no |
| suite | string | String | no |
| city | string | String | no |
| zipcode | string | String | no |
| geo | object | Geo | no |

### address.geo

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| lat | string ("-37.3159") | double (double.parse) | no |
| lng | string ("81.1496") | double (double.parse) | no |

### company

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| name | string | String | no |
| catchPhrase | string | String | no |
| bs | string | not modelled | — |

Nested objects: address, company. Nested twice: address.geo.

## Level 5: timings

- Airplane mode → Offline view after: ___ s
- Wi-Fi without internet → Offline view after: ___ s (expected ≈ 10 s)

## Practice 13

### Level 2: why the old model could not be tested

With the old UsersModel that built its own repository inside the constructor, the first line I cannot write is the arrange step: there is no way to hand the model a repository that fails, short of switching the real network off.

### Level 4: widget vs method

A widget class can be const, has its own rebuild scope, shows up by name in DevTools and can be pumped in a test on its own.
A _buildHeader() method rebuilds with its parent, cannot be const and is invisible to the inspector and to tests.

### Level 5: the planted lat bug

Plant: in the pasted JSON of one user change "lat": "-37.3159" to "lat": -37.3159 and run the app against it.

Trace (reproduced with `"lat": -37.3159` on user `id: 1`):

```
type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api/features/users/user.dart:7:35)
#1      new Address.fromJson (package:users_api/features/users/user.dart:34:14)
#2      new User.fromJson (package:users_api/features/users/user.dart:73:24)
#3      HttpUserRepository.getAll.<anonymous closure> (package:users_api/features/users/user_repository.dart:25:34)
...
<asynchronous suspension>
#N      UsersModel.load (package:users_api/features/users/users_model.dart:40:22)
<asynchronous suspension>
```

Message: `TypeError` — the cast on `lat` found a `double` (`-37.3159`) where the contract promised a `String`.
First frame: `#0 new Geo.fromJson` at `user.dart:7:35`, the cast `json['lat'] as String`.
Path: `Geo.fromJson` → `Address.fromJson` (`user.dart:34:14`) → `User.fromJson` (`user.dart:73:24`) → `HttpUserRepository.getAll` → `<asynchronous suspension>` → `UsersModel.load` (`users_model.dart:40:22`).
Data: field `address.geo.lat`, user `id: 1`.

`#0` (`Geo.fromJson`) is the right place to throw because the cast `as String` enforces the data contract and immediately pinpoints the offending field; it is the wrong place to silently coerce or swallow the error because the server broke the contract, not the model. The repository (`HttpUserRepository._parse`) is where `TypeError` / `FormatException` should be caught and mapped to `BadResponseException` (e.g. `BadResponseException('users: lat is not a String')` / `BadResponseException('$what: $e')`) so `UsersModel.load` catches `ApiException` and the UI shows the generic error view instead of crashing.
