import 'package:bloc_test/bloc_test.dart';
import 'package:feedbackly/features/user_details/domain/repositories/user_repository.dart';
import 'package:feedbackly/features/user_details/presentation/bloc/user_details_bloc.dart';
import 'package:feedbackly/features/user_details/presentation/bloc/user_details_event.dart';
import 'package:feedbackly/features/user_details/presentation/bloc/user_details_state.dart';
import 'package:feedbackly/models/auth_user.dart';
import 'package:feedbackly/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

class FakeUserModel extends Fake implements UserModel {}

void main() {
  late MockUserRepository repo;

  setUpAll(() {
    registerFallbackValue(FakeUserModel());
  });

  setUp(() {
    repo = MockUserRepository();
  });

  const authUser = AuthUser(
    uid: 'uid-1',
    email: 'sanchita@example.com',
    displayName: 'Sanchita',
  );

  final savedUser = UserModel(
    id: 1,
    googleUid: 'uid-1',
    name: 'Sanchita',
    email: 'sanchita@example.com',
    phone: '+1 555 010 9999',
    createdAt: DateTime.utc(2026, 12, 4),
    updatedAt: DateTime.utc(2026, 12, 4),
  );

  group('UserDetailsBloc', () {
    blocTest<UserDetailsBloc, UserDetailsState>(
      'prefills name and email from Google Auth when no local profile exists',
      build: () {
        when(() => repo.getByGoogleUid('uid-1')).thenAnswer((_) async => null);
        return UserDetailsBloc(userRepository: repo);
      },
      act: (bloc) => bloc.add(const UserDetailsLoaded(authUser)),
      expect: () => [
        const UserDetailsState(status: UserDetailsStatus.loading),
        const UserDetailsState(
          status: UserDetailsStatus.ready,
          prefilledName: 'Sanchita',
          prefilledEmail: 'sanchita@example.com',
        ),
      ],
    );

    blocTest<UserDetailsBloc, UserDetailsState>(
      'emits validationError when required fields are invalid',
      build: () => UserDetailsBloc(userRepository: repo),
      act: (bloc) => bloc.add(
        const UserDetailsSubmitted(
          googleUid: 'uid-1',
          name: '',
          email: 'bad-email',
          phone: '12',
        ),
      ),
      expect: () => [
        isA<UserDetailsState>()
            .having((s) => s.status, 'status', UserDetailsStatus.validationError)
            .having((s) => s.fieldErrors.keys, 'keys',
                containsAll(['name', 'email', 'phone'])),
      ],
    );

    blocTest<UserDetailsBloc, UserDetailsState>(
      'saves valid user profile and emits saved state',
      build: () {
        when(() => repo.saveUserDetails(any()))
            .thenAnswer((_) async => savedUser);
        return UserDetailsBloc(userRepository: repo);
      },
      act: (bloc) => bloc.add(
        const UserDetailsSubmitted(
          googleUid: 'uid-1',
          name: 'Sanchita',
          email: 'sanchita@example.com',
          phone: '+1 555 010 9999',
        ),
      ),
      expect: () => [
        const UserDetailsState(status: UserDetailsStatus.saving),
        UserDetailsState(
          status: UserDetailsStatus.saved,
          user: savedUser,
          prefilledName: savedUser.name,
          prefilledEmail: savedUser.email,
        ),
      ],
    );
  });
}
