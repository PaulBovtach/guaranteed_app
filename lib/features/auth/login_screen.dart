import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/repositories/auth_repository.dart';
import '../../core/services/analytics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/auth_layout.dart';
import '../../core/widgets/guaranteed_button.dart';
import '../../core/widgets/guaranteed_text_field.dart';
import '../home/home_shell.dart';
import 'forgot_password_screen.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authRepository});

  final AuthRepository? authRepository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final AuthRepository _authRepository = widget.authRepository ?? AuthRepository();

  bool _isLoading = false;

  static final RegExp _emailRegExp = RegExp(
    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
  );

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreen('LoginScreen');
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final credential = await _authRepository.signIn(
        email: _email.text.trim(),
        password: _password.text,
      );

      if (!mounted) return;

      final user = credential.user;
      Navigator.of(context).pushAndRemoveUntil(
        CupertinoPageRoute(
          builder: (_) => HomeShell(
            name: user?.displayName ?? 'Jordan Doe',
            email: user?.email ?? _email.text.trim(),
            photoURL: user?.photoURL,
          ),
        ),
        (_) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sign in failed: $e'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      children: [
        const AuthBrand(),
        const SizedBox(height: 31),
        Form(
          key: _formKey,
          child: Column(
            children: [
              GuaranteedTextField(
                label: 'Email',
                controller: _email,
                hint: 'you@example.com',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                enabled: !_isLoading,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Please enter your email address';
                  }
                  if (!_emailRegExp.hasMatch(text)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              GuaranteedTextField(
                label: 'Password',
                controller: _password,
                hint: '••••••••',
                icon: Icons.lock_outline,
                isPassword: true,
                textInputAction: TextInputAction.done,
                enabled: !_isLoading,
                onFieldSubmitted: (_) => _logIn(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        GuaranteedButton(
          label: 'Log In',
          isLoading: _isLoading,
          onPressed: _logIn,
        ),
        const SizedBox(height: 18),
        TextButton(
          onPressed: _isLoading
              ? null
              : () => Navigator.of(context).push(
                    CupertinoPageRoute(
                      builder: (_) => const ForgotPasswordScreen(),
                    ),
                  ),
          child: const Text('Forgot password?', style: TextStyle(fontSize: 16)),
        ),
        const SizedBox(height: 31),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Don't have an account? ",
              style: TextStyle(fontSize: 15),
            ),
            GestureDetector(
              onTap: _isLoading
                  ? null
                  : () => Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (_) => const SignUpScreen(),
                        ),
                      ),
              child: const Text(
                'Sign Up',
                style: TextStyle(
                  color: AppColors.blue,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
