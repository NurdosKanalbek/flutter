# Practice 13 — Where Things Go

This Flutter app keeps the Practice 11–12 behavior while enforcing feature-first structure, dependency inversion, offline unit tests, small widgets, and explicit error mapping.

## Structure

```text
lib/
  main.dart                       composition root
  core/
    api/                           HTTP client and domain exceptions
    storage/                       secure token storage
  features/
    auth/
    profile/
    settings/
    users/
      widgets/                     extracted const UI leaves
test/
  fakes/
  features/users/                  mirrors the production feature
tool/check_layers.sh               architectural import checks
```

`UserRepository` is an `abstract interface class`. `HttpUserRepository` is selected only in `main.dart`; `FakeUserRepository` supplies deterministic in-memory data for tests and demo mode. Tests use `MockClient`, so they do not touch Wi-Fi, disk, or the clock.

## Run

```sh
flutter pub get
flutter run
flutter test
flutter analyze
sh tool/check_layers.sh
```

## Quality checklist

```text
$ flutter analyze
Analyzing Practice 13...
No issues found!

$ dart format .
Formatted 32 files (0 changed).

$ flutter test
00:04 +10: All tests passed!

$ sh tool/check_layers.sh
(no output; exit code 0)
```
