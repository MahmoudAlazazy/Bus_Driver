import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/storage/local_storage.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(
        login: GetIt.I(),
        register: GetIt.I(),
        logout: GetIt.I(),
        currentUser: GetIt.I(),
        verifyEmail: GetIt.I(),
        resendCode: GetIt.I(),
        storage: GetIt.I<LocalStorage>(),
      ),
      child: MaterialApp(
        title: 'حساب السائق',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: const SplashPage(),
      ),
    );
  }
}
