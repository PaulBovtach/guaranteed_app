import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/auth_layout.dart';
import '../../core/widgets/guaranteed_button.dart';
import '../../core/widgets/guaranteed_text_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      showBack: true,
      children: [
        const SizedBox(height: 27),
        const Text(
          'Change Password',
          style: TextStyle(
            fontSize: 31,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Update your password to keep your account secure.',
          style: TextStyle(color: AppColors.secondary, fontSize: 15),
        ),
        const SizedBox(height: 40),
        GuaranteedTextField(
          label: 'Current Password',
          controller: _current,
          hint: '••••••••',
          icon: Icons.lock_outline,
          isPassword: true,
        ),
        const SizedBox(height: 20),
        GuaranteedTextField(
          label: 'New Password',
          controller: _new,
          hint: '••••••••',
          icon: Icons.lock_outline,
          isPassword: true,
        ),
        const SizedBox(height: 20),
        GuaranteedTextField(
          label: 'Confirm New Password',
          controller: _confirm,
          hint: '••••••••',
          icon: Icons.lock_outline,
          isPassword: true,
        ),
        const SizedBox(height: 28),
        GuaranteedButton(
          label: 'Save Password',
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Demo mode: password was not changed.'),
            ),
          ),
        ),
      ],
    );
  }
}
