import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/hardware_keyboard_presence.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/reserved_web_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/scopes_off_focus_path.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_choices.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_press.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';

/// Runs each of [shortcuts] once when its keys are pressed while [child]
/// shows, wherever the focus sits.
///
/// Put one above the app's navigator for app-wide shortcuts and one around a
/// screen for that screen's. A key the focused widgets leave unhandled goes, in
/// order, to the scopes on the current route the focus sits in, nearest first;
/// then to every other shown scope on that route, innermost first (deepest
/// first, in tree order among equals), each walking out through the scopes
/// around it not yet tried; then to the scopes above every route, nearest
/// first. The first that declares the keys decides, and a disabled shortcut
/// stops every later scope, so one press runs at most one shortcut. A scope
/// hidden while mounted, under a `Visibility`, `IndexedStack`, `Offstage`,
/// `TickerMode`, or `ExcludeFocus`, runs nothing unless the focus sits inside
/// it. A scope on a route another route covers runs nothing. An open menu stays
/// under the scope of the widget that opened it and closes after a shortcut
/// runs; a modal route sits outside the screen's scope. A focused text field
/// keeps each key it types or handles itself, Enter and Tab included. The
/// EndUser's choice for a shortcut's id, else the app's override, replaces its
/// keys or turns it off. Two shortcuts with equal keys in one scope, the
/// override applied, fail an assert; a release build, or an EndUser choice,
/// runs the one declared last. Two shortcuts with one id fail an assert too. On
/// the web, command or control plus W, T, N, or Q fails an assert, and a
/// release build binds nothing for it.
class StratumShortcutScope extends StatefulWidget {
  /// Declares [shortcuts] for [child].
  const new({
    super.key,
    required this.shortcuts,
    required this.child,
    @visibleForTesting this.debugSkipsEqualKeysCheck = false,
    @visibleForTesting this.debugSkipsReservedKeysCheck = false,
  });

  /// The shortcuts this scope runs, each id unique within it.
  final List<StratumKeyboardShortcut> shortcuts;

  final Widget child;

  /// Skips the equal-keys assert, so a test can reach the release behavior.
  final bool debugSkipsEqualKeysCheck;

  /// Skips the reserved-web-key assert, so a test can reach the release
  /// behavior.
  final bool debugSkipsReservedKeysCheck;

  @override
  State<StratumShortcutScope> createState() => _StratumShortcutScopeState();
}

class _StratumShortcutScopeState extends State<StratumShortcutScope> {
  late final ShortcutLink _link;

  /// Wraps [StratumShortcutScope.child], so the keys reach the scope on the
  /// focus path or off it.
  late final FocusNode _node = FocusNode(
    debugLabel: 'StratumShortcutScope',
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) => ScopesOffFocusPath.handleOnFocusPath(
      _link,
      event,
      isAboveRoutes: _route == null,
    ),
  );

  /// The route this scope shows on; null above every navigator.
  ModalRoute<Object?>? _route;

  /// Whether no `Visibility` or `TickerMode` above hides this scope.
  bool _isShownByAncestors = true;

  /// The EndUser's choices this scope binds and listens to.
  StratumShortcutChoices? _choices;

  /// The choices this scope keeps in memory while no setup or scope above
  /// publishes any.
  StratumShortcutChoices? _ownChoices;

  /// Whether this scope follows the keyboard itself, as no setup or scope
  /// above publishes whether the caps show.
  bool _followsPresence = false;

  /// The declared shortcuts as the EndUser's choices and the app's overrides
  /// leave them, the ones turned off dropped; set at each build.
  List<StratumKeyboardShortcut> _shortcuts = const [];

  @override
  void initState() {
    super.initState();
    _link = ShortcutLink.scope(
      parent: () => mounted ? ShortcutLinkScope.read(context) : null,
      shortcuts: () => _shortcuts,
      declares: (id) => widget.shortcuts.any((shortcut) => shortcut.id == id),
    );
    ScopesOffFocusPath.add(
      _node,
      _link,
      route: () => _route,
      isShownByAncestors: () => _isShownByAncestors,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _isShownByAncestors =
        Visibility.of(context) && TickerMode.valuesOf(context).enabled;
    final setupChoices = ShortcutSetup.maybeChoicesOf(context);
    _followPresence(setupChoices == null);
    final choices = setupChoices ?? (_ownChoices ??= StratumShortcutChoices());
    if (choices == _choices) return;
    _choices
      ?..removeListener(_onChoicesChanged)
      ..detachScope(_link);
    choices
      ..addListener(_onChoicesChanged)
      ..attachScope(_link);
    _choices = choices;
  }

  void _followPresence(bool follows) {
    if (follows == _followsPresence) return;
    _followsPresence = follows;
    final presence = HardwareKeyboardPresence.instance;
    if (follows) {
      presence.addListener(_onPresenceChanged);
    } else {
      presence.removeListener(_onPresenceChanged);
    }
  }

  @override
  void dispose() {
    _followPresence(false);
    _choices
      ?..removeListener(_onChoicesChanged)
      ..detachScope(_link);
    _ownChoices?.dispose();
    ScopesOffFocusPath.remove(_node);
    _node.dispose();
    _link.dispose();
    super.dispose();
  }

  void _onChoicesChanged() => setState(() {});

  void _onPresenceChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final overrides = ShortcutSetup.overridesOf(context);
    assert(_debugHasUniqueIds(), 'equal ids in one scope');
    assert(
      widget.debugSkipsEqualKeysCheck || _debugHasNoEqualKeys(overrides),
      'equal keys in one scope',
    );
    assert(
      widget.debugSkipsReservedKeysCheck ||
          _debugHasNoReservedWebKey(overrides),
      'a reserved web key in one scope',
    );
    _shortcuts = [
      for (final shortcut in widget.shortcuts)
        ?overriddenShortcut(shortcut, overrides, _choices),
    ];
    final outer = context
        .dependOnInheritedWidgetOfExactType<ShortcutLinkScope>()
        ?.chain;
    final chain = [_shortcuts, ...?outer];
    _link.publishChain(chain);
    // Republishes the choices and whether the caps show, so a scope with no
    // setup above shares its own with the scopes and components below it.
    return ShortcutSetupScope(
      overrides: overrides,
      choices: _choices!,
      showsHints:
          ShortcutSetup.maybeShowsHintsOf(context) ??
          HardwareKeyboardPresence.instance.showsHintsUnder(.auto),
      child: ShortcutLinkScope(
        link: _link,
        chain: chain,
        child: ShortcutPressScope(
          child: Focus(focusNode: _node, child: widget.child),
        ),
      ),
    );
  }

  /// The declared shortcuts as [overrides] leave them: the keys the app
  /// answers for, an EndUser choice left out.
  List<StratumKeyboardShortcut> _overridden(
    Map<String, StratumShortcutOverride> overrides,
  ) => [
    for (final shortcut in widget.shortcuts)
      ?overriddenShortcut(shortcut, overrides),
  ];

  bool _debugHasUniqueIds() {
    final ids = <String>{};
    for (final shortcut in widget.shortcuts) {
      assert(
        ids.add(shortcut.id),
        "Shortcut id '${shortcut.id}' is declared twice in one "
        'StratumShortcutScope.',
      );
    }
    return true;
  }

  bool _debugHasNoEqualKeys(Map<String, StratumShortcutOverride> overrides) {
    final shortcuts = _overridden(overrides);
    for (var later = 1; later < shortcuts.length; later++) {
      for (var earlier = 0; earlier < later; earlier++) {
        final first = shortcuts[earlier];
        final second = shortcuts[later];
        assert(
          !shortcutKeysAreEqual(first.keys, second.keys),
          "Shortcuts '${first.id}' and '${second.id}' declare equal keys "
          'in one StratumShortcutScope.',
        );
      }
    }
    return true;
  }

  bool _debugHasNoReservedWebKey(
    Map<String, StratumShortcutOverride> overrides,
  ) {
    for (final shortcut in _overridden(overrides)) {
      assert(
        !isReservedWebShortcut(shortcut.keys),
        "Shortcut '${shortcut.id}' declares keys the browser keeps from the "
        'page.',
      );
    }
    return true;
  }
}
