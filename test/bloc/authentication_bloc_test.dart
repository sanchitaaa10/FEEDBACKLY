import 'package:bloc_test/bloc_test.dart';
import 'package:feedbackly/core/errors/failures.dart';
import 'package:feedbackly/features/authentication/domain/repositories/auth_repository.dart';
import 'package:feedbackly/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:feedbackly/features/authentication/presentation/bloc/auth_event.dart';
import 'package:feedbackly/features/authentication/presentation/bloc/auth_state.dart';
import 'package:feedbackly/models/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;

  const owner = AuthUser(
    uid: 'uid-1',
    email: 'owner@feedbackly.app',
    displayName: 'Owner',
  );

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.isFirebaseConfigured).thenReturn(true);
    when(() => repo.getBoundOwnerEmail()).thenAnswer((_) async => null);
  });

  group('AuthenticationBloc', () {
    blocTest<AuthenticationBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] when sign-in succeeds',
      build: () {
        when(() => repo.signInWithGoogleAndVerifyOwner())
            .thenAnswer((_) async => owner);
        when(() => repo.getBoundOwnerEmail())
            .thenAnswer((_) async => owner.email);
        return AuthenticationBloc(authRepository: repo);
      },
      act: (bloc) => bloc.add(const AuthSignInRequested()),
      expect: () => const [
        AuthLoading(),
        AuthAuthenticated(user: owner, boundOwnerEmail: 'owner@feedbackly.app'),
      ],
    );

    blocTest<AuthenticationBloc, AuthState>(
      'emits [AuthLoading, AuthUnauthenticated] when user cancels sign-in',
      build: () {
        when(() => repo.signInWithGoogleAndVerifyOwner()).thenThrow(
          const AuthFailure('Google Sign-In was cancelled.', code: 'cancelled'),
        );
        return AuthenticationBloc(authRepository: repo);
      },
      act: (bloc) => bloc.add(const AuthSignInRequested()),
      expect: () => const [
        AuthLoading(),
        AuthUnauthenticated(
          boundOwnerEmail: null,
          isFirebaseConfigured: true,
          infoMessage: 'Google Sign-In was cancelled.',
        ),
      ],
    );

    blocTest<AuthenticationBloc, AuthState>(
      'emits [AuthLoading, AuthFailureState(isOwnerMismatch: true)] on mismatch',
      build: () {
        when(() => repo.signInWithGoogleAndVerifyOwner()).thenThrow(
          const OwnerMismatchFailure('Bound to another owner'),
        );
        when(() => repo.getBoundOwnerEmail())
            .thenAnswer((_) async => owner.email);
        return AuthenticationBloc(authRepository: repo);
      },
      act: (bloc) => bloc.add(const AuthSignInRequested()),
      expect: () => const [
        AuthLoading(),
        AuthFailureState(
          message: 'Bound to another owner',
          isOwnerMismatch: true,
          boundOwnerEmail: 'owner@feedbackly.app',
          isFirebaseConfigured: true,
        ),
      ],
    );

    blocTest<AuthenticationBloc, AuthState>(
      'emits [AuthLoading, AuthUnauthenticated] on owner reset',
      build: () {
        when(() => repo.resetOwnerBindingAndSignOut())
            .thenAnswer((_) async {});
        return AuthenticationBloc(authRepository: repo);
      },
      act: (bloc) => bloc.add(const AuthOwnerResetRequested()),
      expect: () => [
        const AuthLoading(),
        isA<AuthUnauthenticated>()
            .having((s) => s.boundOwnerEmail, 'boundOwnerEmail', isNull),
      ],
    );
  });
}
