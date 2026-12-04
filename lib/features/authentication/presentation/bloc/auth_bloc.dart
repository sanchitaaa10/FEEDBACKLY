import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Manages Firebase Google Sign-In and device-owner account binding.
class AuthenticationBloc extends Bloc<AuthEvent, AuthState> {
  AuthenticationBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
    on<AuthOwnerResetRequested>(_onOwnerResetRequested);
  }

  final AuthRepository _authRepository;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final boundEmail = await _authRepository.getBoundOwnerEmail();
    final currentUser = _authRepository.getCurrentUser();

    if (currentUser != null) {
      emit(AuthAuthenticated(
        user: currentUser,
        boundOwnerEmail: boundEmail ?? currentUser.email,
      ));
    } else {
      emit(AuthUnauthenticated(
        boundOwnerEmail: boundEmail,
        isFirebaseConfigured: _authRepository.isFirebaseConfigured,
      ));
    }
  }

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.signInWithGoogleAndVerifyOwner();
      final boundEmail = await _authRepository.getBoundOwnerEmail();
      emit(AuthAuthenticated(
        user: user,
        boundOwnerEmail: boundEmail ?? user.email,
      ));
    } on OwnerMismatchFailure catch (e) {
      final boundEmail = await _authRepository.getBoundOwnerEmail();
      emit(AuthFailureState(
        message: e.message,
        isOwnerMismatch: true,
        boundOwnerEmail: boundEmail,
        isFirebaseConfigured: _authRepository.isFirebaseConfigured,
      ));
    } on AuthFailure catch (e) {
      final boundEmail = await _authRepository.getBoundOwnerEmail();
      if (e.code == 'cancelled') {
        emit(AuthUnauthenticated(
          boundOwnerEmail: boundEmail,
          isFirebaseConfigured: _authRepository.isFirebaseConfigured,
          infoMessage: e.message,
        ));
      } else {
        emit(AuthFailureState(
          message: e.message,
          boundOwnerEmail: boundEmail,
          isFirebaseConfigured: _authRepository.isFirebaseConfigured,
        ));
      }
    } catch (_) {
      final boundEmail = await _authRepository.getBoundOwnerEmail();
      emit(AuthFailureState(
        message: 'Unexpected error during Google Sign-In. Please retry.',
        boundOwnerEmail: boundEmail,
        isFirebaseConfigured: _authRepository.isFirebaseConfigured,
      ));
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await _authRepository.signOut();
    final boundEmail = await _authRepository.getBoundOwnerEmail();
    emit(AuthUnauthenticated(
      boundOwnerEmail: boundEmail,
      isFirebaseConfigured: _authRepository.isFirebaseConfigured,
    ));
  }

  Future<void> _onOwnerResetRequested(
    AuthOwnerResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await _authRepository.resetOwnerBindingAndSignOut();
    emit(AuthUnauthenticated(
      boundOwnerEmail: null,
      isFirebaseConfigured: _authRepository.isFirebaseConfigured,
      infoMessage: 'Device owner binding has been reset. You may now sign in with a new Google account.',
    ));
  }
}
