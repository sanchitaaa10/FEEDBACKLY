import 'package:bloc_test/bloc_test.dart';
import 'package:feedbackly/core/services/device_info_service.dart';
import 'package:feedbackly/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:feedbackly/features/feedback/presentation/bloc/feedback_bloc.dart';
import 'package:feedbackly/features/feedback/presentation/bloc/feedback_event.dart';
import 'package:feedbackly/features/feedback/presentation/bloc/feedback_state.dart';
import 'package:feedbackly/models/feedback_bundle.dart';
import 'package:feedbackly/models/feedback_model.dart';
import 'package:feedbackly/models/media_model.dart';
import 'package:feedbackly/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFeedbackRepository extends Mock implements FeedbackRepository {}

class MockDeviceInfoService extends Mock implements DeviceInfoService {}

class FakeFeedbackModel extends Fake implements FeedbackModel {}

void main() {
  late MockFeedbackRepository feedbackRepo;
  late MockDeviceInfoService deviceInfoService;

  const deviceInfo = DeviceInfoModel(
    deviceModel: 'Pixel 9 Pro',
    operatingSystem: 'Android',
    osVersion: '15',
    appVersion: '1.0.0+1',
  );

  final user = UserModel(
    id: 1,
    googleUid: 'uid-1',
    name: 'Alex',
    email: 'alex@example.com',
    phone: '+1 555 123 4567',
    createdAt: DateTime.utc(2026, 12, 4),
    updatedAt: DateTime.utc(2026, 12, 4),
  );

  setUpAll(() {
    registerFallbackValue(FakeFeedbackModel());
    registerFallbackValue(<MediaModel>[]);
  });

  setUp(() {
    feedbackRepo = MockFeedbackRepository();
    deviceInfoService = MockDeviceInfoService();
    when(() => deviceInfoService.getDeviceInfo())
        .thenAnswer((_) async => deviceInfo);
  });

  group('FeedbackBloc', () {
    blocTest<FeedbackBloc, FeedbackState>(
      'captures device info on FeedbackInitialized',
      build: () => FeedbackBloc(
        feedbackRepository: feedbackRepo,
        deviceInfoService: deviceInfoService,
      ),
      act: (bloc) => bloc.add(const FeedbackInitialized()),
      expect: () => [
        const FeedbackState(status: FeedbackStatus.loadingDeviceInfo),
        const FeedbackState(
          status: FeedbackStatus.editing,
          deviceInfo: deviceInfo,
        ),
      ],
    );

    blocTest<FeedbackBloc, FeedbackState>(
      'emits validationError when title or description is too short',
      build: () => FeedbackBloc(
        feedbackRepository: feedbackRepo,
        deviceInfoService: deviceInfoService,
      ),
      act: (bloc) => bloc
        ..add(const FeedbackDraftUpdated(title: 'Hi', description: 'Short'))
        ..add(const FeedbackValidatedForMedia()),
      expect: () => [
        isA<FeedbackState>().having((s) => s.status, 'status', FeedbackStatus.editing),
        isA<FeedbackState>()
            .having((s) => s.status, 'status', FeedbackStatus.validationError)
            .having((s) => s.fieldErrors.keys, 'errors',
                containsAll(['title', 'description'])),
      ],
    );

    blocTest<FeedbackBloc, FeedbackState>(
      'submits valid draft and transitions to submitted',
      build: () {
        final bundle = FeedbackBundle(
          user: user,
          media: const [],
          feedback: FeedbackModel(
            id: 42,
            feedbackUid: 'FB-424242',
            userId: 1,
            title: 'Button unresponsive on checkout',
            category: FeedbackCategory.bugReport,
            description:
                'Tapping submit on checkout fails silently without feedback.',
            severity: FeedbackSeverity.high,
            reproducibility: Reproducibility.always,
            deviceModel: deviceInfo.deviceModel,
            operatingSystem: deviceInfo.operatingSystem,
            osVersion: deviceInfo.osVersion,
            appVersion: deviceInfo.appVersion,
            createdAt: DateTime.utc(2026, 12, 4),
            updatedAt: DateTime.utc(2026, 12, 4),
          ),
        );
        when(
          () => feedbackRepo.submitFeedback(
            feedback: any(named: 'feedback'),
            attachments: any(named: 'attachments'),
          ),
        ).thenAnswer((_) async => bundle);

        return FeedbackBloc(
          feedbackRepository: feedbackRepo,
          deviceInfoService: deviceInfoService,
        );
      },
      act: (bloc) => bloc
        ..add(const FeedbackInitialized())
        ..add(
          const FeedbackDraftUpdated(
            title: 'Button unresponsive on checkout',
            description:
                'Tapping submit on checkout fails silently without feedback.',
            severity: FeedbackSeverity.high,
          ),
        )
        ..add(FeedbackSubmitted(user: user, attachments: const [])),
      expect: () => [
        const FeedbackState(status: FeedbackStatus.loadingDeviceInfo),
        const FeedbackState(
          status: FeedbackStatus.editing,
          deviceInfo: deviceInfo,
        ),
        isA<FeedbackState>()
            .having((s) => s.status, 'status', FeedbackStatus.editing)
            .having((s) => s.draft.severity, 'severity', FeedbackSeverity.high),
        isA<FeedbackState>()
            .having((s) => s.status, 'status', FeedbackStatus.submitting),
        isA<FeedbackState>()
            .having((s) => s.status, 'status', FeedbackStatus.submitted)
            .having(
              (s) => s.submittedBundle?.feedback.feedbackUid,
              'uid',
              'FB-424242',
            ),
      ],
    );
  });
}
