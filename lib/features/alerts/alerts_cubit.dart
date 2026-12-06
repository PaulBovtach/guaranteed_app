import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/settings_storage.dart';

/// Keeps ids of alerts the user has already read (persisted on device).
class AlertsCubit extends Cubit<Set<String>> {
  AlertsCubit(this._storage) : super(_storage.readAlertIds);

  final SettingsStorage _storage;

  Future<void> markRead(String id) async {
    final next = {...state, id};
    emit(next);
    await _storage.setReadAlertIds(next);
  }

  Future<void> markAllRead(Iterable<String> ids) async {
    final next = {...state, ...ids};
    emit(next);
    await _storage.setReadAlertIds(next);
  }
}
