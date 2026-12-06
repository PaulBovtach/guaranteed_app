import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../services/analytics_service.dart';
import '../services/crashlytics_service.dart';

/// Authentication exception with user-facing message.
class AuthException implements Exception {
  const AuthException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Contract for authentication. BLoC depends on this interface only,
/// so the Firebase implementation can be replaced (e.g. by a mock in tests).
abstract interface class AuthRepository {
  AppUser? get currentUser;
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> signUp({
    required String email,
    required String password,
    String? displayName,
  });
  Future<void> sendPasswordResetEmail({required String email});
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  });
  Future<void> updateDisplayName(String name);
  Future<void> updatePhotoURL(String photoURL);
  Future<void> signOut();
}

/// Firebase Authentication implementation of [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  static AppUser _map(User user) => AppUser(
    id: user.uid,
    name: user.displayName ?? '',
    email: user.email ?? '',
    photoURL: user.photoURL,
  );

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _map(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        await CrashlyticsService.instance.setUserId(user.uid);
        await AnalyticsService.instance.logLogin(method: 'email_password');
      }

      return _map(_auth.currentUser ?? credential.user!);
    } on FirebaseAuthException catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'AuthRepository.signIn failed: ${e.code}',
        fatal: false,
      );
      throw AuthException(_mapFirebaseError(e), code: e.code);
    } catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'AuthRepository.signIn unknown error',
      );
      throw AuthException('An unexpected error occurred: $e');
    }
  }

  /// Create a new user account with Email, Password, and Display Name.
  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        if (displayName != null && displayName.trim().isNotEmpty) {
          await user.updateDisplayName(displayName.trim());
        }
        await user.reload();

        await CrashlyticsService.instance.setUserId(user.uid);
        await AnalyticsService.instance.logSignUp(method: 'email_password');
      }

      return _map(_auth.currentUser ?? credential.user!);
    } on FirebaseAuthException catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'AuthRepository.signUp failed: ${e.code}',
        fatal: false,
      );
      throw AuthException(_mapFirebaseError(e), code: e.code);
    } catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'AuthRepository.signUp unknown error',
      );
      throw AuthException('Failed to register: $e');
    }
  }

  /// Send password reset link to user email.
  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      await AnalyticsService.instance.logPasswordResetRequested(email.trim());
    } on FirebaseAuthException catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'AuthRepository.sendPasswordResetEmail failed: ${e.code}',
        fatal: false,
      );
      throw AuthException(_mapFirebaseError(e), code: e.code);
    } catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'AuthRepository.sendPasswordResetEmail error',
      );
      throw AuthException('Failed to send password reset email: $e');
    }
  }

  /// Update user password with required re-authentication using current password.
  @override
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('User is not authenticated.');
    }
    final email = user.email;
    if (email == null) {
      throw const AuthException('Current user does not have an email address.');
    }

    try {
      // 1. Re-authenticate user with current password
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // 2. Set new password
      await user.updatePassword(newPassword);
      await AnalyticsService.instance.logPasswordChanged();
    } on FirebaseAuthException catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'AuthRepository.updatePassword failed: ${e.code}',
        fatal: false,
      );
      throw AuthException(_mapFirebaseError(e), code: e.code);
    } catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'AuthRepository.updatePassword error',
      );
      throw AuthException('Failed to update password: $e');
    }
  }

  /// Update user display name.
  @override
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('User is not authenticated.');
    }

    try {
      await user.updateDisplayName(name.trim());
      await user.reload();
      await AnalyticsService.instance.logProfileUpdated(updatedName: true);
    } on FirebaseAuthException catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'updateDisplayName error',
      );
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  /// Update user profile photo URL.
  @override
  Future<void> updatePhotoURL(String photoURL) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('User is not authenticated.');
    }

    try {
      await user.updatePhotoURL(photoURL.trim());
      await user.reload();
      await AnalyticsService.instance.logProfileUpdated(updatedPhoto: true);
    } on FirebaseAuthException catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'updatePhotoURL error',
      );
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  /// Sign out current user.
  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await AnalyticsService.instance.logEvent('user_logout');
    } catch (e, stack) {
      await CrashlyticsService.instance.recordError(
        e,
        stack,
        reason: 'signOut error',
      );
      throw AuthException('Failed to sign out: $e');
    }
  }

  /// Map Firebase Auth error codes to user-friendly messages.
  static String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect current password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please verify your credentials.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again in a few minutes.';
      case 'network-request-failed':
        return 'Network connection error. Please check your internet connection.';
      case 'requires-recent-login':
        return 'This action requires recent authentication. Please log in again.';
      case 'channel-error':
        return 'Please fill in all required fields.';
      default:
        return e.message ?? 'Authentication error (${e.code}).';
    }
  }
}
