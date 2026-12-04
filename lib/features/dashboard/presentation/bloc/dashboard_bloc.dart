import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../models/feedback_model.dart';
import '../../../feedback/domain/repositories/feedback_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

/// Manages dashboard statistics, lazy-loaded paginated feedback, search, and filters.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({required FeedbackRepository feedbackRepository})
      : _feedbackRepository = feedbackRepository,
        super(const DashboardState()) {
    on<DashboardLoaded>(_onLoaded);
    on<DashboardRefreshed>(_onRefreshed);
    on<DashboardLoadMoreRequested>(_onLoadMore);
    on<DashboardCategoryChanged>(_onCategoryChanged);
    on<DashboardSearchChanged>(_onSearchChanged);
    on<DashboardDeleteRequested>(_onDeleteRequested);
  }

  final FeedbackRepository _feedbackRepository;

  Future<void> _loadFirstPage(
    Emitter<DashboardState> emit, {
    required FeedbackCategory? category,
    required String searchQuery,
    bool showLoading = true,
    String? actionMessage,
  }) async {
    if (showLoading) {
      emit(state.copyWith(
        status: DashboardStatus.loading,
        selectedCategory: category,
        clearSelectedCategory: category == null,
        searchQuery: searchQuery,
      ));
    }

    try {
      final stats = await _feedbackRepository.getDashboardStats();
      final items = await _feedbackRepository.getPagedFeedback(
        categoryFilter: category,
        searchQuery: searchQuery,
        limit: AppConstants.dashboardPageSize,
        offset: 0,
      );

      emit(state.copyWith(
        status: items.isEmpty ? DashboardStatus.empty : DashboardStatus.loaded,
        items: items,
        stats: stats,
        selectedCategory: category,
        clearSelectedCategory: category == null,
        searchQuery: searchQuery,
        hasMore: items.length >= AppConstants.dashboardPageSize,
        actionMessage: actionMessage,
      ));
    } on DatabaseFailure catch (e) {
      emit(state.copyWith(
        status: DashboardStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: DashboardStatus.failure,
        errorMessage: 'Unable to load collected feedback.',
      ));
    }
  }

  Future<void> _onLoaded(
    DashboardLoaded event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadFirstPage(
      emit,
      category: state.selectedCategory,
      searchQuery: state.searchQuery,
    );
  }

  Future<void> _onRefreshed(
    DashboardRefreshed event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadFirstPage(
      emit,
      category: state.selectedCategory,
      searchQuery: state.searchQuery,
      showLoading: false,
    );
  }

  Future<void> _onLoadMore(
    DashboardLoadMoreRequested event,
    Emitter<DashboardState> emit,
  ) async {
    if (!state.hasMore || state.status == DashboardStatus.loadingMore) return;

    emit(state.copyWith(status: DashboardStatus.loadingMore));
    try {
      final nextBatch = await _feedbackRepository.getPagedFeedback(
        categoryFilter: state.selectedCategory,
        searchQuery: state.searchQuery,
        limit: AppConstants.dashboardPageSize,
        offset: state.items.length,
      );

      final combined = [...state.items, ...nextBatch];
      emit(state.copyWith(
        status: DashboardStatus.loaded,
        items: combined,
        hasMore: nextBatch.length >= AppConstants.dashboardPageSize,
      ));
    } on DatabaseFailure catch (e) {
      emit(state.copyWith(
        status: DashboardStatus.failure,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _onCategoryChanged(
    DashboardCategoryChanged event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadFirstPage(
      emit,
      category: event.category,
      searchQuery: state.searchQuery,
    );
  }

  Future<void> _onSearchChanged(
    DashboardSearchChanged event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadFirstPage(
      emit,
      category: state.selectedCategory,
      searchQuery: event.query,
    );
  }

  Future<void> _onDeleteRequested(
    DashboardDeleteRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await _feedbackRepository.deleteFeedback(event.feedbackId);
      await _loadFirstPage(
        emit,
        category: state.selectedCategory,
        searchQuery: state.searchQuery,
        showLoading: false,
        actionMessage: 'Feedback entry deleted.',
      );
    } on DatabaseFailure catch (e) {
      emit(state.copyWith(
        status: DashboardStatus.failure,
        errorMessage: e.message,
      ));
    }
  }
}
