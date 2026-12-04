# FEEDBACKLY Testing Guide

## Automated Test Coverage

The test suite covers unit, BLoC, widget, and end-to-end persistence journeys:

- **Unit Tests (`test/unit/`)**
  - `validators_test.dart`: Name, email, phone, bug title, description, file size, and UID formatting.
  - `database_and_repositories_test.dart`: Drift SQLite schema, user upsert, transactional feedback + media insert, stats aggregation, search, category filtering, and cascade + physical file deletion.
  - `csv_export_service_test.dart`: Required logical & structured CSV columns, RFC-4180 escaping (commas, quotes, newlines), UTF-8 output, and timestamped filenames.
  - `media_service_test.dart`: Extension and empty-file validation, persistent app storage copy, and safe deletion.
  - `auth_and_owner_binding_test.dart`: First-owner binding, rejecting unauthorized Google accounts, and explicit owner reset.
- **BLoC Tests (`test/bloc/`)**
  - `authentication_bloc_test.dart`
  - `user_details_bloc_test.dart`
  - `feedback_bloc_test.dart`
  - `media_bloc_test.dart`
  - `dashboard_bloc_test.dart`
  - `export_bloc_test.dart` (verifies CSV is never generated if biometric verification fails or is cancelled)
- **Widget Tests (`test/widget/screens_widget_test.dart`)**
  - Verifies layout, overflow safety, and state rendering across all 7 screens.
- **End-to-End Journey Tests (`test/e2e_journey_test.dart` & `integration_test/app_journey_test.dart`)**
  - Exercises Sign-In -> User Details -> Bug Report -> Image & Video Attachment -> Submit -> Thank You -> Simulated App Restart (real SQLite file) -> Dashboard -> Feedback Details -> Biometric Auth -> CSV Export file verification.

## Running Automated Tests

```bash
flutter analyze
flutter test
```

## Device Integration Tests (Real Hardware / Emulator)

`integration_test/app_journey_test.dart` runs with `IntegrationTestWidgetsFlutterBinding`:

```bash
flutter test integration_test/app_journey_test.dart
```

### Tests Requiring a Real Device & Configured Firebase Project

While all automated tests mock platform channels (`FirebaseAuth`, `GoogleSignIn`, `local_auth`, `image_picker`) so they run deterministically in CI, the following behaviors should also be verified manually on a physical Android/iOS device with Firebase configured (`google-services.json` / `GoogleService-Info.plist`):
1. Live Google OAuth account picker & Firebase token exchange.
2. Hardware Face ID / Touch ID / Android BiometricPrompt + PIN fallback prompt.
3. Camera capture & photo/video library OS permission prompts.
4. Inspecting the exported `.csv` file in Android **Files / Downloads** and iOS **Files > On My iPhone > FEEDBACKLY**, plus system share sheet delivery.
