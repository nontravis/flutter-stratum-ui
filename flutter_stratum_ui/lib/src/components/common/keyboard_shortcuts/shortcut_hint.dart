import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';

/// What a component draws, reads, and runs for the shortcut it shows.
///
/// The component draws [capsKeys] in caps it hides from the screen reader,
/// as [nameSuffix] already ends its name with the key names, and passes
/// [shownId] to a `ShownShortcutReporter` around its content.
@internal
@immutable
final class ShortcutHint {
  const new _({
    this.capsKeys,
    this.capsDimmed = false,
    this.keyPhrase,
    this.action,
    this.tap,
    this.isInert = false,
    this.shownId,
    this.isPressed = false,
  });

  /// Resolves [shortcut] for a component built at [context].
  ///
  /// A null [shortcut] gives no caps, no suffix, [ownAction] as the tap
  /// while enabled, and a component never inert. A shortcut no scope above
  /// declares fails an assert on each call; a release build leaves it unable
  /// to run, with no caps and no key names.
  ///
  /// - [componentDisabled]: dims the caps and leaves no tap.
  /// - [ownAction]: the component's own tap action; null runs the shortcut.
  /// - [registersWithTrigger]: false keeps [shownId] null, for a tooltip
  ///   bubble whose caps its trigger must still read.
  /// - [readsPress]: false keeps [isPressed] false and [context] from
  ///   rebuilding for a press, for a call that asks only about focus or size.
  static ShortcutHint of(
    BuildContext context,
    StratumKeyboardShortcut? shortcut, {
    required bool componentDisabled,
    required VoidCallback? ownAction,
    bool registersWithTrigger = true,
    bool readsPress = true,
    @visibleForTesting bool debugSkipsDeclaredCheck = false,
  }) {
    if (shortcut == null) {
      return ShortcutHint._(
        action: ownAction,
        tap: componentDisabled ? null : ownAction,
      );
    }
    final resolved = resolveShortcut(context, shortcut, readsPress: readsPress);
    assert(
      debugSkipsDeclaredCheck || resolved.isDeclared,
      "No StratumShortcutScope above declares the shortcut '${shortcut.id}'.",
    );
    final shows = resolved.showsCaps && resolved.keys.isNotEmpty;
    final action = ownAction ?? resolved.run;
    return ShortcutHint._(
      capsKeys: shows ? resolved.keys : null,
      capsDimmed: resolved.capsDisabled || componentDisabled,
      keyPhrase: shows ? _phraseOf(context, resolved.keys) : null,
      action: action,
      tap: componentDisabled ? null : action,
      isInert: ownAction == null && !resolved.canRun,
      shownId: shows && registersWithTrigger ? shortcut.id : null,
      isPressed:
          resolved.isPressed &&
          !componentDisabled &&
          !StratumDisabledScope.of(context),
    );
  }

  /// The keys the caps show, resolved for the platform; null draws no caps.
  final List<StratumKey>? capsKeys;

  /// Whether the caps take the disabled look: the shortcut or the component
  /// is disabled.
  final bool capsDimmed;

  /// The key names read as one phrase, which ends the component's name while
  /// the hint visibility shows the caps, even where the component hides its
  /// own; else null.
  final String? keyPhrase;

  /// [keyPhrase] after a comma, to follow the component's name in one node;
  /// null without a phrase.
  String? get nameSuffix => keyPhrase == null ? null : ', $keyPhrase';

  /// The component's own action, else the shortcut's run, whether or not the
  /// component is disabled; null when nothing can run.
  ///
  /// A disabled tap surface holds it to keep its role and refuse the tap.
  final VoidCallback? action;

  /// [action] while the component is enabled, else null.
  final VoidCallback? tap;

  /// Whether the component, with no action of its own and a shortcut that
  /// cannot run, dims, takes no Tab stop, and runs nothing on a tap.
  final bool isInert;

  /// The shortcut id the component reports to the tooltip trigger above
  /// while [keyPhrase] ends its name, even where it hides its own caps;
  /// else null.
  final String? shownId;

  /// Whether the component shows a press its keys caused: true for
  /// `ShortcutPresses.lookTime` after they run the shortcut, never after a
  /// tap, and false while the component or one above it is disabled.
  ///
  /// A component masks it while loading, which the hint does not know.
  final bool isPressed;

  static String _phraseOf(BuildContext context, List<StratumKey> keys) {
    final labels = builtInLabelsOf(context);
    return keys.map((key) => key.spokenName(labels)).join(' ');
  }
}
