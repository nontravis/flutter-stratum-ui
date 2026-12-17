import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/hardware_keyboard_presence.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_choices.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_scope.dart';

/// Holds the app's shortcut setup for every scope below it: the app's
/// overrides, the EndUser's choices, and whether the caps show.
///
/// The choices are kept in the widget settings above it, else in memory
/// while it stays mounted. With no setup above a scope, no override applies,
/// the caps show as under [StratumShortcutHintVisibility.auto], and the
/// outermost scope keeps the choices in memory.
@internal
class ShortcutSetup extends StatefulWidget {
  const new({
    super.key,
    required this.overrides,
    this.hintVisibility = .auto,
    required this.child,
  });

  /// The override of each shortcut id; an id no scope declares waits unused.
  final Map<String, StratumShortcutOverride> overrides;

  final StratumShortcutHintVisibility hintVisibility;

  final Widget child;

  /// The overrides above [context], else none; [context] depends on them.
  static Map<String, StratumShortcutOverride> overridesOf(
    BuildContext context,
  ) => _scopeOf(context)?.overrides ?? const {};

  /// The EndUser's choices a setup or a scope above [context] publishes,
  /// else null; [context] depends on them.
  static StratumShortcutChoices? maybeChoicesOf(BuildContext context) =>
      _scopeOf(context)?.choices;

  /// Whether the caps show, as a setup or a scope above [context] publishes
  /// it, else null; [context] depends on it.
  static bool? maybeShowsHintsOf(BuildContext context) =>
      _scopeOf(context)?.showsHints;

  static ShortcutSetupScope? _scopeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShortcutSetupScope>();

  @override
  State<ShortcutSetup> createState() => _ShortcutSetupState();
}

class _ShortcutSetupState extends State<ShortcutSetup> {
  final StratumShortcutChoices _choices = StratumShortcutChoices();

  final HardwareKeyboardPresence _presence = .instance;

  @override
  void initState() {
    super.initState();
    _follow(widget.hintVisibility);
  }

  @override
  void didUpdateWidget(ShortcutSetup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hintVisibility == oldWidget.hintVisibility) return;
    _unfollow(oldWidget.hintVisibility);
    _follow(widget.hintVisibility);
  }

  /// Follows the keyboard while [visibility] depends on it.
  void _follow(StratumShortcutHintVisibility visibility) {
    if (visibility == .auto) _presence.addListener(_onPresenceChanged);
  }

  void _unfollow(StratumShortcutHintVisibility visibility) {
    if (visibility == .auto) _presence.removeListener(_onPresenceChanged);
  }

  void _onPresenceChanged() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _choices.settings = StratumWidgetSettings.maybeControllerOf(context);
  }

  @override
  void dispose() {
    _unfollow(widget.hintVisibility);
    _choices.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ShortcutSetupScope(
    overrides: widget.overrides,
    choices: _choices,
    showsHints: _presence.showsHintsUnder(widget.hintVisibility),
    child: widget.child,
  );
}

/// Publishes the overrides, the EndUser's choices, and whether the caps show
/// to the scopes below.
@internal
class ShortcutSetupScope extends InheritedWidget {
  const new({
    super.key,
    required this.overrides,
    required this.choices,
    required this.showsHints,
    required super.child,
  });

  final Map<String, StratumShortcutOverride> overrides;

  final StratumShortcutChoices choices;

  final bool showsHints;

  @override
  bool updateShouldNotify(ShortcutSetupScope oldWidget) =>
      choices != oldWidget.choices ||
      showsHints != oldWidget.showsHints ||
      !mapEquals(overrides, oldWidget.overrides);
}
