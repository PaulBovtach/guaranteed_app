import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/repositories/auth_repository.dart';
import 'core/repositories/purchase_repository.dart';
import 'core/repositories/storage_repository.dart';
import 'core/repositories/user_repository.dart';
import 'core/services/analytics_service.dart';
import 'core/storage/settings_storage.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_shell.dart';

class GuaranteedApp extends StatelessWidget {
  const GuaranteedApp({super.key, required this.settings});

  final SettingsStorage settings;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) => FirebaseAuthRepository(),
        ),
        RepositoryProvider<PurchaseRepository>(
          create: (_) => FirestorePurchaseRepository(),
        ),
        RepositoryProvider<UserRepository>(
          create: (_) => FirestoreUserRepository(),
        ),
        RepositoryProvider<StorageRepository>(
          create: (_) => SupabaseStorageRepository(),
        ),
        RepositoryProvider<SettingsStorage>.value(value: settings),
      ],
      child: BlocProvider(
        create: (context) =>
            AuthBloc(context.read<AuthRepository>())..add(const AuthStarted()),
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      builder: (context, child) => BlocListener<AuthBloc, AuthState>(
        // When the session changes, close any pushed screens (sign up, etc.)
        listenWhen: (prev, curr) =>
            curr is Authenticated || curr is Unauthenticated,
        listener: (_, _) =>
            _navigatorKey.currentState?.popUntil((route) => route.isFirst),
        child: child,
      ),
      title: 'Guaranteed',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [AnalyticsService.instance.observer],
      theme: ThemeData(
        platform: TargetPlatform.iOS,
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.light(primary: AppColors.blue),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(
            fontFamily: '.SF Pro Text',
            color: AppColors.text,
          ),
          bodyLarge: TextStyle(
            fontFamily: '.SF Pro Text',
            color: AppColors.text,
          ),
          titleLarge: TextStyle(
            fontFamily: '.SF Pro Display',
            color: AppColors.text,
          ),
        ),
      ),
      home: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (prev, curr) =>
            curr is Authenticated || curr is Unauthenticated,
        builder: (context, state) => switch (state) {
          Authenticated(:final user) => HomeShell(
            key: ValueKey(user.id),
            user: user,
          ),
          AuthInitial() => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          _ => const LoginScreen(),
        },
      ),
    );
  }
}
