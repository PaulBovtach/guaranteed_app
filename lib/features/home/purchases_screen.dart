import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  String _query = '';

  static const _purchases = [
    _Purchase(
      'MacBook Pro 14"',
      'Purchased Mar 12, 2024',
      Icons.laptop_mac,
      AppColors.blue,
      Color(0xFFE6F0FF),
      true,
    ),
    _Purchase(
      'iPhone 15 Pro',
      'Purchased Sep 22, 2023',
      Icons.phone_iphone,
      Color(0xFF8A43EE),
      Color(0xFFF1E7FA),
      true,
    ),
    _Purchase(
      'Sony WH-1000XM5',
      'Purchased Jan 5, 2022',
      Icons.headphones,
      AppColors.red,
      Color(0xFFFDEBEB),
      false,
    ),
    _Purchase(
      'Samsung Washing Machine',
      'Purchased Jun 30, 2023',
      Icons.local_laundry_service,
      AppColors.blue,
      Color(0xFFE6F0FF),
      true,
    ),
    _Purchase(
      'Dyson V15 Vacuum',
      'Purchased Nov 18, 2023',
      Icons.cleaning_services,
      Color(0xFFFF9500),
      Color(0xFFFFF0D9),
      true,
    ),
    _Purchase(
      'Herman Miller Office Chair',
      'Purchased Feb 14, 2021',
      Icons.chair_alt,
      AppColors.red,
      Color(0xFFFDEBEB),
      false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final shown = _purchases
        .where((item) => item.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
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
                onTap: () => _later(context),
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
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search purchases',
              hintStyle: const TextStyle(
                color: AppColors.secondary,
                fontSize: 16,
              ),
              prefixIcon: const Icon(Icons.search, color: AppColors.secondary),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 19, 20, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${shown.length} ITEMS',
              style: const TextStyle(
                color: AppColors.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _PurchaseCard(
              purchase: shown[index],
              onTap: () => _later(context),
            ),
          ),
        ),
      ],
    );
  }

  void _later(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Purchase details are available in a later lab.'),
      ),
    );
  }
}

class _Purchase {
  const _Purchase(
    this.name,
    this.date,
    this.icon,
    this.iconColor,
    this.iconBackground,
    this.active,
  );

  final String name;
  final String date;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final bool active;
}

class _PurchaseCard extends StatelessWidget {
  const _PurchaseCard({required this.purchase, required this.onTap});

  final _Purchase purchase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: purchase.iconBackground,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    purchase.icon,
                    color: purchase.iconColor,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      const SizedBox(height: 5),
                      Text(
                        purchase.date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: purchase.active
                        ? AppColors.greenBackground
                        : AppColors.redBackground,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: purchase.active
                              ? AppColors.green
                              : AppColors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        purchase.active ? 'Active' : 'Expired',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: purchase.active
                              ? AppColors.green
                              : AppColors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFFC7C7CC),
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
