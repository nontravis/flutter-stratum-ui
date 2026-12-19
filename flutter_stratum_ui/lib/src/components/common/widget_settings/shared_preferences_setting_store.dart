import 'package:flutter_stratum_ui/src/components/common/widget_settings/setting_key_codec.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_setting_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The default [StratumWidgetSettingStore], over `shared_preferences`'s
/// `SharedPreferencesAsync`.
///
/// `shared_preferences` backs onto six platform stores: Android
/// `SharedPreferences`, iOS and macOS `NSUserDefaults`, Linux and Windows a
/// JSON settings file, and the web `window.localStorage`. A full web
/// storage quota refuses a write there; this store neither catches nor
/// reports that; the controller does.
final class StratumSharedPreferencesSettingStore
    implements StratumWidgetSettingStore {
  new();

  late final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<Map<String, Object>> read(String prefix) async {
    final keys = await _preferences.getKeys();
    final kept = keys.where((key) => key.startsWith(prefix)).toSet();
    if (kept.isEmpty) return {};
    final values = await _preferences.getAll(allowList: kept);
    return {
      for (final MapEntry(:key, :value) in values.entries)
        if (value != null) key: _typed(value),
    };
  }

  /// [value] as the type it was written as: a platform reads a list of text
  /// back as a list of objects, which no `List<String>` check accepts. An
  /// element that is not text, which only a foreign writer leaves, is dropped.
  static Object _typed(Object value) =>
      value is List ? value.whereType<String>().toList() : value;

  @override
  Future<void> write(String key, Object value) async {
    if (!isSettingValue(value)) {
      throw ArgumentError.value(
        value,
        'value',
        'must be a bool, int, double, String, or List<String>',
      );
    }
    switch (value) {
      case final bool typed:
        await _preferences.setBool(key, typed);
      case final int typed:
        await _preferences.setInt(key, typed);
      case final double typed:
        await _preferences.setDouble(key, typed);
      case final String typed:
        await _preferences.setString(key, typed);
      case final List<String> typed:
        await _preferences.setStringList(key, typed);
    }
  }

  @override
  Future<void> remove(Set<String> keys) async {
    if (keys.isEmpty) return;
    await _preferences.clear(allowList: keys);
  }
}
