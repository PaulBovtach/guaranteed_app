import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/repositories/auth_repository.dart';
import '../../core/services/crashlytics_service.dart';
import '../../core/theme/app_colors.dart';
import 'change_password_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.name,
    required this.email,
    this.photoURL,
    required this.notifications,
    required this.onNameChanged,
    required this.onPhotoChanged,
    required this.onNotificationsChanged,
    required this.onLogout,
    this.authRepository,
  });

  final String name;
  final String email;
  final String? photoURL;
  final bool notifications;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onPhotoChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onLogout;
  final AuthRepository? authRepository;

  AuthRepository get _repo => authRepository ?? AuthRepository();

  static const List<String> predefinedAvatars = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=400',
    'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=400',
    'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=400',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
  ];

  String get _initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((part) => part.isEmpty ? '' : part[0].toUpperCase())
      .join();

  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: name);
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Name'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'User Name',
              hintText: 'Enter name',
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Name cannot be empty';
              }
              if (val.trim().length < 2) {
                return 'Minimum 2 characters';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && result != name) {
      try {
        await _repo.updateDisplayName(result);
        onNameChanged(result);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Name updated successfully!'),
              backgroundColor: AppColors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update name: $e'),
              backgroundColor: AppColors.red,
            ),
          );
        }
      }
    }
    controller.dispose();
  }

  void _showAvatarPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        String? selectedUrl = photoURL;
        final customUrlController = TextEditingController();

        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Select Profile Photo',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose an avatar from the gallery or enter a custom HTTPS image URL:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.secondary),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 70,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: predefinedAvatars.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        final url = predefinedAvatars[idx];
                        final isSelected = selectedUrl == url;
                        return GestureDetector(
                          onTap: () {
                            setSheetState(() {
                              selectedUrl = url;
                              customUrlController.clear();
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppColors.blue : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 30,
                              backgroundImage: NetworkImage(url),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: customUrlController,
                    decoration: InputDecoration(
                      labelText: 'Custom HTTPS image URL',
                      hintText: 'https://example.com/avatar.jpg',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.check),
                        onPressed: () {
                          if (customUrlController.text.trim().startsWith('https://')) {
                            setSheetState(() {
                              selectedUrl = customUrlController.text.trim();
                            });
                          }
                        },
                      ),
                    ),
                    onChanged: (text) {
                      if (text.trim().startsWith('https://')) {
                        setSheetState(() {
                          selectedUrl = text.trim();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  if (selectedUrl != null && selectedUrl!.isNotEmpty)
                    Center(
                      child: CircleAvatar(
                        radius: 36,
                        backgroundImage: NetworkImage(selectedUrl!),
                        backgroundColor: AppColors.separator,
                      ),
                    ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: selectedUrl == null
                        ? null
                        : () async {
                            Navigator.pop(sheetContext);
                            try {
                              await _repo.updatePhotoURL(selectedUrl!);
                              onPhotoChanged(selectedUrl!);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Profile photo updated!'),
                                    backgroundColor: AppColors.green,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to update photo: $e'),
                                    backgroundColor: AppColors.red,
                                  ),
                                );
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Save Photo'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Profile',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.1,
            ),
          ),
          const SizedBox(height: 13),
          Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 47,
                  backgroundColor: const Color(0xFFE5E5EA),
                  backgroundImage: (photoURL != null && photoURL!.isNotEmpty)
                      ? NetworkImage(photoURL!)
                      : null,
                  child: (photoURL == null || photoURL!.isEmpty)
                      ? Text(
                          _initials,
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 27,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
                Positioned(
                  right: -2,
                  bottom: -1,
                  child: InkWell(
                    onTap: () => _showAvatarPicker(context),
                    child: const CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.blue,
                      child: Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: AppColors.secondary),
          ),
          const SizedBox(height: 15),
          const _SectionLabel('ACCOUNT'),
          _Group(
            children: [
              _Row(
                label: 'User Name',
                value: name,
                showChevron: true,
                onTap: () => _editName(context),
              ),
              _Row(
                label: 'Email',
                value: email,
                showChevron: false,
                onTap: null,
              ),
            ],
          ),
          const SizedBox(height: 15),
          const _SectionLabel('SECURITY'),
          _Group(
            children: [
              _Row(
                label: 'Change Password',
                showChevron: true,
                onTap: () {
                  Navigator.of(context).push(
                    CupertinoPageRoute(
                      builder: (_) => ChangePasswordScreen(authRepository: _repo),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _SectionLabel('PREFERENCES'),
          _Group(
            children: [
              _Row(
                label: 'Notifications',
                trailing: Switch.adaptive(
                  value: notifications,
                  activeTrackColor: const Color(0xFF34C759),
                  onChanged: onNotificationsChanged,
                ),
              ),
              _Row(
                label: 'App Icon',
                value: 'Default',
                showChevron: true,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'App icon selection is available in a later lab.',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _SectionLabel('CRASHLYTICS & DIAGNOSTICS'),
          _Group(
            children: [
              _Row(
                label: 'Send Non-Fatal Error',
                showChevron: true,
                onTap: () async {
                  await CrashlyticsService.instance.triggerNonFatalTestError();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Non-fatal error reported to Crashlytics!'),
                        backgroundColor: AppColors.blue,
                      ),
                    );
                  }
                },
              ),
              _Row(
                label: 'Trigger Fatal Crash Test',
                showChevron: true,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (dContext) => AlertDialog(
                      title: const Text('Test Fatal Crash'),
                      content: const Text(
                        'This action invokes FirebaseCrashlytics.instance.crash(), causing the app to exit immediately to generate a crash report in Firebase Console. Continue?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dContext),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dContext);
                            CrashlyticsService.instance.triggerFatalCrash();
                          },
                          child: const Text(
                            'Trigger Crash',
                            style: TextStyle(color: AppColors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 51,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                onTap: () async {
                  await _repo.signOut();
                  onLogout();
                },
                borderRadius: BorderRadius.circular(15),
                child: const Center(
                  child: Text(
                    'Log Out',
                    style: TextStyle(
                      color: AppColors.red,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 11),
    child: Text(
      label,
      style: const TextStyle(
        color: AppColors.secondary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: ColoredBox(
      color: Colors.white,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.separator),
            children[i],
          ],
        ],
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    this.value,
    this.trailing,
    this.showChevron = false,
    this.onTap,
  });

  final String label;
  final String? value;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: 49,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 16)),
            if (value != null)
              Expanded(
                child: Text(
                  value!,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    color: showChevron ? AppColors.secondary : AppColors.text,
                  ),
                ),
              ),
            if (value == null) const Spacer(),
            ?trailing,
            if (showChevron)
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.chevron_right,
                  size: 21,
                  color: Color(0xFFC7C7CC),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
