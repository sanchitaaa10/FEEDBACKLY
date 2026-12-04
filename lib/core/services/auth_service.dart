import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../models/auth_user.dart';
import '../errors/failures.dart';
import '../utils/app_logger.dart';

/// Encapsulates Firebase Authentication and Google Sign-In v7 operations.
abstract class AuthService {
  bool get isFirebaseConfigured;
  AuthUser? get currentUser;
  Stream<AuthUser?> authStateChanges();
  Future<AuthUser> signInWithGoogle();
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuthOverride = firebaseAuth,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth? _firebaseAuthOverride;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  @override
  bool get isFirebaseConfigured =>
      _firebaseAuthOverride != null || Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth {
    if (_firebaseAuthOverride != null) {
      return _firebaseAuthOverride;
    }
    if (Firebase.apps.isEmpty) {
      throw const AuthFailure(
        'Firebase is not configured for this build. Add google-services.json '
        '(Android) or GoogleService-Info.plist (iOS) per README.md.',
        code: 'firebase-not-configured',
      );
    }
    return FirebaseAuth.instance;
  }

  Future<void> _ensureGoogleInitialized() async {
    if (!_googleInitialized) {
      await _googleSignIn.initialize();
      _googleInitialized = true;
    }
  }

  AuthUser? _mapFirebaseUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  @override
  AuthUser? get currentUser {
    if (!isFirebaseConfigured) return null;
    return _mapFirebaseUser(_auth.currentUser);
  }

  @override
  Stream<AuthUser?> authStateChanges() {
    if (!isFirebaseConfigured) {
      return Stream<AuthUser?>.value(null);
    }
    return _auth.authStateChanges().map(_mapFirebaseUser);
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    if (!isFirebaseConfigured) {
      throw const AuthFailure(
        'Firebase is not configured yet. Please add your Firebase configuration '
        'files (google-services.json / GoogleService-Info.plist) and restart.',
        code: 'firebase-not-configured',
      );
    }

    try {
      await _ensureGoogleInitialized();
      final account = await _googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );

      final idToken = account.authentication.idToken;
      final clientAuth = await account.authorizationClient
              .authorizationForScopes(const ['email', 'profile']) ??
          await account.authorizationClient
              .authorizeScopes(const ['email', 'profile']);

      final credential = GoogleAuthProvider.credential(
        accessToken: clientAuth.accessToken,
        idToken: idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final signedIn = _mapFirebaseUser(userCredential.user);
      if (signedIn == null) {
        throw const AuthFailure('Unable to retrieve authenticated Google profile.');
      }
      AppLogger.info('AuthService', 'Signed in Firebase user successfully');
      return signedIn;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure(
          'Google Sign-In was cancelled.',
          code: 'cancelled',
        );
      }
      AppLogger.error('AuthService', 'GoogleSignInException', e.code.name);
      throw AuthFailure(
        e.description ?? 'Google Sign-In failed (${e.code.name}).',
        code: e.code.name,
      );
    } on FirebaseAuthException catch (e) {
      AppLogger.error('AuthService', 'FirebaseAuthException', e.code);
      throw AuthFailure(
        e.message ?? 'Firebase authentication failed.',
        code: e.code,
      );
    } on AuthFailure {
      rethrow;
    } catch (e) {
      AppLogger.error('AuthService', 'Unexpected sign-in failure', e);
      throw const AuthFailure(
        'Authentication could not be completed. Please try again.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await _googleSignIn.signOut();
      }
      if (isFirebaseConfigured) {
        await _auth.signOut();
      }
    } catch (e) {
      AppLogger.error('AuthService', 'Sign-out warning', e);
    }
  }
}
