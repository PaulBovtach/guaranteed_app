import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/purchase.dart';
import '../../../core/repositories/purchase_repository.dart';

// ---- Events ----
sealed class UpdatePurchaseEvent {
  const UpdatePurchaseEvent();
}

final class UpdatePurchaseSubmitted extends UpdatePurchaseEvent {
  const UpdatePurchaseSubmitted(this.purchase);
  final Purchase purchase;
}

// ---- States ----
sealed class UpdatePurchaseState {
  const UpdatePurchaseState();
}

final class PurchaseUpdateInitialState extends UpdatePurchaseState {
  const PurchaseUpdateInitialState();
}

final class PurchaseUpdatingState extends UpdatePurchaseState {
  const PurchaseUpdatingState();
}

final class PurchaseUpdateSuccessState extends UpdatePurchaseState {
  const PurchaseUpdateSuccessState(this.purchase);
  final Purchase purchase;
}

final class PurchaseUpdateErrorState extends UpdatePurchaseState {
  const PurchaseUpdateErrorState(this.message);
  final String message;
}

/// Updates an existing document in `users/{uid}/purchases/{id}`.
class UpdatePurchaseBloc
    extends Bloc<UpdatePurchaseEvent, UpdatePurchaseState> {
  UpdatePurchaseBloc(this._repository)
    : super(const PurchaseUpdateInitialState()) {
    on<UpdatePurchaseSubmitted>(_onSubmitted);
  }

  final PurchaseRepository _repository;

  Future<void> _onSubmitted(
    UpdatePurchaseSubmitted event,
    Emitter<UpdatePurchaseState> emit,
  ) async {
    emit(const PurchaseUpdatingState());
    try {
      final updated = await _repository.update(event.purchase);
      emit(PurchaseUpdateSuccessState(updated));
    } catch (e) {
      emit(PurchaseUpdateErrorState('Failed to update purchase: $e'));
    }
  }
}
