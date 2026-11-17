import 'package:flutter/material.dart';

import 'core/services/analytics_service.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/login_screen.dart';

class GuaranteedApp extends StatelessWidget {
  const GuaranteedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guaranteed',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [
        AnalyticsService.instance.observer,
      ],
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
      home: const LoginScreen(),
    );
  }
}
