import 'package:equatable/equatable.dart';

import '../../../../models/feedback_bundle.dart';

enum ExportStatus {
  initial,
  loading,
  ready,
  authenticating,
  generating,
  success,
  authCancelled,
  authUnavailable,
  failure,
}

class ExportState extends Equatable {
  const ExportState({
    this.status = ExportStatus.initial,
    this.totalRecords = 0,
    this.lastExportDate,
    this.lastExportResult,
    this.biometricAvailable = false,
    this.errorMessage,
  });

  final ExportStatus status;
  final int totalRecords;
  final DateTime? lastExportDate;
  final ExportResult? lastExportResult;
  final bool biometricAvailable;
  final String? errorMessage;

  ExportState copyWith({
    ExportStatus? status,
    int? totalRecords,
    DateTime? lastExportDate,
    ExportResult? lastExportResult,
    bool? biometricAvailable,
    String? errorMessage,
  }) {
    return ExportState(
      status: status ?? this.status,
      totalRecords: totalRecords ?? this.totalRecords,
      lastExportDate: lastExportDate ?? this.lastExportDate,
      lastExportResult: lastExportResult ?? this.lastExportResult,
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        totalRecords,
        lastExportDate,
        lastExportResult,
        biometricAvailable,
        errorMessage,
      ];
}
