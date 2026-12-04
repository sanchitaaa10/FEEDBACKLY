import 'package:equatable/equatable.dart';

import 'feedback_model.dart';
import 'media_model.dart';
import 'user_model.dart';

/// Aggregated feedback record joined with its submitter and media attachments.
class FeedbackBundle extends Equatable {
  const FeedbackBundle({
    required this.feedback,
    required this.user,
    required this.media,
  });

  final FeedbackModel feedback;
  final UserModel user;
  final List<MediaModel> media;

  @override
  List<Object?> get props => [feedback, user, media];
}

/// Dashboard summary counters computed from SQLite.
class DashboardStats extends Equatable {
  const DashboardStats({
    this.totalCount = 0,
    this.bugReportCount = 0,
    this.featureRequestCount = 0,
    this.criticalCount = 0,
  });

  final int totalCount;
  final int bugReportCount;
  final int featureRequestCount;
  final int criticalCount;

  @override
  List<Object?> get props => [
        totalCount,
        bugReportCount,
        featureRequestCount,
        criticalCount,
      ];
}

/// Metadata returned after generating & saving a CSV export.
class ExportResult extends Equatable {
  const ExportResult({
    required this.filePath,
    required this.fileName,
    required this.recordCount,
    required this.exportedAt,
    required this.locationDescription,
  });

  final String filePath;
  final String fileName;
  final int recordCount;
  final DateTime exportedAt;
  final String locationDescription;

  @override
  List<Object?> get props => [
        filePath,
        fileName,
        recordCount,
        exportedAt,
        locationDescription,
      ];
}
