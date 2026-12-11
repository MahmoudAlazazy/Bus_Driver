import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_state.dart';

final class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._login,
    required this._register,
    required this._logout,
  }) : super(const AuthInitial());

  final LoginUseCase _login;
  final RegisterUseCase _register;
  final LogoutUseCase _logout;

  Future<void> login(String email, String password) =>
      _run(() => _login(LoginParams(email: email, password: password)));
  Future<void> register(String name, String email, String password) => _run(
    () =>
        _register(RegisterParams(name: name, email: email, password: password)),
  );
  Future<void> logout() => _runLogout();

  Future<void> _run(
    Future<Either<Failure, UserEntity>> Function() action,
  ) async {
    emit(const AuthLoading());
    final result = await action();
    if (result.isLeft()) {
      emit(AuthFailure(result.swap().getOrElse(() =>
          const ServerFailure('حدث خطأ أثناء تسجيل الدخول')).message));
      return;
    }

    final user = result.getOrElse(() => throw StateError('Missing user'));
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('user_name', user.name);
    await preferences.setString('user_email', user.email);
    await preferences.setBool('is_signed_in', true);
    emit(AuthAuthenticated(user));
  }

  Future<void> _runLogout() async {
    emit(const AuthLoading());
    final result = await _logout(const NoParams());
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const AuthLoggedOut()),
    );
  }
}
