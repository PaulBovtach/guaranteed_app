import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/auth_layout.dart';
import '../../core/widgets/guaranteed_button.dart';
import '../../core/widgets/guaranteed_text_field.dart';
import '../home/home_shell.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _signUp() {
    Navigator.of(context).pushAndRemoveUntil(
      CupertinoPageRoute(
        builder: (_) => HomeShell(
          name: _name.text.trim().isEmpty ? 'Jordan Doe' : _name.text.trim(),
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
      showBack: true,
      children: [
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Create account',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 9),
        const Text(
          'Save your warranties in one place.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.secondary, fontSize: 15),
        ),
        const SizedBox(height: 20),
        GuaranteedTextField(
          label: 'Name',
          controller: _name,
          hint: 'Jordan Doe',
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 12),
        GuaranteedTextField(
          label: 'Email',
          controller: _email,
          hint: 'you@example.com',
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        GuaranteedTextField(
          label: 'Password',
          controller: _password,
          hint: '••••••••',
          icon: Icons.lock_outline,
          isPassword: true,
        ),
        const SizedBox(height: 12),
        GuaranteedTextField(
          label: 'Confirm password',
          controller: _confirm,
          hint: '••••••••',
          icon: Icons.lock_outline,
          isPassword: true,
        ),
        const SizedBox(height: 20),
        GuaranteedButton(label: 'Sign Up', onPressed: _signUp),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Already have an account? Log In',
            style: TextStyle(color: AppColors.blue),
          ),
        ),
      ],
    );
  }
}
