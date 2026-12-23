import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'l10n.dart';

/// Thin wrapper around Firebase Authentication (email and password).
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  bool _ready = false;

  /// True when Firebase started and sign-in can be used.
  bool get ready => _ready;

  Future<void> init() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  FirebaseAuth get _auth => FirebaseAuth.instance;

  User? get currentUser => _ready ? _auth.currentUser : null;

  String get email => currentUser?.email ?? '';

  String get initials {
    final e = email;
    if (e.isEmpty) return 'OF';
    final name = e.split('@').first;
    final parts = name
        .split(RegExp(r'[._\-+ ]'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> signUp(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Turns Firebase errors into a short text in the current app language.
  String errorText(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return t('That email address is not valid.');
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
        case 'user-disabled':
          return t('Wrong email or password.');
        case 'email-already-in-use':
          return t('This email is already registered. Sign in instead.');
        case 'weak-password':
          return t('Use at least 6 characters for the password.');
        case 'too-many-requests':
          return t('Too many attempts. Wait a minute and try again.');
        case 'network-request-failed':
          return t('No internet connection.');
        case 'operation-not-allowed':
          return t('Email sign-in is not enabled for this project.');
      }
    }
    return t('Sign-in failed. Try again.');
  }
}
