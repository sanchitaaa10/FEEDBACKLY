import 'package:get_it/get_it.dart';

import '../../core/services/auth_service.dart';
import '../../core/services/biometric_service.dart';
import '../../core/services/csv_export_service.dart';
import '../../core/services/device_info_service.dart';
import '../../core/services/media_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/owner_binding_service.dart';
import '../../database/app_database.dart';
import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/export/presentation/bloc/export_bloc.dart';
import '../../features/feedback/data/repositories/feedback_repository_impl.dart';
import '../../features/feedback/domain/repositories/feedback_repository.dart';
import '../../features/feedback/presentation/bloc/feedback_bloc.dart';
import '../../features/media/data/repositories/media_repository_impl.dart';
import '../../features/media/domain/repositories/media_repository.dart';
import '../../features/media/presentation/bloc/media_bloc.dart';
import '../../features/user_details/data/repositories/user_repository_impl.dart';
import '../../features/user_details/domain/repositories/user_repository.dart';
import '../../features/user_details/presentation/bloc/user_details_bloc.dart';

final GetIt getIt = GetIt.instance;

/// Registers database, services, repositories, and BLoCs in GetIt.
Future<void> configureDependencies({
  AppDatabase? databaseOverride,
  AuthService? authServiceOverride,
  OwnerBindingService? ownerBindingServiceOverride,
  DeviceInfoService? deviceInfoServiceOverride,
  BiometricService? biometricServiceOverride,
  MediaService? mediaServiceOverride,
  CsvExportService? csvExportServiceOverride,
}) async {
  if (getIt.isRegistered<AppDatabase>()) {
    await getIt.reset();
  }

  // Database
  getIt.registerLazySingleton<AppDatabase>(
    () => databaseOverride ?? AppDatabase(),
  );

  // Core Services
  getIt.registerLazySingleton<OwnerBindingService>(
    () => ownerBindingServiceOverride ?? OwnerBindingService(),
  );
  getIt.registerLazySingleton<AuthService>(
    () => authServiceOverride ?? FirebaseAuthService(),
  );
  getIt.registerLazySingleton<DeviceInfoService>(
    () => deviceInfoServiceOverride ?? PlatformDeviceInfoService(),
  );
  getIt.registerLazySingleton<BiometricService>(
    () => biometricServiceOverride ?? LocalAuthBiometricService(),
  );
  getIt.registerLazySingleton<MediaService>(
    () => mediaServiceOverride ?? LocalMediaService(),
  );
  getIt.registerLazySingleton<CsvExportService>(
    () => csvExportServiceOverride ?? LocalCsvExportService(),
  );
  getIt.registerLazySingleton<NotificationService>(
    () => NotificationService(),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      authService: getIt<AuthService>(),
      ownerBindingService: getIt<OwnerBindingService>(),
    ),
  );
  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(database: getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<MediaRepository>(
    () => MediaRepositoryImpl(mediaService: getIt<MediaService>()),
  );
  getIt.registerLazySingleton<FeedbackRepository>(
    () => FeedbackRepositoryImpl(
      database: getIt<AppDatabase>(),
      mediaService: getIt<MediaService>(),
    ),
  );

  // BLoCs
  getIt.registerFactory<AuthenticationBloc>(
    () => AuthenticationBloc(authRepository: getIt<AuthRepository>()),
  );
  getIt.registerFactory<UserDetailsBloc>(
    () => UserDetailsBloc(userRepository: getIt<UserRepository>()),
  );
  getIt.registerFactory<FeedbackBloc>(
    () => FeedbackBloc(
      feedbackRepository: getIt<FeedbackRepository>(),
      deviceInfoService: getIt<DeviceInfoService>(),
    ),
  );
  getIt.registerFactory<MediaBloc>(
    () => MediaBloc(mediaRepository: getIt<MediaRepository>()),
  );
  getIt.registerFactory<DashboardBloc>(
    () => DashboardBloc(feedbackRepository: getIt<FeedbackRepository>()),
  );
  getIt.registerFactory<ExportBloc>(
    () => ExportBloc(
      feedbackRepository: getIt<FeedbackRepository>(),
      biometricService: getIt<BiometricService>(),
      csvExportService: getIt<CsvExportService>(),
      ownerBindingService: getIt<OwnerBindingService>(),
    ),
  );
}
