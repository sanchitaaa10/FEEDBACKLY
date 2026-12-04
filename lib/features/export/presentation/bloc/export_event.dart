import 'package:equatable/equatable.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

final class ExportScreenLoaded extends ExportEvent {
  const ExportScreenLoaded();
}

final class ExportCsvRequested extends ExportEvent {
  const ExportCsvRequested({required this.deviceOwner});

  final String deviceOwner;

  @override
  List<Object?> get props => [deviceOwner];
}

final class ExportShareRequested extends ExportEvent {
  const ExportShareRequested();
}
