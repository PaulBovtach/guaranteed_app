import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Service for crash reporting and app stability tracking via Firebase Crashlytics.
class CrashlyticsService {
  CrashlyticsService._();
  static final CrashlyticsService instance = CrashlyticsService._();

  FirebaseCrashlytics? _crashlytics;
  FirebaseCrashlytics get _client =>
      _crashlytics ??= FirebaseCrashlytics.instance;

  /// Record non-fatal or custom error in Crashlytics.
  Future<void> recordError(
    dynamic error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) async {
    try {
      await _client.recordError(error, stack, reason: reason, fatal: fatal);
      await _client.sendUnsentReports();
      debugPrint(
        '[Crashlytics] Recorded error: $error (fatal=$fatal, reason=$reason)',
      );
    } catch (e) {
      debugPrint('[Crashlytics] Error recording error: $e');
    }
  }

  /// Handler for FlutterError.onError.
  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  }) async {
    try {
      if (fatal) {
        await _client.recordFlutterFatalError(details);
      } else {
        await _client.recordFlutterError(details);
      }
    } catch (e) {
      debugPrint('[Crashlytics] Error recording Flutter error: $e');
    }
  }

  /// Add diagnostic log message to the crash report session.
  Future<void> log(String message) async {
    try {
      await _client.log(message);
      debugPrint('[Crashlytics] Log: $message');
    } catch (e) {
      debugPrint('[Crashlytics] Error writing log: $e');
    }
  }

  /// Set user identifier for crash report categorization.
  Future<void> setUserId(String userId) async {
    try {
      await _client.setUserIdentifier(userId);
    } catch (e) {
      debugPrint('[Crashlytics] Error setting user id: $e');
    }
  }

  /// Trigger a test non-fatal error to verify dashboard delivery in Firebase Console.
  Future<void> triggerNonFatalTestError() async {
    try {
      throw StateError(
        'Test non-fatal error for verifying Firebase Crashlytics reporting (Lab 4).',
      );
    } catch (e, stack) {
      await recordError(
        e,
        stack,
        reason: 'Lab 4 Test Non-Fatal Error',
        fatal: false,
      );
    }
  }

  /// Force a fatal app crash to test crash reporting pipeline.
  void triggerFatalCrash() {
    _client.crash();
  }
}
