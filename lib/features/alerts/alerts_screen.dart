import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/warranty_alert.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../purchases/bloc/purchases_bloc.dart';
import '../purchases/purchase_details_screen.dart';
import '../settings/settings_cubit.dart';
import 'alerts_cubit.dart';

/// Warranty reminders built from the purchases list (CustomScrollView + Slivers).
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  /// Warranties that expired or expire within the next 60 days.
  static List<WarrantyAlert> buildAlerts(PurchasesState state) {
    final alerts = <WarrantyAlert>[];
    for (final p in state.items) {
      final days = p.daysLeft();
      if (days < 0) {
        alerts.add(WarrantyAlert(purchase: p, kind: AlertKind.expired));
      } else if (days <= 14) {
        alerts.add(WarrantyAlert(purchase: p, kind: AlertKind.expiresSoon));
      } else if (days <= 60) {
        alerts.add(WarrantyAlert(purchase: p, kind: AlertKind.upcoming));
      }
    }
    alerts.sort(
      (a, b) => a.purchase.daysLeft().compareTo(b.purchase.daysLeft()),
    );
    return alerts;
  }

  @override
  Widget build(BuildContext context) {
    final alerts = buildAlerts(context.watch<PurchasesBloc>().state);
    final read = context.watch<AlertsCubit>().state;
    final notificationsOn = context.watch<SettingsCubit>().state.notifications;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          expandedHeight: 80,
          flexibleSpace: const FlexibleSpaceBar(
            centerTitle: false,
            titlePadding: EdgeInsets.only(left: 16, bottom: 10),
            title: Text(
              'Alerts',
              style: TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.w700,
                fontSize: 26,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: alerts.isEmpty
                  ? null
                  : () => context.read<AlertsCubit>().markAllRead(
                      alerts.map((a) => a.purchase.id),
                    ),
              child: const Text('Clear All'),
            ),
          ],
        ),
        if (!notificationsOn)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                'Push notifications are turned off in Profile settings.',
                style: TextStyle(color: AppColors.secondary, fontSize: 13),
              ),
            ),
          ),
        if (alerts.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                'No warranty alerts',
                style: TextStyle(color: AppColors.secondary),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverList.separated(
              itemCount: alerts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _AlertTile(
                alert: alerts[i],
                unread: !read.contains(alerts[i].purchase.id),
              ),
            ),
          ),
      ],
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert, required this.unread});

  final WarrantyAlert alert;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final (icon, color, background) = switch (alert.kind) {
      AlertKind.expiresSoon => (
        Icons.warning_amber_rounded,
        const Color(0xFFFF9500),
        const Color(0xFFFFF0D9),
      ),
      AlertKind.upcoming => (
        Icons.notifications,
        AppColors.blue,
        const Color(0xFFE6F0FF),
      ),
      AlertKind.expired => (
        Icons.cancel,
        AppColors.red,
        AppColors.redBackground,
      ),
    };
    final p = alert.purchase;
    final subtitle = alert.kind == AlertKind.expired
        ? 'Expired on ${formatDate(p.expirationDate)}'
        : 'Expires on ${formatDate(p.expirationDate)} · Tap to view details';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          context.read<AlertsCubit>().markRead(p.id);
          Navigator.of(context).push(
            CupertinoPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<PurchasesBloc>(),
                child: PurchaseDetailsScreen(id: p.id),
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: background,
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (unread)
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 4),
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: AppColors.blue,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
