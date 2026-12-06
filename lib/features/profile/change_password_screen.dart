import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/repositories/auth_repository.dart';
import '../../core/services/analytics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/auth_layout.dart';
import '../../core/widgets/guaranteed_button.dart';
import '../../core/widgets/guaranteed_text_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, this.authRepository});

  final AuthRepository? authRepository;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  late final AuthRepository _authRepository =
      widget.authRepository ?? context.read<AuthRepository>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreen('ChangePasswordScreen');
  }

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authRepository.updatePassword(
        currentPassword: _current.text,
        newPassword: _new.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully!'),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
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
          content: Text('Failed to change password: $e'),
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
        Form(
          key: _formKey,
          child: Column(
            children: [
              GuaranteedTextField(
                label: 'Current Password',
                controller: _current,
                hint: '••••••••',
                icon: Icons.lock_outline,
                isPassword: true,
                enabled: !_isLoading,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your current password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              GuaranteedTextField(
                label: 'New Password',
                controller: _new,
                hint: '••••••••',
                icon: Icons.lock_outline,
                isPassword: true,
                enabled: !_isLoading,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a new password';
                  }
                  if (value.length < 6) {
                    return 'New password must be at least 6 characters';
                  }
                  if (value == _current.text) {
                    return 'New password must be different from current password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              GuaranteedTextField(
                label: 'Confirm New Password',
                controller: _confirm,
                hint: '••••••••',
                icon: Icons.lock_outline,
                isPassword: true,
                enabled: !_isLoading,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _savePassword(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your new password';
                  }
                  if (value != _new.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        GuaranteedButton(
          label: 'Save Password',
          isLoading: _isLoading,
          onPressed: _savePassword,
        ),
      ],
    );
  }
}
