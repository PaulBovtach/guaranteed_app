import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/purchase.dart';
import '../../core/storage/settings_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import 'bloc/purchases_bloc.dart';
import 'purchase_details_screen.dart';
import 'purchase_form_screen.dart';

/// "My Purchases" tab: list with search, filter and sort (ListView.separated).
class PurchasesScreen extends StatelessWidget {
  const PurchasesScreen({super.key});

  static const _sortLabels = {
    PurchaseSort.newest: 'Newest first',
    PurchaseSort.oldest: 'Oldest first',
    PurchaseSort.expiringSoon: 'Expiring soon',
    PurchaseSort.name: 'Name (A–Z)',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 16),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'My Purchases',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.1,
                  ),
                ),
              ),
              InkWell(
                onTap: () => Navigator.of(context).push(
                  CupertinoPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => BlocProvider.value(
                      value: context.read<PurchasesBloc>(),
                      child: const PurchaseFormScreen(),
                    ),
                  ),
                ),
                borderRadius: BorderRadius.circular(25),
                child: const CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.blue,
                  child: Icon(Icons.add, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (value) => context.read<PurchasesBloc>().add(
                    SearchQueryChanged(value),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search purchases',
                    hintStyle: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: 16,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.secondary,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFE7E7EA),
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              BlocBuilder<PurchasesBloc, PurchasesState>(
                buildWhen: (p, c) =>
                    p.activeOnly != c.activeOnly || p.sort != c.sort,
                builder: (context, state) {
                  final filtered =
                      state.activeOnly || state.sort != PurchaseSort.newest;
                  return IconButton(
                    tooltip: 'Filter & sort',
                    onPressed: () => _showFilterSheet(context),
                    icon: Icon(
                      Icons.tune,
                      color: filtered ? AppColors.blue : AppColors.secondary,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocConsumer<PurchasesBloc, PurchasesState>(
            listenWhen: (p, c) => c.error != null && p.error != c.error,
            listener: (context, state) => ScaffoldMessenger.of(context)
                .showSnackBar(
                  SnackBar(
                    content: Text(state.error!),
                    backgroundColor: AppColors.red,
                  ),
                ),
            builder: (context, state) {
              if (state.status == PurchasesStatus.loading ||
                  state.status == PurchasesStatus.initial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.status == PurchasesStatus.failure) {
                return Center(
                  child: TextButton(
                    onPressed: () => context.read<PurchasesBloc>().add(
                      const PurchasesRequested(),
                    ),
                    child: const Text('Failed to load. Tap to retry'),
                  ),
                );
              }
              final shown = state.visible;
              return RefreshIndicator(
                onRefresh: () async {
                  final bloc = context.read<PurchasesBloc>()
                    ..add(const PurchasesRequested());
                  await bloc.stream.firstWhere(
                    (s) => s.status != PurchasesStatus.loading,
                  );
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  itemCount: shown.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(4, 19, 4, 0),
                        child: Text(
                          '${shown.length} ITEMS'
                          '${state.activeOnly ? ' · ACTIVE ONLY' : ''}',
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }
                    final purchase = shown[index - 1];
                    return _PurchaseCard(
                      purchase: purchase,
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<PurchasesBloc>(),
                            child: PurchaseDetailsScreen(id: purchase.id),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showFilterSheet(BuildContext context) {
    final bloc = context.read<PurchasesBloc>();
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: BlocBuilder<PurchasesBloc, PurchasesState>(
          builder: (context, state) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'Filter & Sort',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                SwitchListTile.adaptive(
                  title: const Text('Only active warranties'),
                  value: state.activeOnly,
                  onChanged: (v) => bloc.add(ActiveOnlyToggled(v)),
                ),
                const Divider(height: 1),
                RadioGroup<PurchaseSort>(
                  groupValue: state.sort,
                  onChanged: (v) {
                    if (v != null) bloc.add(SortChanged(v));
                  },
                  child: Column(
                    children: [
                      for (final entry in _sortLabels.entries)
                        RadioListTile<PurchaseSort>(
                          title: Text(entry.value),
                          value: entry.key,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PurchaseCard extends StatelessWidget {
  const _PurchaseCard({required this.purchase, required this.onTap});

  final Purchase purchase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: purchase.category.background,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  purchase.category.icon,
                  color: purchase.category.color,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      purchase.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Purchased ${formatDate(purchase.purchaseDate)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: purchase.isActive
                            ? AppColors.greenBackground
                            : AppColors.redBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: purchase.isActive
                                  ? AppColors.green
                                  : AppColors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            purchase.isActive ? 'Active' : 'Expired',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: purchase.isActive
                                  ? AppColors.green
                                  : AppColors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFFC7C7CC),
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
