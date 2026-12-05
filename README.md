# Phone Monitor

A Flutter application for viewing device, CPU, display, sensor and installed
application information.

## Development

Use Flutter 3.44 or later and Dart 3.12 or later. Install the Android SDK and
run:

```shell
flutter pub get
flutter test
flutter analyze --no-fatal-infos
flutter build apk --debug
```

The Android implementation supplies CPU and sensor information through native
code. The local `packages/cpu_reader` dependency is an MIT-licensed compatibility
fork of `cpu_reader`; its license is included in that directory.

## Platform limitations

- Installed app visibility is restricted by Android 11 and later; the app does
  not request `QUERY_ALL_PACKAGES`. The `device_apps` dependency is discontinued.
- Some device metrics depend on device and OS support and may be unavailable.
- Older Android plugins still apply the Kotlin Gradle Plugin and require the
  compatibility configuration in `android/build.gradle`. Flutter warns that
  these plugins will need updating for future versions.
- An Android build can be checked on Windows, but device behavior and iOS builds
  require testing on the respective platforms.
