# FEEDBACKLY — Smart User Feedback & Bug Reporting System

> A production-grade Flutter mobile application for authenticated device owners to collect structured user feedback and bug reports, attach visual evidence, persist records locally in SQLite, manage reports in an analytics dashboard, and export CSV datasets protected by biometric authentication.

---

## 1. Project Overview

**FEEDBACKLY** streamlines mobile QA, beta testing, and on-device user feedback collection into a cohesive five-step submission workflow backed by an owner-only management dashboard and biometric-gated CSV export.

## 2. Problem Statement

Product teams, QA engineers, and beta testers frequently rely on fragmented notes, chat messages, or unstructured forms to capture bugs on test devices. Screenshots get lost, device/OS metadata is omitted, and sensitive reporter contact details sit unprotected on shared devices.

## 3. Objectives

- Restrict feedback collection and exports to a verified **authorized device owner** via Firebase Google Sign-In and hardware-backed owner binding.
- Capture validated reporter contact metadata alongside structured bug severity, reproducibility, expected/actual outcomes, and automatic device telemetry.
- Persist media attachments safely in application-specific storage while storing normalized relational records in **SQLite (Drift)**.
- Protect data exports behind **biometric / device credential authentication** (`local_auth`) and write RFC-4180 UTF-8 CSV files to accessible device storage.

## 4. Key Features

- **Google Sign-In & Owner Lock**: Firebase Authentication + Google Sign-In (`google_sign_in` v7) bound to the first authorized owner account via `flutter_secure_storage`, with explicit Owner Reset support.
- **5-Step Core Workflow**:
  1. **Google Login Screen** — Minimalist onboarding with owner-binding protection.
  2. **User Details Screen** — Pre-filled from Google Auth, inline validation, saved to SQLite.
  3. **Bug Description Screen** — Category chips, severity cards, reproducibility, auto-captured device/OS/app info, and draft preservation across navigation.
  4. **Media Collection Screen** — Image & video capture/picking, size/type validation, thumbnail & video playback previews, persistent app media directory.
  5. **Thank You Screen** — Lottie success animation, unique `FB-XXXXXX` ID, submission summary, and quick actions.
- **Owner Dashboard & Details**: Live KPI stat cards, debounced search (ID, title, description, category), category filters, lazy-loaded pagination, full media viewer, and cascade deletion with physical file cleanup.
- **Biometric CSV Export**: `local_auth` verification (Face ID, fingerprint, or device PIN/pattern/password) required before generating timestamped `feedback_export_YYYYMMDD_HHMMSS.csv` files and sharing via system share sheet.

## 5. Application Screenshots

| Screen | Purpose | Highlights |
| --- | --- | --- |
| **1. Google Login** | Owner authentication | Custom vector art, owner-lock chip, Owner Reset confirmation |
| **2. User Details** | Reporter contact capture | Google Auth pre-fill, inline validation, step progress bar |
| **3. Bug Description** | Structured issue form | Category chips, severity cards, auto device telemetry |
| **4. Media Collection** | Visual evidence | Image/video picker sheets, grid preview, file size badges |
| **5. Thank You** | Submission confirmation | Lottie animation, copyable `FB-XXXXXX` ID, summary card |
| **6. Dashboard** | Feedback management | KPI stats, search, category filters, lazy pagination |
| **7. Secure Export** | Biometric CSV download | Face ID / Fingerprint / PIN gate, Downloads/Files save + Share |

> Add device screenshots under `docs/screenshots/` once captured on your Android/iOS build target.

## 6. Tech Stack

- **Framework**: Flutter (Material 3), Dart 3.13+
- **State Management**: `flutter_bloc`, `bloc`, `equatable`
- **Database**: SQLite via `drift` + `sqlite3_flutter_libs`
- **Authentication**: `firebase_core`, `firebase_auth`, `google_sign_in`, `flutter_secure_storage`
- **Navigation & DI**: `go_router`, `get_it`
- **Device & Media**: `image_picker`, `file_picker`, `video_player`, `device_info_plus`, `package_info_plus`, `permission_handler`, `path_provider`
- **Security & Export**: `local_auth`, `csv`, `share_plus`
- **UI & Motion**: `google_fonts` (Plus Jakarta Sans / Inter), `flutter_animate`, `lottie`, `flutter_svg`, `lucide_icons_flutter`

## 7. Architecture Diagram

```mermaid
flowchart TD
  UI["Presentation Layer (7 Screens + Reusable Widgets)"] --> BLoC["BLoC Layer (Auth, UserDetails, Feedback, Media, Dashboard, Export)"]
  BLoC --> Repo["Repository Layer (Auth, User, Feedback, Media Repositories)"]
  Repo --> Services["Platform Services (Firebase Auth, OwnerBinding, DeviceInfo, Media, Biometrics, CSV Export)"]
  Repo --> DB["Drift SQLite Database (Users, FeedbackEntries, MediaEntries)"]
  DI["get_it Dependency Injection Container"] -.-> BLoC
  DI -.-> Repo
  DI -.-> Services
  Router["go_router (Auth-Protected Routes)"] --> UI
```

## 8. Folder Structure

```text
lib/
  main.dart
  app/
    app.dart
    di/injection.dart
    router/app_router.dart
    theme/ (app_colors.dart, app_typography.dart, app_theme.dart)
  core/
    constants/app_constants.dart
    errors/failures.dart
    services/ (auth, biometric, csv_export, device_info, media, notification, owner_binding)
    utils/ (app_logger.dart, formatters.dart, validators.dart)
    widgets/ (primary_button, secondary_button, custom_text_field, step_progress_bar, loading, empty, error, snackbar, dialog)
  database/
    app_database.dart
    tables/ (users_table.dart, feedback_table.dart, media_table.dart)
    daos/ (user_dao.dart, feedback_dao.dart, media_dao.dart)
  models/ (auth_user.dart, user_model.dart, feedback_model.dart, media_model.dart, feedback_bundle.dart)
  features/
    authentication/
    user_details/
    feedback/
    media/
    dashboard/
    export/
```

## 9. Database Schema

```mermaid
erDiagram
  USERS ||--o{ FEEDBACK : submits
  FEEDBACK ||--o{ MEDIA : contains

  USERS {
    int id PK
    string google_uid UK
    string name
    string email
    string phone
    string organization
    string designation
    datetime created_at
    datetime updated_at
  }

  FEEDBACK {
    int id PK
    string feedback_uid UK
    int user_id FK
    string title
    string category
    string description
    string severity
    string reproducibility
    string expected_result
    string actual_result
    string reproduction_steps
    string device_model
    string operating_system
    string os_version
    string app_version
    datetime created_at
    datetime updated_at
  }

  MEDIA {
    int id PK
    int feedback_id FK
    string file_name
    string file_path
    string media_type
    int file_size
    datetime created_at
  }
```

Foreign keys (`PRAGMA foreign_keys = ON`) and `ON DELETE CASCADE` ensure referential integrity; physical files in `feedbackly_media/` are cleaned up alongside DB deletion.

## 10. Authentication Workflow

```mermaid
sequenceDiagram
  actor Owner
  participant Login as LoginPage / AuthBloc
  participant Google as GoogleSignIn & FirebaseAuth
  participant Bind as OwnerBindingService (SecureStorage)
  participant Router as GoRouter Guard

  Owner->>Login: Tap "Continue with Google"
  Login->>Google: authenticate() + signInWithCredential()
  Google-->>Login: AuthUser(uid, email)
  Login->>Bind: verifyOrBindOwner(uid, email)
  alt First owner or matching UID
    Bind-->>Login: authorized = true
    Login->>Router: Emit AuthAuthenticated
    Router-->>Owner: Redirect to /user-details
  else Different Google account
    Bind-->>Login: authorized = false
    Login->>Google: signOut()
    Login-->>Owner: Show Owner Mismatch + Owner Reset option
  end
```

## 11. BLoC Implementation

Six dedicated BLoCs decouple all business logic from widgets:
- `AuthenticationBloc` — session checks, Google Sign-In, owner verification, sign-out, owner reset.
- `UserDetailsBloc` — profile pre-fill from Google/SQLite, field validation, profile upsert.
- `FeedbackBloc` — device telemetry capture, draft preservation across backward/forward navigation, validation, transactional submission, form reset.
- `MediaBloc` — image/video selection, size/extension constraints, attachment removal, cleanup.
- `DashboardBloc` — KPI stats, debounced search, category filters, paginated lazy loading, deletion.
- `ExportBloc` — biometric challenge orchestration, SQLite join export, last-export persistence, system share trigger.

## 12. Media Management

- Images (`PNG`, `JPG`, `JPEG`, `WEBP`, `HEIC`, max 15 MB) and videos (`MP4`, `MOV`, `M4V`, `WEBM`, max 60 MB) are copied into `<ApplicationDocumentsDirectory>/feedbackly_media/` with UUID prefixes.
- SQLite stores only lightweight metadata (`file_name`, `file_path`, `media_type`, `file_size`, `created_at`).
- If a submission transaction fails, orphaned files are automatically removed; deleting a feedback entry also deletes its media files.

## 13. Biometric Authentication

`LocalAuthBiometricService` invokes `local_auth` with `biometricOnly: false` and `persistAcrossBackgrounding: true`, supporting Face ID, Touch ID / Android BiometricPrompt, and device PIN/pattern/passcode fallback. Cancellation, hardware unavailability, or missing lock screen credentials halt export cleanly without generating any CSV file.

## 14. CSV Export Implementation

`LocalCsvExportService` joins `feedback`, `users`, and `media` records and encodes RFC-4180 UTF-8 CSV data containing the five required logical summary columns (`Device Owner`, `User Details`, `Bug/Issue`, `User Device`, `Description and Media Links`) plus individual structured columns (`Feedback ID`, `Feedback Title`, `Category`, `Severity`, `Reproducibility`, `User Name`, `User Email`, `User Phone`, `Organization`, `Role / Designation`, `Device Model`, `Operating System`, `OS Version`, `App Version`, `Description`, `Expected Result`, `Actual Result`, `Reproduction Steps`, `Media Links`, `Submission Date`).

- **Android**: Saves to `/storage/emulated/0/Download/FEEDBACKLY` when accessible, falling back to external downloads or app documents `feedbackly_exports/`.
- **iOS**: Saves to `<ApplicationDocumentsDirectory>/feedbackly_exports/`, exposed directly in the iOS **Files** app via `UIFileSharingEnabled` and `LSSupportsOpeningDocumentsInPlace` in `ios/Runner/Info.plist`.

## 15. Installation Instructions

```bash
git clone https://github.com/sanchitaaa10/FEEDBACKLY.git
cd FEEDBACKLY
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

## 16. Firebase Setup

> **Security Note**: Firebase credential files (`google-services.json`, `GoogleService-Info.plist`) are intentionally **not** committed to source control.

1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/) and enable **Authentication -> Sign-in method -> Google**.
2. **Android**:
   - Register Android package `com.feedbackly.feedbackly`.
   - Generate debug/release SHA-1 and SHA-256 fingerprints (`./gradlew signingReport` inside `android/`).
   - Add SHA-1 & SHA-256 to Firebase Project Settings.
   - Download `google-services.json` and place it at `android/app/google-services.json`.
   - Apply `com.google.gms.google-services` in `android/settings.gradle.kts` and `android/app/build.gradle.kts` (see [DEVELOPMENT.md](DEVELOPMENT.md)).
3. **iOS**:
   - Register Bundle ID `com.feedbackly.feedbackly`.
   - Download `GoogleService-Info.plist` and add it to `ios/Runner/` via Xcode.
   - Add `CFBundleURLTypes` with your `REVERSED_CLIENT_ID` from `GoogleService-Info.plist` to `ios/Runner/Info.plist`.

## 17. Configuration Instructions

See [DEVELOPMENT.md](DEVELOPMENT.md) for detailed Android Gradle, iOS Info.plist, permissions, and Drift codegen steps.

## 18. Running the Application

```bash
flutter run
```

## 19. Running Tests

```bash
flutter analyze
flutter test
```

See [TESTING.md](TESTING.md) for unit, BLoC, widget, E2E journey, and real-device integration test instructions.

## 20. Future Enhancements

- Optional cloud backup sync (Firestore / Cloud Storage) for multi-device owner recovery.
- Automated screenshot annotation/drawing tool before media attachment.
- Export filtering by date range and severity, plus JSON/PDF report templates.
