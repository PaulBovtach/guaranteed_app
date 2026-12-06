import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/app_user.dart';
import '../../../core/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Handles login, registration and logout.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<LoginSubmitted>(_onLogin);
    on<SignUpSubmitted>(_onSignUp);
    on<LogoutRequested>(_onLogout);
  }

  final AuthRepository _repository;

  void _onStarted(AuthStarted event, Emitter<AuthState> emit) {
    final user = _repository.currentUser;
    emit(user != null ? Authenticated(user) : const Unauthenticated());
  }

  Future<void> _onLogin(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.signIn(
        email: event.email,
        password: event.password,
      );
      emit(Authenticated(user));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure('Sign in failed: $e'));
    }
  }

  Future<void> _onSignUp(SignUpSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.signUp(
        email: event.email,
        password: event.password,
        displayName: event.name,
      );
      emit(Authenticated(user));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure('Registration failed: $e'));
    }
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    try {
      await _repository.signOut();
    } finally {
      emit(const Unauthenticated());
    }
  }
}
