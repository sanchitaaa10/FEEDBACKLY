import 'package:equatable/equatable.dart';

/// Base failure type returned across repository and service boundaries.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

final class OwnerMismatchFailure extends Failure {
  const OwnerMismatchFailure(super.message, {super.code});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.code});
}

final class MediaFailure extends Failure {
  const MediaFailure(super.message, {super.code});
}

final class BiometricFailure extends Failure {
  const BiometricFailure(super.message, {super.code});
}

final class ExportFailure extends Failure {
  const ExportFailure(super.message, {super.code});
}
