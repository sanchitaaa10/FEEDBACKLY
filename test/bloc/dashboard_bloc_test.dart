import 'package:bloc_test/bloc_test.dart';
import 'package:feedbackly/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:feedbackly/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:feedbackly/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:feedbackly/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:feedbackly/models/feedback_bundle.dart';
import 'package:feedbackly/models/feedback_model.dart';
import 'package:feedbackly/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFeedbackRepository extends Mock implements FeedbackRepository {}

void main() {
  late MockFeedbackRepository repo;

  final now = DateTime.utc(2026, 12, 4);
  final sampleBundle = FeedbackBundle(
    user: UserModel(
      id: 1,
      googleUid: 'uid-1',
      name: 'Alex',
      email: 'alex@example.com',
      phone: '+1 555 123 4567',
      createdAt: now,
      updatedAt: now,
    ),
    feedback: FeedbackModel(
      id: 10,
      feedbackUid: 'FB-111222',
      userId: 1,
      title: 'Layout overflow on profile card',
      category: FeedbackCategory.uiUxIssue,
      description: 'Long email causes horizontal overflow on small screens.',
      severity: FeedbackSeverity.medium,
      reproducibility: Reproducibility.always,
      deviceModel: 'iPhone 15',
      operatingSystem: 'iOS',
      osVersion: '18.0',
      appVersion: '1.0.0',
      createdAt: now,
      updatedAt: now,
    ),
    media: const [],
  );

  setUp(() {
    repo = MockFeedbackRepository();
  });

  group('DashboardBloc', () {
    blocTest<DashboardBloc, DashboardState>(
      'loads stats and feedback list on DashboardLoaded',
      build: () {
        when(() => repo.getDashboardStats()).thenAnswer(
          (_) async => const DashboardStats(
            totalCount: 1,
            bugReportCount: 0,
            featureRequestCount: 0,
            criticalCount: 0,
          ),
        );
        when(
          () => repo.getPagedFeedback(
            categoryFilter: any(named: 'categoryFilter'),
            searchQuery: any(named: 'searchQuery'),
            limit: any(named: 'limit'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => [sampleBundle]);

        return DashboardBloc(feedbackRepository: repo);
      },
      act: (bloc) => bloc.add(const DashboardLoaded()),
      expect: () => [
        const DashboardState(status: DashboardStatus.loading),
        DashboardState(
          status: DashboardStatus.loaded,
          items: [sampleBundle],
          stats: const DashboardStats(totalCount: 1),
          hasMore: false,
        ),
      ],
    );

    blocTest<DashboardBloc, DashboardState>(
      'deletes feedback item and refreshes remaining list',
      build: () {
        when(() => repo.deleteFeedback(10)).thenAnswer((_) async {});
        when(() => repo.getDashboardStats())
            .thenAnswer((_) async => const DashboardStats());
        when(
          () => repo.getPagedFeedback(
            categoryFilter: any(named: 'categoryFilter'),
            searchQuery: any(named: 'searchQuery'),
            limit: any(named: 'limit'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => const []);
        return DashboardBloc(feedbackRepository: repo);
      },
      act: (bloc) => bloc.add(const DashboardDeleteRequested(10)),
      expect: () => [
        const DashboardState(
          status: DashboardStatus.empty,
          items: [],
          stats: DashboardStats(),
          actionMessage: 'Feedback entry deleted.',
        ),
      ],
    );
  });
}
