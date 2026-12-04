import 'package:drift/drift.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/services/media_service.dart';
import '../../../../database/app_database.dart';
import '../../../../models/feedback_bundle.dart';
import '../../../../models/feedback_model.dart';
import '../../../../models/media_model.dart';
import '../../../../models/user_model.dart';
import '../../domain/repositories/feedback_repository.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl({
    required AppDatabase database,
    required MediaService mediaService,
  })  : _db = database,
        _mediaService = mediaService;

  final AppDatabase _db;
  final MediaService _mediaService;

  FeedbackModel _toFeedbackDomain(FeedbackRow row) {
    return FeedbackModel(
      id: row.id,
      feedbackUid: row.feedbackUid,
      userId: row.userId,
      title: row.title,
      category: FeedbackCategory.fromLabel(row.category),
      description: row.description,
      severity: FeedbackSeverity.fromLabel(row.severity),
      reproducibility: Reproducibility.fromLabel(row.reproducibility),
      expectedResult: row.expectedResult,
      actualResult: row.actualResult,
      reproductionSteps: row.reproductionSteps,
      deviceModel: row.deviceModel,
      operatingSystem: row.operatingSystem,
      osVersion: row.osVersion,
      appVersion: row.appVersion,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  MediaModel _toMediaDomain(MediaRow row) {
    return MediaModel(
      id: row.id,
      feedbackId: row.feedbackId,
      fileName: row.fileName,
      filePath: row.filePath,
      mediaType: MediaType.fromValue(row.mediaType),
      fileSize: row.fileSize,
      createdAt: row.createdAt,
    );
  }

  UserModel _toUserDomain(UserRow row) {
    return UserModel(
      id: row.id,
      googleUid: row.googleUid,
      name: row.name,
      email: row.email,
      phone: row.phone,
      organization: row.organization,
      designation: row.designation,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  @override
  Future<FeedbackBundle> submitFeedback({
    required FeedbackModel feedback,
    required List<MediaModel> attachments,
  }) async {
    try {
      final insertedId = await _db.transaction(() async {
        final fbId = await _db.feedbackDao.insertFeedback(
          FeedbackEntriesCompanion(
            feedbackUid: Value(feedback.feedbackUid),
            userId: Value(feedback.userId),
            title: Value(feedback.title.trim()),
            category: Value(feedback.category.label),
            description: Value(feedback.description.trim()),
            severity: Value(feedback.severity.label),
            reproducibility: Value(feedback.reproducibility.label),
            expectedResult: Value(feedback.expectedResult.trim()),
            actualResult: Value(feedback.actualResult.trim()),
            reproductionSteps: Value(feedback.reproductionSteps.trim()),
            deviceModel: Value(feedback.deviceModel),
            operatingSystem: Value(feedback.operatingSystem),
            osVersion: Value(feedback.osVersion),
            appVersion: Value(feedback.appVersion),
            createdAt: Value(feedback.createdAt),
            updatedAt: Value(feedback.updatedAt),
          ),
        );

        if (attachments.isNotEmpty) {
          await _db.mediaDao.insertAll(
            attachments
                .map(
                  (m) => MediaEntriesCompanion(
                    feedbackId: Value(fbId),
                    fileName: Value(m.fileName),
                    filePath: Value(m.filePath),
                    mediaType: Value(m.mediaType.value),
                    fileSize: Value(m.fileSize),
                    createdAt: Value(m.createdAt),
                  ),
                )
                .toList(),
          );
        }

        return fbId;
      });

      final bundle = await getFeedbackDetails(insertedId);
      if (bundle == null) {
        throw const DatabaseFailure(
          'Feedback was saved but could not be reloaded.',
        );
      }
      return bundle;
    } catch (e) {
      // Clean up orphaned media files if transaction fails.
      for (final media in attachments) {
        await _mediaService.deleteStoredFile(media.filePath);
      }
      if (e is DatabaseFailure) rethrow;
      throw DatabaseFailure('Failed saving feedback entry: $e');
    }
  }

  Future<List<FeedbackBundle>> _hydrateBundles(List<FeedbackRow> rows) async {
    if (rows.isEmpty) return const [];

    final userCache = <int, UserModel>{};
    final bundles = <FeedbackBundle>[];

    for (final row in rows) {
      var user = userCache[row.userId];
      if (user == null) {
        final userRow = await _db.userDao.findById(row.userId);
        if (userRow == null) continue;
        user = _toUserDomain(userRow);
        userCache[row.userId] = user;
      }
      final mediaRows = await _db.mediaDao.findByFeedbackId(row.id);
      bundles.add(
        FeedbackBundle(
          feedback: _toFeedbackDomain(row),
          user: user,
          media: mediaRows.map(_toMediaDomain).toList(),
        ),
      );
    }

    return bundles;
  }

  @override
  Future<List<FeedbackBundle>> getPagedFeedback({
    FeedbackCategory? categoryFilter,
    String? searchQuery,
    int limit = 15,
    int offset = 0,
  }) async {
    try {
      final rows = await _db.feedbackDao.fetchPaged(
        categoryFilter: categoryFilter?.label,
        searchQuery: searchQuery,
        limit: limit,
        offset: offset,
      );
      return _hydrateBundles(rows);
    } catch (e) {
      throw DatabaseFailure('Failed loading feedback list: $e');
    }
  }

  @override
  Future<List<FeedbackBundle>> getAllFeedbackForExport() async {
    try {
      final rows = await _db.feedbackDao.fetchAllOrdered();
      return _hydrateBundles(rows);
    } catch (e) {
      throw DatabaseFailure('Failed retrieving records for export: $e');
    }
  }

  @override
  Future<FeedbackBundle?> getFeedbackDetails(int feedbackId) async {
    try {
      final row = await _db.feedbackDao.findById(feedbackId);
      if (row == null) return null;
      final hydrated = await _hydrateBundles([row]);
      return hydrated.isEmpty ? null : hydrated.first;
    } catch (e) {
      throw DatabaseFailure('Failed loading feedback details: $e');
    }
  }

  @override
  Future<DashboardStats> getDashboardStats() async {
    try {
      return await _db.feedbackDao.fetchStats();
    } catch (e) {
      throw DatabaseFailure('Failed loading dashboard statistics: $e');
    }
  }

  @override
  Future<int> getTotalCount() async {
    try {
      return await _db.feedbackDao.countAll();
    } catch (e) {
      throw DatabaseFailure('Failed counting feedback records: $e');
    }
  }

  @override
  Future<void> deleteFeedback(int feedbackId) async {
    try {
      final mediaRows = await _db.mediaDao.findByFeedbackId(feedbackId);
      await _db.transaction(() async {
        await _db.mediaDao.deleteByFeedbackId(feedbackId);
        await _db.feedbackDao.deleteById(feedbackId);
      });
      for (final media in mediaRows) {
        await _mediaService.deleteStoredFile(media.filePath);
      }
    } catch (e) {
      throw DatabaseFailure('Failed deleting feedback entry: $e');
    }
  }
}
