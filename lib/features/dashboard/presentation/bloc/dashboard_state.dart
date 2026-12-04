import 'package:equatable/equatable.dart';

import '../../../../models/feedback_bundle.dart';
import '../../../../models/feedback_model.dart';

enum DashboardStatus {
  initial,
  loading,
  loadingMore,
  loaded,
  empty,
  failure,
}

class DashboardState extends Equatable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.items = const [],
    this.stats = const DashboardStats(),
    this.selectedCategory,
    this.searchQuery = '',
    this.hasMore = false,
    this.errorMessage,
    this.actionMessage,
  });

  final DashboardStatus status;
  final List<FeedbackBundle> items;
  final DashboardStats stats;
  final FeedbackCategory? selectedCategory;
  final String searchQuery;
  final bool hasMore;
  final String? errorMessage;
  final String? actionMessage;

  DashboardState copyWith({
    DashboardStatus? status,
    List<FeedbackBundle>? items,
    DashboardStats? stats,
    FeedbackCategory? selectedCategory,
    bool clearSelectedCategory = false,
    String? searchQuery,
    bool? hasMore,
    String? errorMessage,
    String? actionMessage,
  }) {
    return DashboardState(
      status: status ?? this.status,
      items: items ?? this.items,
      stats: stats ?? this.stats,
      selectedCategory: clearSelectedCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      searchQuery: searchQuery ?? this.searchQuery,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage,
      actionMessage: actionMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        stats,
        selectedCategory,
        searchQuery,
        hasMore,
        errorMessage,
        actionMessage,
      ];
}
