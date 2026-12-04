import 'package:equatable/equatable.dart';

import '../../../../models/auth_user.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.user,
    this.boundOwnerEmail,
  });

  final AuthUser user;
  final String? boundOwnerEmail;

  @override
  List<Object?> get props => [user, boundOwnerEmail];
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({
    this.boundOwnerEmail,
    this.isFirebaseConfigured = true,
    this.infoMessage,
  });

  final String? boundOwnerEmail;
  final bool isFirebaseConfigured;
  final String? infoMessage;

  @override
  List<Object?> get props => [boundOwnerEmail, isFirebaseConfigured, infoMessage];
}

final class AuthFailureState extends AuthState {
  const AuthFailureState({
    required this.message,
    this.isOwnerMismatch = false,
    this.boundOwnerEmail,
    this.isFirebaseConfigured = true,
  });

  final String message;
  final bool isOwnerMismatch;
  final String? boundOwnerEmail;
  final bool isFirebaseConfigured;

  @override
  List<Object?> get props => [
        message,
        isOwnerMismatch,
        boundOwnerEmail,
        isFirebaseConfigured,
      ];
}
