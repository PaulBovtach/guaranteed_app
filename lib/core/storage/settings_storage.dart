import 'package:shared_preferences/shared_preferences.dart';

/// Sort order of the purchases list.
enum PurchaseSort { newest, oldest, expiringSoon, name }

/// Persistent user preferences stored on the device via SharedPreferences.
class SettingsStorage {
  SettingsStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _kNotifications = 'settings.notifications';
  static const _kActiveOnly = 'settings.active_only';
  static const _kSort = 'settings.sort';
  static const _kReadAlerts = 'alerts.read_ids';

  static Future<SettingsStorage> create() async =>
      SettingsStorage(await SharedPreferences.getInstance());

  bool get notifications => _prefs.getBool(_kNotifications) ?? true;
  Future<void> setNotifications(bool value) =>
      _prefs.setBool(_kNotifications, value);

  bool get activeOnly => _prefs.getBool(_kActiveOnly) ?? false;
  Future<void> setActiveOnly(bool value) => _prefs.setBool(_kActiveOnly, value);

  PurchaseSort get sort {
    final index = _prefs.getInt(_kSort) ?? 0;
    return PurchaseSort.values[index.clamp(0, PurchaseSort.values.length - 1)];
  }

  Future<void> setSort(PurchaseSort value) =>
      _prefs.setInt(_kSort, value.index);

  Set<String> get readAlertIds =>
      (_prefs.getStringList(_kReadAlerts) ?? const []).toSet();
  Future<void> setReadAlertIds(Set<String> ids) =>
      _prefs.setStringList(_kReadAlerts, ids.toList());

  Future<void> clear() async {
    await _prefs.remove(_kActiveOnly);
    await _prefs.remove(_kSort);
    await _prefs.remove(_kReadAlerts);
  }
}
