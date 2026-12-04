import '../../../../models/feedback_bundle.dart';
import '../../../../models/feedback_model.dart';
import '../../../../models/media_model.dart';

/// Contract for transactional feedback persistence, querying, stats, and deletion.
abstract class FeedbackRepository {
  Future<FeedbackBundle> submitFeedback({
    required FeedbackModel feedback,
    required List<MediaModel> attachments,
  });

  Future<List<FeedbackBundle>> getPagedFeedback({
    FeedbackCategory? categoryFilter,
    String? searchQuery,
    int limit = 15,
    int offset = 0,
  });

  Future<List<FeedbackBundle>> getAllFeedbackForExport();

  Future<FeedbackBundle?> getFeedbackDetails(int feedbackId);

  Future<DashboardStats> getDashboardStats();

  Future<int> getTotalCount();

  Future<void> deleteFeedback(int feedbackId);
}
