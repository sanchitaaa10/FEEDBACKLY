import 'package:equatable/equatable.dart';

enum FeedbackCategory {
  bugReport('Bug Report', 'Bugs'),
  featureRequest('Feature Request', 'Feature Requests'),
  uiUxIssue('UI/UX Issue', 'UI/UX'),
  performanceIssue('Performance Issue', 'Performance'),
  generalFeedback('General Feedback', 'General');

  const FeedbackCategory(this.label, this.shortLabel);

  final String label;
  final String shortLabel;

  static FeedbackCategory fromLabel(String value) {
    return FeedbackCategory.values.firstWhere(
      (e) => e.label.toLowerCase() == value.trim().toLowerCase(),
      orElse: () => FeedbackCategory.bugReport,
    );
  }
}

enum FeedbackSeverity {
  low('Low'),
  medium('Medium'),
  high('High'),
  critical('Critical');

  const FeedbackSeverity(this.label);

  final String label;

  static FeedbackSeverity fromLabel(String value) {
    return FeedbackSeverity.values.firstWhere(
      (e) => e.label.toLowerCase() == value.trim().toLowerCase(),
      orElse: () => FeedbackSeverity.medium,
    );
  }
}

enum Reproducibility {
  always('Always'),
  sometimes('Sometimes'),
  rarely('Rarely'),
  unableToReproduce('Unable to Reproduce');

  const Reproducibility(this.label);

  final String label;

  static Reproducibility fromLabel(String value) {
    return Reproducibility.values.firstWhere(
      (e) => e.label.toLowerCase() == value.trim().toLowerCase(),
      orElse: () => Reproducibility.always,
    );
  }
}

/// Automatically detected device & app environment metadata.
class DeviceInfoModel extends Equatable {
  const DeviceInfoModel({
    required this.deviceModel,
    required this.operatingSystem,
    required this.osVersion,
    required this.appVersion,
  });

  final String deviceModel;
  final String operatingSystem;
  final String osVersion;
  final String appVersion;

  static const empty = DeviceInfoModel(
    deviceModel: 'Unknown Device',
    operatingSystem: 'Unknown OS',
    osVersion: 'Unknown',
    appVersion: '1.0.0',
  );

  @override
  List<Object?> get props => [
        deviceModel,
        operatingSystem,
        osVersion,
        appVersion,
      ];
}

/// Core feedback & bug report record persisted in SQLite.
class FeedbackModel extends Equatable {
  const FeedbackModel({
    this.id,
    required this.feedbackUid,
    required this.userId,
    required this.title,
    required this.category,
    required this.description,
    required this.severity,
    required this.reproducibility,
    this.expectedResult = '',
    this.actualResult = '',
    this.reproductionSteps = '',
    required this.deviceModel,
    required this.operatingSystem,
    required this.osVersion,
    required this.appVersion,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String feedbackUid;
  final int userId;
  final String title;
  final FeedbackCategory category;
  final String description;
  final FeedbackSeverity severity;
  final Reproducibility reproducibility;
  final String expectedResult;
  final String actualResult;
  final String reproductionSteps;
  final String deviceModel;
  final String operatingSystem;
  final String osVersion;
  final String appVersion;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        id,
        feedbackUid,
        userId,
        title,
        category,
        description,
        severity,
        reproducibility,
        expectedResult,
        actualResult,
        reproductionSteps,
        deviceModel,
        operatingSystem,
        osVersion,
        appVersion,
        createdAt,
        updatedAt,
      ];
}
