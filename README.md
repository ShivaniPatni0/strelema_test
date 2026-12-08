# Constituency Dashboard & Offline Field Sync App

Flutter app for the Strelema Stage 2 assessment.

## Features
1. **Dashboard** - switch between 7 clients; profile, KPI cards, sentiment bar, filterable ward list (mock JSON).
2. **Grievance Form** - validated form, photo picker, saved instantly to **Hive** (works offline, UUID per entry).
3. **Sync Queue** - Pending/Synced badges, connectivity detection, "Sync Now / Retry" using **Dio**.

## Tech
- State management: **flutter_bloc** (BLoC with events and states for dashboard, form and sync)
- Local DB: **Hive**  |  Network: **Dio**  |  Connectivity: **connectivity_plus**
- Structure: `data/` (models, repositories, services) -> `logic/` (cubits/blocs) -> `presentation/` (screens, widgets)

## Setup
```bash
flutter create . --platforms=android,ios --project-name field_dashboard
# if flutter create generated test/widget_test.dart, delete it
flutter pub get
```
Add to `android/app/src/main/AndroidManifest.xml` (above `<application>`):
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```
For iOS add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` to `ios/Runner/Info.plist`.

```bash
flutter run
flutter test
flutter build apk --debug      # APK: build/app/outputs/flutter-apk/app-debug.apk
```

## How sync works
- Data is saved to Hive first, so nothing is lost offline.
- "Sync Now" sends only items with `synced == false` to a mock API (`jsonplaceholder.typicode.com/posts`).
- An item is marked **Synced** only after the server responds successfully; failed items stay Pending and can be retried.
- Duplicate prevention: sync is ignored while already running, synced items are never re-sent, and the entry's UUID is sent as an `Idempotency-Key` header.

## Tests
- `test/validators_test.dart` - name/mobile validation
- `test/dashboard_bloc_test.dart` - client switching and ward filter logic
