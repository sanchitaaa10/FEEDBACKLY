import '../../../../models/auth_user.dart';

/// Contract for Google + Firebase owner authentication and owner binding.
abstract class AuthRepository {
  bool get isFirebaseConfigured;
  AuthUser? getCurrentUser();
  Stream<AuthUser?> watchAuthState();
  Future<AuthUser> signInWithGoogleAndVerifyOwner();
  Future<String?> getBoundOwnerEmail();
  Future<void> signOut();
  Future<void> resetOwnerBindingAndSignOut();
}
