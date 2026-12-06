import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/purchase.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import 'bloc/purchases_bloc.dart';
import 'purchase_form_screen.dart';

/// Purchase details (Read) with Edit and Delete actions.
class PurchaseDetailsScreen extends StatelessWidget {
  const PurchaseDetailsScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PurchasesBloc, PurchasesState>(
      // After a successful delete the item disappears -> close the screen.
      listenWhen: (p, c) => p.byId(id) != null && c.byId(id) == null,
      listener: (context, state) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Purchase deleted')));
      },
      builder: (context, state) {
        final purchase = state.byId(id);
        if (purchase == null) {
          return const Scaffold(body: SizedBox.shrink());
        }
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.background,
            title: Text(
              purchase.name,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            actions: [
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline, color: AppColors.red),
                onPressed: state.isSaving
                    ? null
                    : () => _confirmDelete(context, purchase),
              ),
            ],
          ),
          body: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _ReceiptPlaceholder(url: purchase.receiptUrl),
                  const SizedBox(height: 14),
                  _WarrantyCard(purchase: purchase),
                  const SizedBox(height: 14),
                  _InfoGroup(
                    rows: [
                      ('Store', purchase.store),
                      ('Purchase Date', formatDate(purchase.purchaseDate)),
                      (
                        'Warranty Duration',
                        formatWarranty(purchase.warrantyMonths),
                      ),
                      ('Expiration Date', formatDate(purchase.expirationDate)),
                      ('Category', purchase.category.label),
                      ('Price', formatPrice(purchase.price)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFE6F0FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).push(
                        CupertinoPageRoute(
                          fullscreenDialog: true,
                          builder: (_) => BlocProvider.value(
                            value: context.read<PurchasesBloc>(),
                            child: PurchaseFormScreen(initial: purchase),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text(
                        'Edit',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (state.isSaving)
                const ColoredBox(
                  color: Color(0x33000000),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Purchase purchase) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Delete purchase?'),
        content: Text('"${purchase.name}" will be removed permanently.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<PurchasesBloc>().add(PurchaseDeleted(purchase.id));
    }
  }
}

class _ReceiptPlaceholder extends StatelessWidget {
  const _ReceiptPlaceholder({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          url!,
          height: 220,
          fit: BoxFit.cover,
          loadingBuilder: (_, child, progress) => progress == null
              ? child
              : const SizedBox(
                  height: 220,
                  child: Center(child: CircularProgressIndicator()),
                ),
        ),
      );
    }
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.background,
            child: Icon(
              Icons.receipt_long_outlined,
              color: AppColors.secondary,
            ),
          ),
          SizedBox(height: 10),
          Text('Scanned Receipt', style: TextStyle(fontSize: 15)),
          SizedBox(height: 4),
          Text(
            'No receipt photo — add one in Edit',
            style: TextStyle(fontSize: 12, color: AppColors.secondary),
          ),
        ],
      ),
    );
  }
}

class _WarrantyCard extends StatelessWidget {
  const _WarrantyCard({required this.purchase});

  final Purchase purchase;

  @override
  Widget build(BuildContext context) {
    final days = purchase.daysLeft();
    final active = days >= 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: active ? AppColors.blue : AppColors.red,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active ? '$days' : 'Expired',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      active
                          ? 'days until warranty expires'
                          : '${-days} days ago',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.shield, color: Colors.white70, size: 34),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: purchase.progress,
              minHeight: 6,
              backgroundColor: Colors.white30,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDate(purchase.purchaseDate),
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                formatDate(purchase.expirationDate),
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoGroup extends StatelessWidget {
  const _InfoGroup({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.separator),
              SizedBox(
                height: 46,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(rows[i].$1, style: const TextStyle(fontSize: 15)),
                      const Spacer(),
                      Text(
                        rows[i].$2,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
