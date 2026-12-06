import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/app_user.dart';
import '../../core/repositories/auth_repository.dart';
import '../../core/repositories/purchase_repository.dart';
import '../../core/repositories/storage_repository.dart';
import '../../core/repositories/user_repository.dart';
import '../../core/storage/settings_storage.dart';
import '../../core/theme/app_colors.dart';
import '../alerts/alerts_cubit.dart';
import '../alerts/alerts_screen.dart';
import '../profile/cubit/profile_cubit.dart';
import '../profile/profile_screen.dart';
import '../purchases/bloc/purchases_bloc.dart';
import '../purchases/purchases_screen.dart';
import '../settings/settings_cubit.dart';

/// Main screen with the bottom tab bar. Provides per-session BLoCs.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsStorage>();
    // Keep the users/{uid} profile document in sync with Firebase Auth.
    context.read<UserRepository>().saveProfile(user).ignore();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              PurchasesBloc(context.read<PurchaseRepository>(), settings)
                ..add(const PurchasesRequested()),
        ),
        BlocProvider(
          create: (context) => ProfileCubit(
            context.read<AuthRepository>(),
            initialUser: user,
            storage: context.read<StorageRepository>(),
            users: context.read<UserRepository>(),
          )..load(),
        ),
        BlocProvider(create: (_) => SettingsCubit(settings)),
        BlocProvider(create: (_) => AlertsCubit(settings)),
      ],
      child: const _HomeTabs(),
    );
  }
}

class _HomeTabs extends StatefulWidget {
  const _HomeTabs();

  @override
  State<_HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<_HomeTabs> {
  // Ephemeral state: selected tab lives only in this widget.
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: const [PurchasesScreen(), AlertsScreen(), ProfileScreen()],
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
              _navItem(1, Icons.notifications_none, 'Alerts'),
              _navItem(2, Icons.person_outline, 'Profile'),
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
