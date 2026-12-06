import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Service for user event tracking and telemetry via Firebase Analytics.
class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  FirebaseAnalytics? _analytics;

  FirebaseAnalytics get _client => _analytics ??= FirebaseAnalytics.instance;

  /// Navigation observer for screen tracking in MaterialApp.
  FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: _client);

  /// Log screen transition.
  Future<void> logScreen(String screenName) async {
    try {
      await _client.logScreenView(screenName: screenName);
      debugPrint('[Analytics] Screen viewed: $screenName');
    } catch (e) {
      debugPrint('[Analytics] Error logging screen view: $e');
    }
  }

  /// Log user sign in.
  Future<void> logLogin({String method = 'email_password'}) async {
    try {
      await _client.logLogin(loginMethod: method);
      debugPrint('[Analytics] User logged in via $method');
    } catch (e) {
      debugPrint('[Analytics] Error logging login: $e');
    }
  }

  /// Log user sign up.
  Future<void> logSignUp({String method = 'email_password'}) async {
    try {
      await _client.logSignUp(signUpMethod: method);
      debugPrint('[Analytics] User registered via $method');
    } catch (e) {
      debugPrint('[Analytics] Error logging sign up: $e');
    }
  }

  /// Log password reset request.
  Future<void> logPasswordResetRequested(String email) async {
    try {
      await _client.logEvent(
        name: 'password_reset_requested',
        parameters: {
          'email_domain': email.contains('@')
              ? email.split('@').last
              : 'unknown',
        },
      );
      debugPrint('[Analytics] Password reset requested');
    } catch (e) {
      debugPrint('[Analytics] Error logging password reset: $e');
    }
  }

  /// Log successful password update.
  Future<void> logPasswordChanged() async {
    try {
      await _client.logEvent(name: 'password_changed');
      debugPrint('[Analytics] Password changed successfully');
    } catch (e) {
      debugPrint('[Analytics] Error logging password change: $e');
    }
  }

  /// Log user profile updates.
  Future<void> logProfileUpdated({
    bool updatedPhoto = false,
    bool updatedName = false,
  }) async {
    try {
      await _client.logEvent(
        name: 'profile_updated',
        parameters: {
          'updated_photo': updatedPhoto ? 1 : 0,
          'updated_name': updatedName ? 1 : 0,
        },
      );
      debugPrint('[Analytics] Profile updated');
    } catch (e) {
      debugPrint('[Analytics] Error logging profile update: $e');
    }
  }

  /// Log custom telemetry event.
  Future<void> logEvent(String name, [Map<String, Object>? parameters]) async {
    try {
      await _client.logEvent(name: name, parameters: parameters);
      debugPrint('[Analytics] Event logged: $name, params: $parameters');
    } catch (e) {
      debugPrint('[Analytics] Error logging event: $e');
    }
  }
}
