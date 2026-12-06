import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/settings_storage.dart';

class SettingsState {
  const SettingsState({required this.notifications});
  final bool notifications;
}

/// App preferences persisted with SharedPreferences.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._storage)
    : super(SettingsState(notifications: _storage.notifications));

  final SettingsStorage _storage;

  Future<void> toggleNotifications(bool value) async {
    emit(SettingsState(notifications: value));
    await _storage.setNotifications(value);
  }
}
