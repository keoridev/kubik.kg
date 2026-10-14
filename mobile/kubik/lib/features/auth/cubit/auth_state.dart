import 'package:equatable/equatable.dart';
import '../models/auth_user.dart';

enum AuthStatus {
  initial,
  unauthenticated,
  loading,
  authenticated,
  error,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final AuthUser? user;
  final String? errorMessage;

  const AuthState({
    required this.status,
    this.user,
    this.errorMessage,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;
  bool get isWorkshop => user?.isWorkshop ?? false;
  bool get isDriver => user?.isDriver ?? false;

  factory AuthState.initial() => const AuthState(
        status: AuthStatus.authenticated,
        user: AuthUser.demoWorkshop, // По умолчанию демонстрационный вход для удобства тестирования
      );

  factory AuthState.unauthenticated() => const AuthState(
        status: AuthStatus.unauthenticated,
      );

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}
