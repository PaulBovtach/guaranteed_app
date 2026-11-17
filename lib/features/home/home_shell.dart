import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../auth/login_screen.dart';
import '../profile/profile_screen.dart';
import 'purchases_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    this.name = 'Jordan Doe',
    this.email = 'jordan.doe@icloud.com',
    this.photoURL,
  });

  final String name;
  final String email;
  final String? photoURL;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  late String _name = widget.name;
  late final String _email = widget.email;
  late String? _photoURL = widget.photoURL;
  bool _notifications = true;

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      CupertinoPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: [
            const PurchasesScreen(),
            ProfileScreen(
              name: _name,
              email: _email,
              photoURL: _photoURL,
              notifications: _notifications,
              onNameChanged: (value) => setState(() => _name = value),
              onPhotoChanged: (value) => setState(() => _photoURL = value),
              onNotificationsChanged: (value) =>
                  setState(() => _notifications = value),
              onLogout: _logout,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 63,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.separator)),
          ),
          child: Row(
            children: [
              _navItem(0, Icons.shopping_bag_outlined, 'Purchases'),
              Expanded(
                child: InkWell(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Alerts are available in a later lab.'),
                    ),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 25,
                        color: AppColors.secondary,
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Alerts',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _navItem(1, Icons.person_outline, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = _tab == index;
    final color = selected ? AppColors.blue : AppColors.secondary;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 25, color: color),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: color)),
          ],
        ),
      ),
    );
  }
}
