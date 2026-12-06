part of 'purchases_bloc.dart';

sealed class PurchasesEvent {
  const PurchasesEvent();
}

final class PurchasesRequested extends PurchasesEvent {
  const PurchasesRequested();
}

final class PurchaseDeleted extends PurchasesEvent {
  const PurchaseDeleted(this.id);
  final String id;
}

final class SearchQueryChanged extends PurchasesEvent {
  const SearchQueryChanged(this.query);
  final String query;
}

final class ActiveOnlyToggled extends PurchasesEvent {
  const ActiveOnlyToggled(this.activeOnly);
  final bool activeOnly;
}

final class SortChanged extends PurchasesEvent {
  const SortChanged(this.sort);
  final PurchaseSort sort;
}
