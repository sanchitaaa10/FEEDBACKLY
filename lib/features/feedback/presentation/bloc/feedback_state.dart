import 'package:equatable/equatable.dart';

import '../../../../models/feedback_bundle.dart';
import '../../../../models/feedback_model.dart';

enum FeedbackStatus {
  initial,
  loadingDeviceInfo,
  editing,
  validationError,
  readyForMedia,
  submitting,
  submitted,
  failure,
}

class FeedbackDraft extends Equatable {
  const FeedbackDraft({
    this.category = FeedbackCategory.bugReport,
    this.title = '',
    this.description = '',
    this.severity = FeedbackSeverity.medium,
    this.reproducibility = Reproducibility.always,
    this.expectedResult = '',
    this.actualResult = '',
    this.reproductionSteps = '',
  });

  final FeedbackCategory category;
  final String title;
  final String description;
  final FeedbackSeverity severity;
  final Reproducibility reproducibility;
  final String expectedResult;
  final String actualResult;
  final String reproductionSteps;

  FeedbackDraft copyWith({
    FeedbackCategory? category,
    String? title,
    String? description,
    FeedbackSeverity? severity,
    Reproducibility? reproducibility,
    String? expectedResult,
    String? actualResult,
    String? reproductionSteps,
  }) {
    return FeedbackDraft(
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      reproducibility: reproducibility ?? this.reproducibility,
      expectedResult: expectedResult ?? this.expectedResult,
      actualResult: actualResult ?? this.actualResult,
      reproductionSteps: reproductionSteps ?? this.reproductionSteps,
    );
  }

  @override
  List<Object?> get props => [
        category,
        title,
        description,
        severity,
        reproducibility,
        expectedResult,
        actualResult,
        reproductionSteps,
      ];
}

class FeedbackState extends Equatable {
  const FeedbackState({
    this.status = FeedbackStatus.initial,
    this.draft = const FeedbackDraft(),
    this.deviceInfo = DeviceInfoModel.empty,
    this.fieldErrors = const {},
    this.submittedBundle,
    this.errorMessage,
  });

  final FeedbackStatus status;
  final FeedbackDraft draft;
  final DeviceInfoModel deviceInfo;
  final Map<String, String> fieldErrors;
  final FeedbackBundle? submittedBundle;
  final String? errorMessage;

  FeedbackState copyWith({
    FeedbackStatus? status,
    FeedbackDraft? draft,
    DeviceInfoModel? deviceInfo,
    Map<String, String>? fieldErrors,
    FeedbackBundle? submittedBundle,
    bool clearSubmittedBundle = false,
    String? errorMessage,
  }) {
    return FeedbackState(
      status: status ?? this.status,
      draft: draft ?? this.draft,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      submittedBundle: clearSubmittedBundle
          ? null
          : (submittedBundle ?? this.submittedBundle),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        draft,
        deviceInfo,
        fieldErrors,
        submittedBundle,
        errorMessage,
      ];
}
