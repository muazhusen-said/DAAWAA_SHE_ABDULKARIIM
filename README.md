# DAAWAA SHE ABDULKARIIM

A Flutter app for a dedicated Islamic audio library. It includes offline
playback for all 27 recordings, with play/pause, seeking, and track navigation.
The Android launcher uses Sheikh Abdulkarim's portrait in an emerald-and-gold
adaptive icon.
The Home screen uses the portrait as a full-screen background. Settings includes
language selection, app information, and an exit confirmation; developer and
other-app pages remain empty until verified details are configured.
The player also provides 15-second skips, playback speed, repeat, shuffle, and
a sleep timer. Playback can continue in the background with lock-screen and
notification controls. Sheikh Abdulkarim's portrait is used on the home screen
and as player artwork.

Audio copies are bundled as mono MP3 assets; the supplied source recordings
are not modified. Until verified recording metadata is available, the library
lists recordings in filename order without assigning religious categories.
The library search filters by the verified recording number/title only; it
does not guess lesson topics.
Favorites, listening history, and playback positions are stored locally on
the device. Clearing history pauses playback and removes saved positions.
The interface supports English (the initial language), Afaan Oromoo, and
Amharic. Select a language in Settings; the selection is saved on the device.
Localization applies to the interface only; recordings and their metadata are
not translated.

## Run

```sh
flutter pub get
flutter run
```

## Test

```sh
flutter test
```

## Android release

The app version is `1.0.0+1` in `pubspec.yaml` (version name `1.0.0`, version
code `1`). Increment the build number for each distributed update. The Android
application ID remains `com.example.daawaa_she_abdulkariim`.

Release builds are signed with the local upload key in
`android/app/upload-keystore.jks`; its password and alias are read from
`android/key.properties`. Both files are ignored by Git. Keep secure backups of
the keystore and its passwords outside this source backup. Do not regenerate or
replace this key for an existing installation: Android requires the same
signing key to install updates without uninstalling the app.

Build a signed APK:

```sh
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. For
Google Play distribution, an Android App Bundle can be built with:

```sh
flutter build appbundle --release
```

The bundle is written to `build/app/outputs/bundle/release/app-release.aab`.

Install the APK on a new device with:

```sh
adb install build/app/outputs/flutter-apk/app-release.apk
```

Use `adb install -r` only to update an installation signed with this same
release key. The currently installed debug build uses a different signing key;
replacing it with the release build requires uninstalling the debug app, which
deletes that installation's local favorites, history, and preferences.
