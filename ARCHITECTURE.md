# FEEDBACKLY Architecture Guide

## Architectural Principles

FEEDBACKLY follows **Clean Architecture** combined with a **feature-first folder structure**, **Repository Pattern**, **Service Layer**, **BLoC state management**, and **get_it dependency injection**.

### Layer Responsibilities

1. **Presentation Layer (`features/*/presentation/`)**
   - Pages (`pages/`), feature widgets (`widgets/`), and BLoCs (`bloc/`).
   - Widgets never call SQLite, Firebase, or `local_auth` directly — all state changes flow through `Bloc` events and immutable `Equatable` states.
2. **Domain Layer (`features/*/domain/` & `models/`)**
   - Pure Dart domain models (`AuthUser`, `UserModel`, `FeedbackModel`, `MediaModel`, `FeedbackBundle`, `DashboardStats`, `ExportResult`) and repository contracts (`AuthRepository`, `UserRepository`, `FeedbackRepository`, `MediaRepository`).
3. **Data & Infrastructure Layer (`features/*/data/`, `database/`, `core/services/`)**
   - Drift SQLite database (`Users`, `FeedbackEntries`, `MediaEntries`), DAOs (`UserDao`, `FeedbackDao`, `MediaDao`), repository implementations, and platform service wrappers (`AuthService`, `OwnerBindingService`, `DeviceInfoService`, `MediaService`, `BiometricService`, `CsvExportService`).

## Navigation & Route Protection

`lib/app/router/app_router.dart` wires `GoRouter` with `GoRouterRefreshStream(authBloc.stream)`:

```mermaid
flowchart LR
  Start["App Launch"] --> Check["AuthCheckRequested"]
  Check -->|Unauthenticated| Login["/login"]
  Check -->|Authenticated| UserDetails["/user-details"]
  UserDetails --> BugDesc["/bug-description"]
  BugDesc --> Media["/media-collection"]
  Media --> ThankYou["/thank-you"]
  ThankYou -->|Submit Another| UserDetails
  ThankYou -->|View All| Dashboard["/dashboard"]
  UserDetails -->|Dashboard Icon| Dashboard
  Dashboard --> Details["/dashboard/details/:id"]
  Dashboard --> Export["/export"]
```

Any attempt to navigate to a protected route while unauthenticated automatically redirects to `/login`.

## Dependency Injection Graph

`lib/app/di/injection.dart` registers all singletons and BLoC factories via `get_it`, with optional override parameters (`databaseOverride`, `authServiceOverride`, etc.) enabling deterministic hermetic testing without modifying production code.
