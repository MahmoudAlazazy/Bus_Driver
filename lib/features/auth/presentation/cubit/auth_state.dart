import '../../domain/entities/user_entity.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final UserEntity user;
}

final class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.message);
  final String message;
}
