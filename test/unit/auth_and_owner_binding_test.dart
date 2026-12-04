import 'package:feedbackly/core/errors/failures.dart';
import 'package:feedbackly/core/services/auth_service.dart';
import 'package:feedbackly/core/services/owner_binding_service.dart';
import 'package:feedbackly/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:feedbackly/models/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthService extends Mock implements AuthService {}

class InMemoryOwnerBindingService extends OwnerBindingService {
  String? _uid;
  String? _email;
  DateTime? _lastExport;
  String? _lastExportPath;

  @override
  Future<String?> getBoundOwnerUid() async => _uid;

  @override
  Future<String?> getBoundOwnerEmail() async => _email;

  @override
  Future<bool> verifyOrBindOwner({
    required String uid,
    required String email,
  }) async {
    if (_uid == null) {
      _uid = uid;
      _email = email;
      return true;
    }
    return _uid == uid;
  }

  @override
  Future<void> resetOwnerBinding() async {
    _uid = null;
    _email = null;
  }

  @override
  Future<DateTime?> getLastExportDate() async => _lastExport;

  @override
  Future<String?> getLastExportPath() async => _lastExportPath;

  @override
  Future<void> saveLastExportMetadata({
    required DateTime timestamp,
    required String filePath,
  }) async {
    _lastExport = timestamp;
    _lastExportPath = filePath;
  }
}

void main() {
  late MockAuthService mockAuthService;
  late InMemoryOwnerBindingService ownerBinding;
  late AuthRepositoryImpl repository;

  const ownerA = AuthUser(
    uid: 'owner-a',
    email: 'owner.a@example.com',
    displayName: 'Owner A',
  );
  const intruderB = AuthUser(
    uid: 'user-b',
    email: 'user.b@example.com',
    displayName: 'User B',
  );

  setUp(() {
    mockAuthService = MockAuthService();
    ownerBinding = InMemoryOwnerBindingService();
    repository = AuthRepositoryImpl(
      authService: mockAuthService,
      ownerBindingService: ownerBinding,
    );
    when(() => mockAuthService.signOut()).thenAnswer((_) async {});
  });

  test('binds first signed-in owner and rejects unrelated account until reset', () async {
    when(() => mockAuthService.signInWithGoogle())
        .thenAnswer((_) async => ownerA);

    final first = await repository.signInWithGoogleAndVerifyOwner();
    expect(first, ownerA);
    expect(await repository.getBoundOwnerEmail(), 'owner.a@example.com');

    // Second sign-in with different account must be rejected.
    when(() => mockAuthService.signInWithGoogle())
        .thenAnswer((_) async => intruderB);

    await expectLater(
      repository.signInWithGoogleAndVerifyOwner(),
      throwsA(isA<OwnerMismatchFailure>()),
    );
    verify(() => mockAuthService.signOut()).called(1);

    // Explicit owner reset allows binding a new owner.
    await repository.resetOwnerBindingAndSignOut();
    final afterReset = await repository.signInWithGoogleAndVerifyOwner();
    expect(afterReset, intruderB);
    expect(await repository.getBoundOwnerEmail(), 'user.b@example.com');
  });
}
