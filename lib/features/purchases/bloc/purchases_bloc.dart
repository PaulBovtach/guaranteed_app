import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/purchase.dart';
import '../../../core/repositories/purchase_repository.dart';
import '../../../core/storage/settings_storage.dart';

part 'purchases_event.dart';
part 'purchases_state.dart';

/// Subscribes to the Firestore purchases stream and handles delete,
/// search, filter and sort. Create / update live in their own BLoCs.
/// Filter and sort preferences are persisted in [SettingsStorage].
class PurchasesBloc extends Bloc<PurchasesEvent, PurchasesState> {
  PurchasesBloc(this._repository, this._settings)
    : super(
        PurchasesState(activeOnly: _settings.activeOnly, sort: _settings.sort),
      ) {
    on<PurchasesRequested>(_onRequested, transformer: restartable());
    on<PurchaseDeleted>(_onDeleted);
    on<SearchQueryChanged>((e, emit) => emit(state.copyWith(query: e.query)));
    on<ActiveOnlyToggled>(_onActiveOnly);
    on<SortChanged>(_onSort);
  }

  final PurchaseRepository _repository;
  final SettingsStorage _settings;

  /// Subscribes to realtime Firestore updates; any create/update/delete
  /// (from this or another device) is reflected in the list automatically.
  Future<void> _onRequested(
    PurchasesRequested event,
    Emitter<PurchasesState> emit,
  ) async {
    emit(state.copyWith(status: PurchasesStatus.loading));
    await emit.forEach<List<Purchase>>(
      _repository.watchAll(),
      onData: (items) =>
          state.copyWith(status: PurchasesStatus.success, items: items),
      onError: (e, _) => state.copyWith(
        status: PurchasesStatus.failure,
        error: 'Failed to load purchases: $e',
      ),
    );
  }

  Future<void> _onDeleted(
    PurchaseDeleted event,
    Emitter<PurchasesState> emit,
  ) async {
    emit(state.copyWith(isSaving: true));
    try {
      await _repository.delete(event.id);
      emit(
        state.copyWith(
          isSaving: false,
          items: state.items.where((p) => p.id != event.id).toList(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: 'Failed to delete: $e'));
    }
  }

  Future<void> _onActiveOnly(
    ActiveOnlyToggled event,
    Emitter<PurchasesState> emit,
  ) async {
    emit(state.copyWith(activeOnly: event.activeOnly));
    await _settings.setActiveOnly(event.activeOnly);
  }

  Future<void> _onSort(SortChanged event, Emitter<PurchasesState> emit) async {
    emit(state.copyWith(sort: event.sort));
    await _settings.setSort(event.sort);
  }
}
