import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../../core/services/csv_export_service.dart';
import '../../../../core/services/owner_binding_service.dart';
import '../../../feedback/domain/repositories/feedback_repository.dart';
import 'export_event.dart';
import 'export_state.dart';

/// Orchestrates biometric verification, SQLite aggregation, CSV export, and sharing.
class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc({
    required FeedbackRepository feedbackRepository,
    required BiometricService biometricService,
    required CsvExportService csvExportService,
    required OwnerBindingService ownerBindingService,
  })  : _feedbackRepository = feedbackRepository,
        _biometricService = biometricService,
        _csvExportService = csvExportService,
        _ownerBindingService = ownerBindingService,
        super(const ExportState()) {
    on<ExportScreenLoaded>(_onLoaded);
    on<ExportCsvRequested>(_onCsvRequested);
    on<ExportShareRequested>(_onShareRequested);
  }

  final FeedbackRepository _feedbackRepository;
  final BiometricService _biometricService;
  final CsvExportService _csvExportService;
  final OwnerBindingService _ownerBindingService;

  Future<void> _onLoaded(
    ExportScreenLoaded event,
    Emitter<ExportState> emit,
  ) async {
    emit(state.copyWith(status: ExportStatus.loading));
    try {
      final total = await _feedbackRepository.getTotalCount();
      final lastExportDate = await _ownerBindingService.getLastExportDate();
      final bioAvailable = await _biometricService.isAuthenticationAvailable();

      emit(state.copyWith(
        status: ExportStatus.ready,
        totalRecords: total,
        lastExportDate: lastExportDate,
        biometricAvailable: bioAvailable,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: ExportStatus.failure,
        errorMessage: 'Unable to load export summary.',
      ));
    }
  }

  Future<void> _onCsvRequested(
    ExportCsvRequested event,
    Emitter<ExportState> emit,
  ) async {
    if (state.totalRecords == 0) {
      final count = await _feedbackRepository.getTotalCount();
      if (count == 0) {
        emit(state.copyWith(
          status: ExportStatus.failure,
          totalRecords: 0,
          errorMessage: 'There are no feedback records to export yet.',
        ));
        return;
      }
    }

    emit(state.copyWith(status: ExportStatus.authenticating));
    final authResult = await _biometricService.authenticateForExport(
      reason: 'Authenticate with biometrics or device lock to export FEEDBACKLY CSV.',
    );

    if (!authResult.isAuthenticated) {
      final status = switch (authResult.outcome) {
        BiometricOutcome.cancelled => ExportStatus.authCancelled,
        BiometricOutcome.unavailable => ExportStatus.authUnavailable,
        _ => ExportStatus.failure,
      };
      emit(state.copyWith(
        status: status,
        errorMessage: authResult.message ??
            'Authentication is required before exporting CSV data.',
      ));
      return;
    }

    emit(state.copyWith(status: ExportStatus.generating));
    try {
      final records = await _feedbackRepository.getAllFeedbackForExport();
      final result = await _csvExportService.exportToCsv(
        records: records,
        deviceOwner: event.deviceOwner,
      );

      await _ownerBindingService.saveLastExportMetadata(
        timestamp: result.exportedAt,
        filePath: result.filePath,
      );

      emit(state.copyWith(
        status: ExportStatus.success,
        totalRecords: records.length,
        lastExportDate: result.exportedAt,
        lastExportResult: result,
      ));
    } on ExportFailure catch (e) {
      emit(state.copyWith(
        status: ExportStatus.failure,
        errorMessage: e.message,
      ));
    } on DatabaseFailure catch (e) {
      emit(state.copyWith(
        status: ExportStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: ExportStatus.failure,
        errorMessage: 'CSV export failed unexpectedly. Please retry.',
      ));
    }
  }

  Future<void> _onShareRequested(
    ExportShareRequested event,
    Emitter<ExportState> emit,
  ) async {
    final result = state.lastExportResult;
    if (result == null) {
      emit(state.copyWith(
        status: ExportStatus.failure,
        errorMessage: 'Generate a CSV export before sharing.',
      ));
      return;
    }

    try {
      await _csvExportService.shareCsvFile(result.filePath);
    } on ExportFailure catch (e) {
      emit(state.copyWith(
        status: ExportStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: ExportStatus.failure,
        errorMessage: 'Could not open system share sheet for the CSV file.',
      ));
    }
  }
}
