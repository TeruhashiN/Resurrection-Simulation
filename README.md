# Resurrection Simulation : Another Life (Flutter — iOS & Android)

A cross-platform Flutter mobile application targeting **iOS** and **Android**, starting with an atmospheric **Start Menu** featuring:

- **Title:** Resurrection Simulation : Another Life
- **Start:** Enters the Another Life simulation screen
- **Settings:** Opens adaptive iOS/Android settings (Sound Effects, Ambience Volume, Haptic Feedback, Ambient Particles)
- **Exit:** Opens a platform-aware confirmation dialog (calls `SystemNavigator.pop()` on Android and follows Apple HIG guidance on iOS)

## Running on iOS & Android

If you haven't generated the native `android/` and `ios/` runner folders yet (requires the [Flutter SDK](https://docs.flutter.dev/get-started/install)):

```bash
flutter create . --platforms=android,ios --project-name resurrection_simulation
flutter pub get
flutter run
```

> `flutter create .` generates the native Android and iOS project files without overwriting `lib/`, `test/`, or `pubspec.yaml`.

To run widget tests:

```bash
flutter test
```
