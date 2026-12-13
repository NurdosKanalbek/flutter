# Practice 14 — Ship It

Nurdos Kanalbek · Thursday 16:00–17:00

## Identity and version

The 1.0.1 part is the human-facing semantic version: major, minor and patch. The +2 part becomes Android versionCode/buildNumber and must increase on every store upload. Gradle reads both values from pubspec through flutter.versionName and flutter.versionCode.

Application ID and namespace are kz.nurdoskanalbek.users. The display name is Users.

## Signing

The upload key is outside the repository at C:\Users\kanal\upload-keystore.jks; alias upload, owner CN=Nurdos Kanalbek, OU=Mobile Development, O=KBTU. android/key.properties, *.jks and *.keystore are ignored before the project is committed. The password is stored separately and must never be committed; the remaining manual responsibility is to copy the key and password to an encrypted external backup before any store upload.

If the key and applicationId leaked, another person could sign an update outside Play or impersonate the package on an uncontrolled channel. Play App Signing protects the distribution signing key and lets Google distribute signed APKs, while the developer keeps an upload key. If a secret were committed, remove it from the current tree, rotate it, then use git filter-repo --path <file> --invert-paths and force-push the rewritten branches/tags; deleting a normal commit is insufficient.

## Environments

Only lib/core/env.dart calls fromEnvironment. Compile-time values cannot be changed by a runtime settings switch because the compiler bakes them into the application. The developer host override is a separate shared-preferences value, exists only under kDebugMode, recreates the repository, and cannot appear in release.

USE_FAKES=true selects a deterministic FakeUserRepository and makes the full users flow work offline. env/local.json and env/prod.json contain non-secret build configuration.

## Icon and splash

The launcher/splash source assets/app_icon.png was generated for this project with the built-in image generator: two geometric user silhouettes, deep blue on warm off-white, no text or watermark. flutter_launcher_icons generates adaptive Android and opaque iOS assets. flutter_native_splash generates the Android 12 and legacy splash.

## Release and symbols

The release command uses split-per-abi, obfuscation and per-version split debug info. Symbols must stay with the exact APK; without them a crash contains obfuscated names. Restore a readable trace with:

    flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols

The arm64 APK must be verified with Android SDK `apksigner` after the final release build. The expected signer is `CN=Nurdos Kanalbek, OU=Mobile Development, O=KBTU`; record the generated certificate fingerprint and APK checksum after building instead of reusing another developer's values.

The upload key must be backed up outside this laptop before a real store upload. A real-phone mobile-data check also requires connecting the phone; emulator verification is recorded separately and is not described as a physical-device test.
