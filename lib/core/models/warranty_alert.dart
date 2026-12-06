import 'purchase.dart';

enum AlertKind { expiresSoon, upcoming, expired }

/// Reminder about a warranty, derived from a [Purchase].
class WarrantyAlert {
  const WarrantyAlert({required this.purchase, required this.kind});

  final Purchase purchase;
  final AlertKind kind;

  String get title => switch (kind) {
    AlertKind.expired => 'Your ${purchase.name} warranty has expired',
    _ =>
      'Your ${purchase.name} warranty expires in ${purchase.daysLeft()} days',
  };
}
