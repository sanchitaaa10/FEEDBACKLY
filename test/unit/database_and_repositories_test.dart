import 'dart:io';

import 'package:drift/native.dart';
import 'package:feedbackly/core/services/media_service.dart';
import 'package:feedbackly/database/app_database.dart';
import 'package:feedbackly/features/feedback/data/repositories/feedback_repository_impl.dart';
import 'package:feedbackly/features/user_details/data/repositories/user_repository_impl.dart';
import 'package:feedbackly/models/feedback_model.dart';
import 'package:feedbackly/models/media_model.dart';
import 'package:feedbackly/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  late AppDatabase db;
  late LocalMediaService mediaService;
  late UserRepositoryImpl userRepository;
  late FeedbackRepositoryImpl feedbackRepository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('feedbackly_db_test_');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    mediaService = LocalMediaService(
      baseDirectoryProvider: () async => tempDir,
    );
    userRepository = UserRepositoryImpl(database: db);
    feedbackRepository = FeedbackRepositoryImpl(
      database: db,
      mediaService: mediaService,
    );
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('saves and updates user profile in SQLite without duplicates', () async {
    final now = DateTime.now().toUtc();
    final saved = await userRepository.saveUserDetails(
      UserModel(
        googleUid: 'uid-1',
        name: 'Sanchita',
        email: 'sanchita@example.com',
        phone: '+1 555 123 4567',
        organization: 'Acme',
        designation: 'QA',
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(saved.id, isNotNull);

    final updated = await userRepository.saveUserDetails(
      saved.copyWith(phone: '+1 555 999 0000'),
    );
    expect(updated.id, saved.id);
    expect(updated.phone, '+1 555 999 0000');

    final fetched = await userRepository.getByGoogleUid('uid-1');
    expect(fetched?.name, 'Sanchita');
  });

  test('transactional feedback submission persists media, stats, search, and safe delete', () async {
    final now = DateTime.now().toUtc();
    final user = await userRepository.saveUserDetails(
      UserModel(
        googleUid: 'uid-2',
        name: 'Alex Reporter',
        email: 'alex@example.com',
        phone: '+1 555 333 4444',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final mediaFile = File('${tempDir.path}/shot.png');
    await mediaFile.writeAsBytes([1, 2, 3, 4]);

    final bundle1 = await feedbackRepository.submitFeedback(
      feedback: FeedbackModel(
        feedbackUid: 'FB-100001',
        userId: user.id!,
        title: 'Checkout freeze on payment',
        category: FeedbackCategory.bugReport,
        description: 'App becomes unresponsive when tapping Pay Now.',
        severity: FeedbackSeverity.critical,
        reproducibility: Reproducibility.always,
        expectedResult: 'Payment sheet opens',
        actualResult: 'Spinner hangs indefinitely',
        reproductionSteps: '1. Add item\n2. Tap Pay',
        deviceModel: 'Pixel 9',
        operatingSystem: 'Android',
        osVersion: '15',
        appVersion: '1.0.0',
        createdAt: now,
        updatedAt: now,
      ),
      attachments: [
        MediaModel(
          fileName: 'shot.png',
          filePath: mediaFile.path,
          mediaType: MediaType.image,
          fileSize: 4,
          createdAt: now,
        ),
      ],
    );

    await feedbackRepository.submitFeedback(
      feedback: FeedbackModel(
        feedbackUid: 'FB-100002',
        userId: user.id!,
        title: 'Add dark theme toggle',
        category: FeedbackCategory.featureRequest,
        description: 'Would love an optional dark theme in profile settings.',
        severity: FeedbackSeverity.low,
        reproducibility: Reproducibility.always,
        deviceModel: 'Pixel 9',
        operatingSystem: 'Android',
        osVersion: '15',
        appVersion: '1.0.0',
        createdAt: now.add(const Duration(seconds: 5)),
        updatedAt: now.add(const Duration(seconds: 5)),
      ),
      attachments: const [],
    );

    final stats = await feedbackRepository.getDashboardStats();
    expect(stats.totalCount, 2);
    expect(stats.bugReportCount, 1);
    expect(stats.featureRequestCount, 1);
    expect(stats.criticalCount, 1);

    final searchByUid = await feedbackRepository.getPagedFeedback(
      searchQuery: 'FB-100001',
    );
    expect(searchByUid.length, 1);
    expect(searchByUid.first.media.length, 1);

    final filtered = await feedbackRepository.getPagedFeedback(
      categoryFilter: FeedbackCategory.featureRequest,
    );
    expect(filtered.length, 1);
    expect(filtered.first.feedback.feedbackUid, 'FB-100002');

    // Delete feedback and confirm media file & DB record are removed.
    await feedbackRepository.deleteFeedback(bundle1.feedback.id!);
    expect(await mediaFile.exists(), isFalse);
    expect(await feedbackRepository.getTotalCount(), 1);
  });
}
