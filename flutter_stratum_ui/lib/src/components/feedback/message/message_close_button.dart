import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The close button of one message widget: it moves focus out of the widget,
/// then calls the app's callback. It shows its label as a tooltip.
///
/// Sits directly under the [FocusTraversalGroup] that `MessageBody` draws, so
/// the group's own nodes are the widget's. The widget never hides itself; the
/// app removes it.
class MessageCloseButton extends StatelessWidget {
  const new _({
    required this.onClose,
    required this.label,
    required this.color,
    required this.themeMode,
  });

  /// The button for a widget's [onClose]; null when the widget has none, so
  /// it draws no button.
  ///
  /// [label] null reads the built-in close label of [context]'s locale.
  static MessageCloseButton? maybe(
    BuildContext context, {
    required VoidCallback? onClose,
    required String? label,
    required MessageLook look,
    ThemeMode? themeMode,
  }) {
    if (onClose == null) return null;
    return MessageCloseButton._(
      onClose: onClose,
      label: label ?? builtInLabelsOf(context).closeButtonLabel,
      color: look.closeIcon,
      themeMode: themeMode,
    );
  }

  final VoidCallback onClose;
  final String label;

  /// The color of the X; null keeps the button's own.
  final Color? color;

  /// The theme mode of the message widget; null follows the app's.
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    // A node of its own, so the button's focusable nodes are found without
    // reading the group's order.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      child: Builder(
        builder: (buttonContext) => StratumModalCloseButton(
          semanticLabel: label,
          showEscHint: false,
          size: WidgetSize.small,
          themeMode: themeMode,
          customStyle: color == null
              ? null
              : StratumModalCloseButtonCustomStyle(foreground: color),
          onPressed: () => _close(context, buttonContext),
        ),
      ),
    );
  }

  /// Moves focus to the node after the widget's group, else to the node
  /// before it, then calls [onClose].
  ///
  /// A bare `nextFocus()` can wrap to the first control of the screen, and
  /// `previousFocus()` can land on the widget's own action; so the walk starts
  /// from the button's own node and skips the group's.
  void _close(BuildContext groupContext, BuildContext buttonContext) {
    final group = Focus.of(groupContext, createDependency: false);
    final exit = Focus.of(
      buttonContext,
      createDependency: false,
    ).traversalDescendants.lastOrNull;
    if (exit != null) {
      _leave(
        FocusTraversalGroup.of(groupContext),
        group.traversalDescendants.toSet(),
        exit,
      );
    }
    FocusManager.instance.applyFocusChangesIfNeeded();
    onClose();
  }

  /// [own] is the group's focusable nodes; [exit] is the close button's node,
  /// the last of the group in tab order.
  static void _leave(
    FocusTraversalPolicy policy,
    Set<FocusNode> own,
    FocusNode exit,
  ) {
    exit.requestFocus();
    if (!own.contains(policy.findLastFocus(exit, ignoreCurrentFocus: true))) {
      policy.next(exit);
      return;
    }
    final scope = exit.nearestScope;
    FocusNode? landed = exit;
    for (var step = 0; step < own.length && own.contains(landed); step++) {
      policy.previous(exit);
      landed = scope?.focusedChild;
    }
    if (own.contains(landed)) landed?.unfocus();
  }
}
