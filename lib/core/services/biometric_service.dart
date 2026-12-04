import 'package:equatable/equatable.dart';
import 'package:local_auth/local_auth.dart';

import '../utils/app_logger.dart';

enum BiometricOutcome {
  authenticated,
  cancelled,
  unavailable,
  failed,
}

class BiometricAuthResult extends Equatable {
  const BiometricAuthResult({
    required this.outcome,
    this.message,
  });

  final BiometricOutcome outcome;
  final String? message;

  bool get isAuthenticated => outcome == BiometricOutcome.authenticated;

  @override
  List<Object?> get props => [outcome, message];
}

/// Hardware-backed biometric & device credential authentication service.
abstract class BiometricService {
  Future<bool> isAuthenticationAvailable();
  Future<List<BiometricType>> getEnrolledBiometrics();
  Future<BiometricAuthResult> authenticateForExport({
    String reason = 'Verify your identity to export collected feedback.',
  });
}

class LocalAuthBiometricService implements BiometricService {
  LocalAuthBiometricService({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  @override
  Future<bool> isAuthenticationAvailable() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported || canCheck;
    } catch (e) {
      AppLogger.error('BiometricService', 'Support check failed', e);
      return false;
    }
  }

  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      AppLogger.error('BiometricService', 'Failed listing biometrics', e);
      return const [];
    }
  }

  @override
  Future<BiometricAuthResult> authenticateForExport({
    String reason = 'Verify your identity to export collected feedback.',
  }) async {
    try {
      final available = await isAuthenticationAvailable();
      if (!available) {
        return const BiometricAuthResult(
          outcome: BiometricOutcome.unavailable,
          message:
              'No biometric sensor or device lock credential is configured on this device.',
        );
      }

      final success = await _localAuth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );

      if (success) {
        return const BiometricAuthResult(
          outcome: BiometricOutcome.authenticated,
        );
      }

      return const BiometricAuthResult(
        outcome: BiometricOutcome.cancelled,
        message: 'Authentication was cancelled. CSV export was not generated.',
      );
    } on LocalAuthException catch (e) {
      AppLogger.error('BiometricService', 'LocalAuthException', e.code.name);
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout =>
          const BiometricAuthResult(
            outcome: BiometricOutcome.cancelled,
            message: 'Authentication cancelled before completion. Retry when ready.',
          ),
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.noBiometricsEnrolled =>
          BiometricAuthResult(
            outcome: BiometricOutcome.unavailable,
            message: e.description ??
                'Device security credentials or biometrics are not set up.',
          ),
        _ => BiometricAuthResult(
            outcome: BiometricOutcome.failed,
            message: e.description ??
                'Biometric verification failed (${e.code.name}). Please retry.',
          ),
      };
    } catch (e) {
      AppLogger.error('BiometricService', 'Unexpected biometric error', e);
      return const BiometricAuthResult(
        outcome: BiometricOutcome.failed,
        message: 'Unable to complete device authentication. Please try again.',
      );
    }
  }
}
