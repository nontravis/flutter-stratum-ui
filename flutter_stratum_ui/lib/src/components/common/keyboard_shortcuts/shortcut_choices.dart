import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/reserved_web_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_choice_result.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/setting_key_codec.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_setting_box.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_controller.dart';

/// The EndUser's own keys for each shortcut id, which win over the app's
/// overrides and the declared keys; an app's settings screen calls it.
///
/// Kept through the app's widget settings, so a choice holds after a
/// restart, follows a user switch, and goes with a reset of all settings or
/// of an id in the `stratum.keyboard_shortcuts` namespace. A store failure
/// keeps the choice for the session and reports as every widget setting
/// does. With no widget settings set up, the choices last while the app's
/// shortcut setup, else the outermost scope, stays mounted.
final class StratumShortcutChoices extends ChangeNotifier {
  @internal
  new();

  /// The choices the scopes above [context] bind; with no scope or setup
  /// above, ones that change no shortcut. [context] depends on them.
  static StratumShortcutChoices of(BuildContext context) =>
      ShortcutSetup.maybeChoicesOf(context) ?? StratumShortcutChoices();

  static const String _namespace = 'stratum.keyboard_shortcuts';

  /// The one stored name of a choice: its key codes, none when off.
  static const String _keysName = 'keys';

  StratumWidgetSettingsController? _settings;

  /// The key codes of each id's choice while no widget settings are set
  /// up; an empty list turns the shortcut off.
  final Map<String, List<String>> _memory = {};

  /// The links of the mounted scopes that bind these choices.
  final Set<ShortcutLink> _scopes = {};

  /// The widget settings the choices are kept in; null keeps them in memory.
  ///
  /// Settings never arrive after a setup starts in memory: with none above,
  /// the setup holds no dependency that could bring them.
  @internal
  set settings(StratumWidgetSettingsController? settings) {
    if (settings == _settings) return;
    _settings?.removeListener(_onSettingsChanged);
    settings?.addListener(_onSettingsChanged);
    _settings = settings;
    notifyListeners();
  }

  @override
  void dispose() {
    _settings?.removeListener(_onSettingsChanged);
    super.dispose();
  }

  /// Binds [keys] to the shortcut [id] in place of its keys, unless they are
  /// invalid, reserved, or taken; the result says which. Completes once the
  /// choice is stored.
  ///
  /// Refuses keys with no key, or more than one, besides the modifiers. On
  /// the web, refuses command or control plus W, T, N, or Q. Refuses keys
  /// another shortcut holds in a mounted scope that declares [id], or in a
  /// scope above or below it; a scope not mounted yet, such as one of a
  /// screen never opened, cannot be checked. A refusal keeps the old keys.
  Future<StratumShortcutChoiceResult> setKeys(
    String id,
    List<StratumKey> keys,
  ) async {
    if (keys.where((key) => !key.isModifier).length != 1) {
      return const StratumShortcutChoiceResult.invalid();
    }
    final reserved = reservedWebKey(keys);
    if (reserved != null) return StratumShortcutChoiceResult.reserved(reserved);
    final otherId = shortcutHoldingKeys(id, keys, _scopes);
    if (otherId != null) return StratumShortcutChoiceResult.taken(otherId);
    await _write(id, [for (final key in keys) key.storageCode()]);
    return const StratumShortcutChoiceResult.done();
  }

  /// Turns the shortcut [id] off: its keys run nothing and its caps hide.
  /// Completes once the choice is stored.
  Future<void> turnOff(String id) => _write(id, const []);

  /// Drops the choice for [id], so the app's override or the declared keys
  /// bind again, and a shortcut turned off runs again. Completes once the
  /// choice is removed.
  Future<void> reset(String id) async {
    final settings = _settings;
    if (settings != null) return settings.resetId(_namespace, id);
    if (_memory.remove(id) != null) notifyListeners();
  }

  /// The choice for [id] as an override, else null; a stored value that
  /// names no valid keys counts as no choice.
  @internal
  StratumShortcutOverride? choiceOf(String id) {
    final settings = _settings;
    final codes = settings == null
        ? _memory[id]
        : _partOf(settings, id).getStringList(_keysName);
    if (codes == null) return null;
    if (codes.isEmpty) return const StratumShortcutOverride.off();
    return _decoded(codes);
  }

  /// Counts [link] among the scopes a taken check reads.
  @internal
  void attachScope(ShortcutLink link) => _scopes.add(link);

  /// Stops counting [link] among the scopes a taken check reads.
  @internal
  void detachScope(ShortcutLink link) => _scopes.remove(link);

  Future<void> _write(String id, List<String> codes) async {
    final settings = _settings;
    if (settings != null) {
      return _partOf(settings, id).setStringList(_keysName, codes);
    }
    _memory[id] = codes;
    notifyListeners();
  }

  /// Tells the scopes when a write, a reset, or a user switch reached a
  /// choice.
  void _onSettingsChanged() {
    final changed = _settings?.changedKeys;
    final prefix = logicalNamespacePrefix(_namespace);
    if (changed != null && !changed.any((key) => key.startsWith(prefix))) {
      return;
    }
    notifyListeners();
  }

  static StratumWidgetSettingPart _partOf(
    StratumWidgetSettingsController settings,
    String id,
  ) => settings.box(_namespace).id(id);

  /// [codes] as an override binding their keys; null unless every code names
  /// a key and exactly one is not a modifier.
  static StratumShortcutOverride? _decoded(List<String> codes) {
    final keys = [for (final code in codes) StratumKey.fromStorageCode(code)]
        .nonNulls
        .toList();
    final isValid =
        keys.length == codes.length &&
        keys.where((key) => !key.isModifier).length == 1;
    return isValid ? StratumShortcutOverride.keys(keys) : null;
  }
}
