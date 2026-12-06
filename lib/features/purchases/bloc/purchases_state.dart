part of 'purchases_bloc.dart';

enum PurchasesStatus { initial, loading, success, failure }

class PurchasesState {
  const PurchasesState({
    this.status = PurchasesStatus.initial,
    this.items = const [],
    this.query = '',
    this.activeOnly = false,
    this.sort = PurchaseSort.newest,
    this.isSaving = false,
    this.error,
  });

  final PurchasesStatus status;
  final List<Purchase> items;
  final String query;
  final bool activeOnly;
  final PurchaseSort sort;

  /// True while create / update / delete is in progress.
  final bool isSaving;
  final String? error;

  /// Items after search, filter and sort — what the list shows.
  List<Purchase> get visible {
    final q = query.trim().toLowerCase();
    final result = items
        .where((p) => q.isEmpty || p.name.toLowerCase().contains(q))
        .where((p) => !activeOnly || p.isActive)
        .toList();
    switch (sort) {
      case PurchaseSort.newest:
        result.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
      case PurchaseSort.oldest:
        result.sort((a, b) => a.purchaseDate.compareTo(b.purchaseDate));
      case PurchaseSort.expiringSoon:
        result.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
      case PurchaseSort.name:
        result.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }
    return result;
  }

  Purchase? byId(String id) {
    for (final p in items) {
      if (p.id == id) return p;
    }
    return null;
  }

  PurchasesState copyWith({
    PurchasesStatus? status,
    List<Purchase>? items,
    String? query,
    bool? activeOnly,
    PurchaseSort? sort,
    bool? isSaving,
    String? error,
  }) => PurchasesState(
    status: status ?? this.status,
    items: items ?? this.items,
    query: query ?? this.query,
    activeOnly: activeOnly ?? this.activeOnly,
    sort: sort ?? this.sort,
    isSaving: isSaving ?? this.isSaving,
    error: error,
  );
}
