# Practice 13 Notes — Where Things Go

## Dependency direction

Screens watch models, models use the `UserRepository` interface, and only the HTTP repository plus `ApiClient` touch the network. `main.dart` is the composition root that chooses `HttpUserRepository`; switching the commented line to `FakeUserRepository` gives an instant offline demo.

Against the old model that constructed its own repository, the first line I could not write was the arrange step: I could not give the model a repository that deliberately throws `NoConnectionException`.

## Extracted widgets

A widget can be `const`, own a rebuild scope, appear by name in DevTools, and be pumped independently in a widget test. A `_buildHeader()` method has none of those identities and always rebuilds with its parent.

The users screen now delegates to `UsersHeader`, `UsersFilterRow`, `UsersEmptyState`, `UsersErrorView`, `OfflineBanner`, and `UserTile`; the screen's `build()` remains under 60 lines.

## Planted latitude failure

Input: user 1, `address.geo.lat`. The API contract says it is a JSON string, but the planted response supplied the number `-37.3159`.

```text
Unhandled exception:
type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api/features/users/user.dart:9:37)
#1      BrokenUserRepository.getAll (test/trace_temp_test.dart:10:9)
<asynchronous suspension>
#2      UsersModel.load (package:users_api/features/users/users_model.dart:22:22)
<asynchronous suspension>
#3      main.<anonymous closure> (test/trace_temp_test.dart:23:5)
```

- **Message:** `type 'double' is not a subtype of type 'String' in type cast`.
- **First project frame:** `Geo.fromJson`, line 9, column 37 — the cast `json['lat'] as String` states the wire contract.
- **Path:** malformed `address.geo.lat` entered through the repository, crossed an asynchronous suspension, and reached `UsersModel.load`.

Frame `#0` was the right place to throw because it is where the invalid type becomes knowable, but the wrong place to fix because a model parser must not invent a value for a broken server contract. `HttpUserRepository` now catches that boundary condition and maps it to `BadResponseException('users: lat is not a String')`; the UI shows a generic response error instead of crashing.

The bug remains reproducible in `user_test.dart` as a direct `TypeError`, while `user_repository_test.dart` proves the public repository behavior is the mapped domain exception.

## Deliberate breaks observed

- Removing the `ApiException` assignment in `UsersModel.load` makes `NoConnection is stored as the model error` fail with the expected exception versus `null`.
- Renaming `Retry` makes the widget test report zero matching text widgets.
- Importing `package:http` in `users_screen.dart` makes `tool/check_layers.sh` print that file even though the compiler accepts it.

