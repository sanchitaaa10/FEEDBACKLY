import '../../../../core/errors/failures.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/owner_binding_service.dart';
import '../../../../models/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthService authService,
    required OwnerBindingService ownerBindingService,
  })  : _authService = authService,
        _ownerBindingService = ownerBindingService;

  final AuthService _authService;
  final OwnerBindingService _ownerBindingService;

  @override
  bool get isFirebaseConfigured => _authService.isFirebaseConfigured;

  @override
  AuthUser? getCurrentUser() => _authService.currentUser;

  @override
  Stream<AuthUser?> watchAuthState() => _authService.authStateChanges();

  @override
  Future<String?> getBoundOwnerEmail() =>
      _ownerBindingService.getBoundOwnerEmail();

  @override
  Future<AuthUser> signInWithGoogleAndVerifyOwner() async {
    final user = await _authService.signInWithGoogle();
    final isAuthorized = await _ownerBindingService.verifyOrBindOwner(
      uid: user.uid,
      email: user.email,
    );

    if (!isAuthorized) {
      final ownerEmail = await _ownerBindingService.getBoundOwnerEmail();
      await _authService.signOut();
      throw OwnerMismatchFailure(
        ownerEmail != null && ownerEmail.isNotEmpty
            ? 'This device is bound to $ownerEmail. Use Owner Reset to switch accounts.'
            : 'This device is already bound to another authorized owner account.',
        code: 'owner-mismatch',
      );
    }

    return user;
  }

  @override
  Future<void> signOut() => _authService.signOut();

  @override
  Future<void> resetOwnerBindingAndSignOut() async {
    await _ownerBindingService.resetOwnerBinding();
    await _authService.signOut();
  }
}
