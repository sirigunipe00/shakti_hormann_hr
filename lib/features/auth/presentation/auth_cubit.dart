import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/app_exception.dart';
import '../domain/auth_usecases.dart';
import '../domain/entities/session_user.dart';

class AuthState extends Equatable {
  const AuthState({
    this.loading = false,
    this.restoring = false,
    this.user,
    this.error = '',
  });

  final bool loading;
  final bool restoring;
  final SessionUser? user;
  final String error;

  bool get isLoggedIn => user != null;

  AuthState copyWith({
    bool? loading,
    bool? restoring,
    SessionUser? user,
    String? error,
    bool clearUser = false,
  }) {
    return AuthState(
      loading: loading ?? this.loading,
      restoring: restoring ?? this.restoring,
      user: clearUser ? null : user ?? this.user,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [loading, restoring, user, error];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._useCases)
      : super(const AuthState(loading: true, restoring: true));

  final AuthUseCases _useCases;

  Future<void> restore() async {
    emit(const AuthState(loading: true, restoring: true));
    try {
      final user = await _useCases.restore();
      emit(AuthState(user: user));
    } catch (_) {
      emit(const AuthState());
    }
  }

  Future<void> login(String username, String password) async {
    emit(state.copyWith(loading: true, restoring: false, error: ''));
    try {
      final user = await _useCases.login(
        username: username,
        password: password,
      );
      emit(AuthState(user: user));
    } on AppException catch (error) {
      emit(AuthState(error: error.message));
    } catch (_) {
      emit(const AuthState(
          error: 'Login failed. Check the username and password.'));
    }
  }

  void clearError() {
    if (state.error.isEmpty) return;
    emit(state.copyWith(error: ''));
  }

  Future<void> logout() async {
    await _useCases.logout();
    emit(const AuthState());
  }
}
