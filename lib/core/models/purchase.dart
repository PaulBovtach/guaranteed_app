import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Category of a purchase; defines the icon and colours of the list tile.
enum PurchaseCategory {
  electronics(
    'Electronics',
    Icons.laptop_mac,
    Color(0xFF007AFF),
    Color(0xFFE6F0FF),
  ),
  phones('Phones', Icons.phone_iphone, Color(0xFF8A43EE), Color(0xFFF1E7FA)),
  audio('Audio', Icons.headphones, Color(0xFFFF3B30), Color(0xFFFDEBEB)),
  appliances(
    'Appliances',
    Icons.local_laundry_service,
    Color(0xFF007AFF),
    Color(0xFFE6F0FF),
  ),
  home('Home', Icons.cleaning_services, Color(0xFFFF9500), Color(0xFFFFF0D9)),
  furniture('Furniture', Icons.chair_alt, Color(0xFFFF3B30), Color(0xFFFDEBEB));

  const PurchaseCategory(this.label, this.icon, this.color, this.background);

  final String label;
  final IconData icon;
  final Color color;
  final Color background;
}

/// Purchase with warranty information (main CRUD entity of the app).
class Purchase {
  const Purchase({
    required this.id,
    required this.name,
    required this.store,
    required this.purchaseDate,
    required this.warrantyMonths,
    required this.category,
    required this.price,
    this.receiptUrl,
  });

  final String id;
  final String name;
  final String store;
  final DateTime purchaseDate;
  final int warrantyMonths;
  final PurchaseCategory category;
  final double price;

  /// Public URL of the receipt photo in Supabase Storage.
  final String? receiptUrl;

  DateTime get expirationDate => DateTime(
    purchaseDate.year,
    purchaseDate.month + warrantyMonths,
    purchaseDate.day,
  );

  int daysLeft([DateTime? now]) =>
      expirationDate.difference(now ?? DateTime.now()).inDays;

  bool get isActive => daysLeft() >= 0;

  /// Fraction of the warranty period that has already passed (0..1).
  double get progress {
    final total = expirationDate.difference(purchaseDate).inDays;
    if (total <= 0) return 1;
    final passed = DateTime.now().difference(purchaseDate).inDays;
    return (passed / total).clamp(0.0, 1.0);
  }

  Purchase copyWith({
    String? name,
    String? store,
    DateTime? purchaseDate,
    int? warrantyMonths,
    PurchaseCategory? category,
    double? price,
    String? receiptUrl,
  }) => Purchase(
    id: id,
    name: name ?? this.name,
    store: store ?? this.store,
    purchaseDate: purchaseDate ?? this.purchaseDate,
    warrantyMonths: warrantyMonths ?? this.warrantyMonths,
    category: category ?? this.category,
    price: price ?? this.price,
    receiptUrl: receiptUrl ?? this.receiptUrl,
  );

  /// Firestore document -> model (users/{uid}/purchases/{id}).
  factory Purchase.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Purchase(
      id: doc.id,
      name: d['name'] as String? ?? '',
      store: d['store'] as String? ?? '',
      purchaseDate:
          (d['purchaseDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      warrantyMonths: (d['warrantyMonths'] as num?)?.toInt() ?? 12,
      category: PurchaseCategory.values.firstWhere(
        (c) => c.name == d['category'],
        orElse: () => PurchaseCategory.electronics,
      ),
      price: (d['price'] as num?)?.toDouble() ?? 0,
      receiptUrl: d['receiptUrl'] as String?,
    );
  }

  /// Model -> Firestore fields (id is the document id, not a field).
  Map<String, dynamic> toFirestore() => {
    'name': name,
    'store': store,
    'purchaseDate': Timestamp.fromDate(purchaseDate),
    'expirationDate': Timestamp.fromDate(expirationDate),
    'warrantyMonths': warrantyMonths,
    'category': category.name,
    'price': price,
    'receiptUrl': receiptUrl,
  };
}
