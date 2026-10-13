import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/auth_layout.dart';
import '../../core/widgets/guaranteed_button.dart';
import '../../core/widgets/guaranteed_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      showBack: true,
      children: [
        const SizedBox(height: 75),
        Center(
          child: Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: const Color(0xFFE5EFFD),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.lock_reset,
              size: 42,
              color: AppColors.blue,
            ),
          ),
        ),
        const SizedBox(height: 26),
        const Text(
          'Forgot password?',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        const Text(
          'Enter your email address to receive a password reset link.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.secondary, fontSize: 15),
        ),
        const SizedBox(height: 46),
        GuaranteedTextField(
          label: 'Email',
          controller: _email,
          hint: 'you@example.com',
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 27),
        GuaranteedButton(
          label: 'Send Reset Link',
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Demo mode: reset email was not sent.'),
            ),
          ),
        ),
      ],
    );
  }
}
