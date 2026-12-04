# FEEDBACKLY Development & Configuration Guide

## Prerequisites

- Flutter SDK `3.47+` (Dart `3.13+`)
- Android Studio / Android SDK (API 23+ `minSdk`)
- Xcode 16+ & CocoaPods (for iOS builds)

## Initial Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

## Firebase & Google Sign-In Configuration

FEEDBACKLY does not commit private Firebase credentials. Follow these steps before running against a live Firebase project:

### Android Setup

1. Generate your SHA-1 and SHA-256 signing fingerprints:
   ```bash
   cd android && ./gradlew signingReport
   ```
2. Add both SHA-1 and SHA-256 fingerprints to your Android app (`com.feedbackly.feedbackly`) in Firebase Console.
3. Download `google-services.json` into `android/app/google-services.json`.
4. Add the Google Services Gradle plugin:
   - In `android/settings.gradle.kts`, add `id("com.google.gms.google-services") version "4.4.4" apply false` inside `plugins { ... }`.
   - In `android/app/build.gradle.kts`, add `id("com.google.gms.google-services")` inside `plugins { ... }`.

### iOS Setup

1. Download `GoogleService-Info.plist` from Firebase Console and place it in `ios/Runner/GoogleService-Info.plist` via Xcode (`Runner` target).
2. Open `ios/Runner/Info.plist` and add the `CFBundleURLTypes` entry using the `REVERSED_CLIENT_ID` value from `GoogleService-Info.plist`:
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleTypeRole</key>
       <string>Editor</string>
       <key>CFBundleURLSchemes</key>
       <array>
         <string>com.googleusercontent.apps.YOUR_REVERSED_CLIENT_ID</string>
       </array>
     </dict>
   </array>
   ```
3. Run `cd ios && pod install`.

## Platform Permissions Included

- **Android (`AndroidManifest.xml` & `MainActivity.kt`)**:
  - `MainActivity` extends `FlutterFragmentActivity` (required by `local_auth`).
  - Permissions declared: `INTERNET`, `USE_BIOMETRIC`, `CAMERA`, `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_EXTERNAL_STORAGE` (maxSdk 32), `WRITE_EXTERNAL_STORAGE` (maxSdk 29).
- **iOS (`Info.plist`)**:
  - `NSFaceIDUsageDescription`, `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSMicrophoneUsageDescription`.
  - `UIFileSharingEnabled` (`true`) & `LSSupportsOpeningDocumentsInPlace` (`true`) so exported CSVs appear in the iOS Files app.

## Regenerating Drift Database Code

Whenever tables or DAOs under `lib/database/` change, run:

```bash
dart run build_runner build --delete-conflicting-outputs
```
