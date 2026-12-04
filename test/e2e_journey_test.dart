import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:feedbackly/app/app.dart';
import 'package:feedbackly/app/di/injection.dart';
import 'package:feedbackly/core/services/auth_service.dart';
import 'package:feedbackly/core/services/biometric_service.dart';
import 'package:feedbackly/core/services/csv_export_service.dart';
import 'package:feedbackly/core/services/device_info_service.dart';
import 'package:feedbackly/core/services/media_service.dart';
import 'package:feedbackly/core/services/owner_binding_service.dart';
import 'package:feedbackly/database/app_database.dart';
import 'package:feedbackly/features/media/presentation/bloc/media_bloc.dart';
import 'package:feedbackly/features/media/presentation/bloc/media_event.dart';
import 'package:feedbackly/features/media/presentation/pages/media_collection_page.dart';
import 'package:feedbackly/models/auth_user.dart';
import 'package:feedbackly/models/feedback_bundle.dart';
import 'package:feedbackly/models/feedback_model.dart';
import 'package:feedbackly/models/media_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;

class _FakeAuthService implements AuthService {
  AuthUser? _current;

  @override
  bool get isFirebaseConfigured => true;

  @override
  AuthUser? get currentUser => _current;

  @override
  Stream<AuthUser?> authStateChanges() => Stream.value(_current);

  @override
  Future<AuthUser> signInWithGoogle() async {
    _current = const AuthUser(
      uid: 'owner-uid-001',
      email: 'owner@feedbackly.dev',
      displayName: 'Sanchita Sharma',
    );
    return _current!;
  }

  @override
  Future<void> signOut() async {
    _current = null;
  }
}

class _InMemoryOwnerBindingService extends OwnerBindingService {
  String? _uid;
  String? _email;
  DateTime? _lastDate;
  String? _lastPath;

  @override
  Future<String?> getBoundOwnerUid() async => _uid;

  @override
  Future<String?> getBoundOwnerEmail() async => _email;

  @override
  Future<bool> verifyOrBindOwner({
    required String uid,
    required String email,
  }) async {
    if (_uid == null) {
      _uid = uid;
      _email = email;
      return true;
    }
    return _uid == uid;
  }

  @override
  Future<void> resetOwnerBinding() async {
    _uid = null;
    _email = null;
  }

  @override
  Future<DateTime?> getLastExportDate() async => _lastDate;

  @override
  Future<String?> getLastExportPath() async => _lastPath;

  @override
  Future<void> saveLastExportMetadata({
    required DateTime timestamp,
    required String filePath,
  }) async {
    _lastDate = timestamp;
    _lastPath = filePath;
  }
}

class _FakeDeviceInfoService implements DeviceInfoService {
  @override
  Future<DeviceInfoModel> getDeviceInfo() async => const DeviceInfoModel(
        deviceModel: 'Pixel 9 Test',
        operatingSystem: 'Android',
        osVersion: '15',
        appVersion: '1.0.0+1',
      );
}

class _FakeBiometricService implements BiometricService {
  @override
  Future<bool> isAuthenticationAvailable() async => true;

  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async => const [];

  @override
  Future<BiometricAuthResult> authenticateForExport({String reason = ''}) async {
    return const BiometricAuthResult(outcome: BiometricOutcome.authenticated);
  }
}

class _FakeMediaService extends LocalMediaService {
  _FakeMediaService(this.storageDir)
      : super(baseDirectoryProvider: () async => storageDir);

  final Directory storageDir;

  @override
  Future<MediaModel?> pickImage({required ImageSource source}) async {
    final mediaDir = Directory(p.join(storageDir.path, 'feedbackly_media'))
      ..createSync(recursive: true);
    final dst = File(p.join(mediaDir.path, 'sample_screenshot.png'));
    dst.writeAsBytesSync([137, 80, 78, 71, 1, 2, 3, 4]);
    return MediaModel(
      fileName: 'sample_screenshot.png',
      filePath: dst.path,
      mediaType: MediaType.image,
      fileSize: 8,
      createdAt: DateTime.now().toUtc(),
    );
  }

  @override
  Future<MediaModel?> pickVideo({required ImageSource source}) async {
    final mediaDir = Directory(p.join(storageDir.path, 'feedbackly_media'))
      ..createSync(recursive: true);
    final dst = File(p.join(mediaDir.path, 'sample_recording.mp4'));
    dst.writeAsBytesSync([0, 0, 0, 24, 102, 116, 121, 112]);
    return MediaModel(
      fileName: 'sample_recording.mp4',
      filePath: dst.path,
      mediaType: MediaType.video,
      fileSize: 8,
      createdAt: DateTime.now().toUtc(),
    );
  }
}

class _SyncCsvExportService extends LocalCsvExportService {
  _SyncCsvExportService(this.exportDir)
      : super(customExportDirectoryProvider: () async => exportDir);

  final Directory exportDir;

  @override
  Future<ExportResult> exportToCsv({
    required records,
    required String deviceOwner,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final fileName = 'feedback_export_test.csv';
    final content = buildCsvContent(records: records, deviceOwner: deviceOwner);
    final file = File(p.join(exportDir.path, fileName));
    file.writeAsBytesSync(utf8.encode(content));
    return ExportResult(
      filePath: file.path,
      fileName: fileName,
      recordCount: records.length,
      exportedAt: timestamp.toUtc(),
      locationDescription: exportDir.path,
    );
  }
}

void main() {
  testWidgets(
      'End-to-end journey: Auth -> Profile -> Bug -> Image & Video -> Restart -> Dashboard -> Biometric CSV Export',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final tempDir = Directory.systemTemp.createTempSync('feedbackly_journey_');
    addTearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    final dbFile = File(p.join(tempDir.path, 'journey.sqlite'));
    final fakeAuth = _FakeAuthService();
    final ownerBinding = _InMemoryOwnerBindingService();
    final csvService = _SyncCsvExportService(tempDir);

    Future<void> bootApp() async {
      await configureDependencies(
        databaseOverride: AppDatabase.forTesting(NativeDatabase(dbFile)),
        authServiceOverride: fakeAuth,
        ownerBindingServiceOverride: ownerBinding,
        deviceInfoServiceOverride: _FakeDeviceInfoService(),
        biometricServiceOverride: _FakeBiometricService(),
        mediaServiceOverride: _FakeMediaService(tempDir),
        csvExportServiceOverride: csvService,
      );
      await tester.pumpWidget(FeedbacklyApp(key: UniqueKey()));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 500));
    }

    await bootApp();
    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text("Let's get to know you"), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, '+1 (555) 234-5678'),
      '+1 555 888 9999',
    );
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text("What's the issue?"), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Short summary of the problem'),
      'CSV export button overlaps bottom safe area',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Explain what happened, when it occurs, and any context...',
      ),
      'On compact viewports, the bottom CTA slightly clips against the inset.',
    );
    await tester.ensureVisible(find.text('Next: Attach Media'));
    await tester.tap(find.text('Next: Attach Media'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Show us what happened'), findsOneWidget);
    final mediaContext = tester.element(find.byType(MediaCollectionPage));
    mediaContext.read<MediaBloc>().add(
          const MediaPickImageRequested(ImageSource.gallery),
        );
    await tester.pump(const Duration(milliseconds: 300));
    mediaContext.read<MediaBloc>().add(
          const MediaPickVideoRequested(ImageSource.gallery),
        );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('sample_screenshot.png'), findsOneWidget);
    expect(find.text('sample_recording.mp4'), findsOneWidget);

    await tester.tap(find.text('Submit Feedback'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Feedback received!'), findsOneWidget);

    // Simulate app restart and verify SQLite persistence
    await tester.runAsync(() => getIt<AppDatabase>().close());
    await bootApp();

    await tester.tap(find.byTooltip('Feedback Dashboard'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('CSV export button overlaps bottom safe area'),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.text('CSV export button overlaps bottom safe area'),
    );
    await tester.tap(find.text('CSV export button overlaps bottom safe area'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Bug Description'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.arrowLeft).first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.byTooltip('Export CSV'));
    await tester.tap(find.byTooltip('Export CSV'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Export your feedback'), findsOneWidget);
    await tester.ensureVisible(find.text('Export CSV'));
    await tester.tap(find.text('Export CSV'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('CSV Ready'), findsOneWidget);
    final csvPath = await ownerBinding.getLastExportPath();
    expect(csvPath, isNotNull);
    final csvText = utf8.decode(File(csvPath!).readAsBytesSync());
    expect(csvText, contains('CSV export button overlaps bottom safe area'));
  });
}
