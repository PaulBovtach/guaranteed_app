import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/purchase.dart';
import '../../../core/repositories/purchase_repository.dart';

// ---- Events ----
sealed class CreatePurchaseEvent {
  const CreatePurchaseEvent();
}

final class CreatePurchaseSubmitted extends CreatePurchaseEvent {
  const CreatePurchaseSubmitted(this.purchase);
  final Purchase purchase;
}

// ---- States ----
sealed class CreatePurchaseState {
  const CreatePurchaseState();
}

final class PurchaseCreateInitialState extends CreatePurchaseState {
  const PurchaseCreateInitialState();
}

final class PurchaseCreatingState extends CreatePurchaseState {
  const PurchaseCreatingState();
}

final class PurchaseCreateSuccessState extends CreatePurchaseState {
  const PurchaseCreateSuccessState(this.purchase);
  final Purchase purchase;
}

final class PurchaseCreateErrorState extends CreatePurchaseState {
  const PurchaseCreateErrorState(this.message);
  final String message;
}

/// Creates a new document in `users/{uid}/purchases`.
class CreatePurchaseBloc
    extends Bloc<CreatePurchaseEvent, CreatePurchaseState> {
  CreatePurchaseBloc(this._repository)
    : super(const PurchaseCreateInitialState()) {
    on<CreatePurchaseSubmitted>(_onSubmitted);
  }

  final PurchaseRepository _repository;

  Future<void> _onSubmitted(
    CreatePurchaseSubmitted event,
    Emitter<CreatePurchaseState> emit,
  ) async {
    emit(const PurchaseCreatingState());
    try {
      final created = await _repository.create(event.purchase);
      emit(PurchaseCreateSuccessState(created));
    } catch (e) {
      emit(PurchaseCreateErrorState('Failed to add purchase: $e'));
    }
  }
}
