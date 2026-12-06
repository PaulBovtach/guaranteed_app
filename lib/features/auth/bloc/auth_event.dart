part of 'auth_bloc.dart';

sealed class AuthEvent {
  const AuthEvent();
}

/// App start: restore a session if Firebase already has a user.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class LoginSubmitted extends AuthEvent {
  const LoginSubmitted({required this.email, required this.password});
  final String email;
  final String password;
}

final class SignUpSubmitted extends AuthEvent {
  const SignUpSubmitted({
    required this.name,
    required this.email,
    required this.password,
  });
  final String name;
  final String email;
  final String password;
}

final class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
