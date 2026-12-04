import 'package:equatable/equatable.dart';

import '../../../../models/feedback_model.dart';
import '../../../../models/media_model.dart';
import '../../../../models/user_model.dart';

sealed class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => [];
}

final class FeedbackInitialized extends FeedbackEvent {
  const FeedbackInitialized();
}

final class FeedbackDraftUpdated extends FeedbackEvent {
  const FeedbackDraftUpdated({
    this.category,
    this.title,
    this.description,
    this.severity,
    this.reproducibility,
    this.expectedResult,
    this.actualResult,
    this.reproductionSteps,
  });

  final FeedbackCategory? category;
  final String? title;
  final String? description;
  final FeedbackSeverity? severity;
  final Reproducibility? reproducibility;
  final String? expectedResult;
  final String? actualResult;
  final String? reproductionSteps;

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

final class FeedbackValidatedForMedia extends FeedbackEvent {
  const FeedbackValidatedForMedia();
}

final class FeedbackSubmitted extends FeedbackEvent {
  const FeedbackSubmitted({
    required this.user,
    required this.attachments,
  });

  final UserModel user;
  final List<MediaModel> attachments;

  @override
  List<Object?> get props => [user, attachments];
}

final class FeedbackResetRequested extends FeedbackEvent {
  const FeedbackResetRequested();
}
