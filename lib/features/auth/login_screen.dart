import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/auth_layout.dart';
import '../../core/widgets/guaranteed_button.dart';
import '../../core/widgets/guaranteed_text_field.dart';
import '../home/home_shell.dart';
import 'forgot_password_screen.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _logIn() {
    Navigator.of(context).pushAndRemoveUntil(
      CupertinoPageRoute(
        builder: (_) => HomeShell(
          email: _email.text.trim().isEmpty
              ? 'jordan.doe@icloud.com'
              : _email.text.trim(),
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      children: [
        const AuthBrand(),
        const SizedBox(height: 31),
        GuaranteedTextField(
          label: 'Email',
          controller: _email,
          hint: 'you@example.com',
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 22),
        GuaranteedTextField(
          label: 'Password',
          controller: _password,
          hint: '••••••••',
          icon: Icons.lock_outline,
          isPassword: true,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 28),
        GuaranteedButton(label: 'Log In', onPressed: _logIn),
        const SizedBox(height: 18),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            CupertinoPageRoute(builder: (_) => const ForgotPasswordScreen()),
          ),
          child: const Text('Forgot password?', style: TextStyle(fontSize: 16)),
        ),
        const SizedBox(height: 22),
        const Row(
          children: [
            Expanded(child: Divider(color: AppColors.fieldBorder)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text('or', style: TextStyle(color: AppColors.secondary)),
            ),
            Expanded(child: Divider(color: AppColors.fieldBorder)),
          ],
        ),
        const SizedBox(height: 22),
        GuaranteedButton(
          label: 'Continue with Apple',
          backgroundColor: Colors.black,
          leading: const Icon(Icons.apple, color: Colors.white, size: 24),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Apple Sign In is available in a later lab.'),
            ),
          ),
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
              onTap: () => Navigator.of(
                context,
              ).push(CupertinoPageRoute(builder: (_) => const SignUpScreen())),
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
