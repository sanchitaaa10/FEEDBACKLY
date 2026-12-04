import 'package:equatable/equatable.dart';

import '../../../../models/feedback_model.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

final class DashboardLoaded extends DashboardEvent {
  const DashboardLoaded();
}

final class DashboardRefreshed extends DashboardEvent {
  const DashboardRefreshed();
}

final class DashboardLoadMoreRequested extends DashboardEvent {
  const DashboardLoadMoreRequested();
}

final class DashboardCategoryChanged extends DashboardEvent {
  const DashboardCategoryChanged(this.category);

  final FeedbackCategory? category;

  @override
  List<Object?> get props => [category];
}

final class DashboardSearchChanged extends DashboardEvent {
  const DashboardSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class DashboardDeleteRequested extends DashboardEvent {
  const DashboardDeleteRequested(this.feedbackId);

  final int feedbackId;

  @override
  List<Object?> get props => [feedbackId];
}
