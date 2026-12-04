import 'package:bloc_test/bloc_test.dart';
import 'package:feedbackly/core/services/biometric_service.dart';
import 'package:feedbackly/core/services/csv_export_service.dart';
import 'package:feedbackly/core/services/owner_binding_service.dart';
import 'package:feedbackly/features/export/presentation/bloc/export_bloc.dart';
import 'package:feedbackly/features/export/presentation/bloc/export_event.dart';
import 'package:feedbackly/features/export/presentation/bloc/export_state.dart';
import 'package:feedbackly/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:feedbackly/models/feedback_bundle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFeedbackRepository extends Mock implements FeedbackRepository {}

class MockBiometricService extends Mock implements BiometricService {}

class MockCsvExportService extends Mock implements CsvExportService {}

class MockOwnerBindingService extends Mock implements OwnerBindingService {}

void main() {
  late MockFeedbackRepository feedbackRepo;
  late MockBiometricService biometricService;
  late MockCsvExportService csvExportService;
  late MockOwnerBindingService ownerBindingService;

  final exportResult = ExportResult(
    filePath: '/tmp/feedback_export_20261204_120000.csv',
    fileName: 'feedback_export_20261204_120000.csv',
    recordCount: 2,
    exportedAt: DateTime.utc(2026, 12, 4, 12, 0),
    locationDescription: 'Downloads',
  );

  setUp(() {
    feedbackRepo = MockFeedbackRepository();
    biometricService = MockBiometricService();
    csvExportService = MockCsvExportService();
    ownerBindingService = MockOwnerBindingService();

    when(() => feedbackRepo.getTotalCount()).thenAnswer((_) async => 2);
    when(() => ownerBindingService.getLastExportDate())
        .thenAnswer((_) async => null);
    when(() => biometricService.isAuthenticationAvailable())
        .thenAnswer((_) async => true);
    when(
      () => ownerBindingService.saveLastExportMetadata(
        timestamp: any(named: 'timestamp'),
        filePath: any(named: 'filePath'),
      ),
    ).thenAnswer((_) async {});
  });

  group('ExportBloc', () {
    blocTest<ExportBloc, ExportState>(
      'generates CSV only after biometric authentication succeeds',
      build: () {
        when(
          () => biometricService.authenticateForExport(
            reason: any(named: 'reason'),
          ),
        ).thenAnswer(
          (_) async => const BiometricAuthResult(
            outcome: BiometricOutcome.authenticated,
          ),
        );
        when(() => feedbackRepo.getAllFeedbackForExport())
            .thenAnswer((_) async => const []);
        when(
          () => csvExportService.exportToCsv(
            records: any(named: 'records'),
            deviceOwner: any(named: 'deviceOwner'),
          ),
        ).thenAnswer((_) async => exportResult);

        return ExportBloc(
          feedbackRepository: feedbackRepo,
          biometricService: biometricService,
          csvExportService: csvExportService,
          ownerBindingService: ownerBindingService,
        );
      },
      seed: () => const ExportState(
        status: ExportStatus.ready,
        totalRecords: 2,
        biometricAvailable: true,
      ),
      act: (bloc) =>
          bloc.add(const ExportCsvRequested(deviceOwner: 'owner@example.com')),
      expect: () => [
        const ExportState(
          status: ExportStatus.authenticating,
          totalRecords: 2,
          biometricAvailable: true,
        ),
        const ExportState(
          status: ExportStatus.generating,
          totalRecords: 2,
          biometricAvailable: true,
        ),
        ExportState(
          status: ExportStatus.success,
          totalRecords: 0,
          lastExportDate: exportResult.exportedAt,
          lastExportResult: exportResult,
          biometricAvailable: true,
        ),
      ],
    );

    blocTest<ExportBloc, ExportState>(
      'does NOT generate CSV when biometric authentication is cancelled',
      build: () {
        when(
          () => biometricService.authenticateForExport(
            reason: any(named: 'reason'),
          ),
        ).thenAnswer(
          (_) async => const BiometricAuthResult(
            outcome: BiometricOutcome.cancelled,
            message: 'Cancelled by user',
          ),
        );

        return ExportBloc(
          feedbackRepository: feedbackRepo,
          biometricService: biometricService,
          csvExportService: csvExportService,
          ownerBindingService: ownerBindingService,
        );
      },
      seed: () => const ExportState(
        status: ExportStatus.ready,
        totalRecords: 2,
        biometricAvailable: true,
      ),
      act: (bloc) =>
          bloc.add(const ExportCsvRequested(deviceOwner: 'owner@example.com')),
      expect: () => [
        const ExportState(
          status: ExportStatus.authenticating,
          totalRecords: 2,
          biometricAvailable: true,
        ),
        const ExportState(
          status: ExportStatus.authCancelled,
          totalRecords: 2,
          biometricAvailable: true,
          errorMessage: 'Cancelled by user',
        ),
      ],
      verify: (_) {
        verifyNever(
          () => csvExportService.exportToCsv(
            records: any(named: 'records'),
            deviceOwner: any(named: 'deviceOwner'),
          ),
        );
      },
    );
  });
}
