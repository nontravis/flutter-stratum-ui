import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The order a message widget places its actions in, which its keyboard
/// order follows.
enum MessageRowOrder {
  /// The primary action, the secondary action, then the link.
  block,

  /// The link, the secondary action, then the primary action.
  inline,
}

/// The link, the primary action, and the secondary action of one message
/// widget, each drawn in the button look the widget fixes.
class MessageActionRow extends StatelessWidget {
  const new _({
    required this.primary,
    required this.secondary,
    required this.link,
    required this.primaryStyle,
    required this.secondaryStyle,
    required this.buttonSize,
    required this.linkSize,
    required this.order,
    required this.gap,
    required this.themeMode,
    required this.primaryThemeMode,
    required this.secondaryThemeMode,
    required this.linkColor,
  });

  /// The row for the actions that are passed; null when none is, so the
  /// widget draws no row and no gap for one.
  ///
  /// [size] is the widget's resolved size: [WidgetSize.small] and below draw
  /// the small step, every other size the medium one. A [MessageRowOrder.block]
  /// row draws its buttons at that step, a [MessageRowOrder.inline] row small
  /// ones.
  ///
  /// [themeMode] is the link's mode; [primaryThemeMode] and
  /// [secondaryThemeMode] draw their button in another mode, and null keeps
  /// [themeMode].
  static MessageActionRow? maybe({
    StratumFeedbackAction? primary,
    StratumFeedbackAction? secondary,
    StratumFeedbackLink? link,
    required StratumButtonStyle primaryStyle,
    required StratumButtonStyle secondaryStyle,
    required MessageRowOrder order,
    required WidgetSize size,
    required StratumTheme theme,
    ThemeMode? themeMode,
    ThemeMode? primaryThemeMode,
    ThemeMode? secondaryThemeMode,
    Color? linkColor,
  }) {
    if (primary == null && secondary == null && link == null) return null;
    final step = size <= WidgetSize.small
        ? WidgetSize.small
        : WidgetSize.medium;
    return MessageActionRow._(
      primary: primary,
      secondary: secondary,
      link: link,
      primaryStyle: primaryStyle,
      secondaryStyle: secondaryStyle,
      buttonSize: switch (order) {
        MessageRowOrder.block => step,
        MessageRowOrder.inline => WidgetSize.small,
      },
      linkSize: step,
      order: order,
      gap: step == WidgetSize.small ? theme.space.xs2 : theme.space.sm,
      themeMode: themeMode,
      primaryThemeMode: primaryThemeMode ?? themeMode,
      secondaryThemeMode: secondaryThemeMode ?? themeMode,
      linkColor: linkColor,
    );
  }

  final StratumFeedbackAction? primary;
  final StratumFeedbackAction? secondary;
  final StratumFeedbackLink? link;
  final StratumButtonStyle primaryStyle;
  final StratumButtonStyle secondaryStyle;
  final WidgetSize buttonSize;
  final WidgetSize linkSize;
  final MessageRowOrder order;

  /// The space between actions, along a run and between runs.
  final double gap;

  /// The theme mode of the message widget; null follows the app's.
  final ThemeMode? themeMode;

  /// The theme mode of the primary button; null follows the app's.
  final ThemeMode? primaryThemeMode;

  /// The theme mode of the secondary button; null follows the app's.
  final ThemeMode? secondaryThemeMode;

  /// The link color; null keeps the themed link color.
  final Color? linkColor;

  @override
  Widget build(BuildContext context) {
    final primary = this.primary;
    final secondary = this.secondary;
    final buttons = [
      if (primary != null) _button(primary, primaryStyle, primaryThemeMode),
      if (secondary != null)
        _button(secondary, secondaryStyle, secondaryThemeMode),
    ];
    final linkWidget = _link();
    return WrapLayout(
      gap: gap,
      runGap: gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: switch (order) {
        MessageRowOrder.block => [...buttons, ?linkWidget],
        MessageRowOrder.inline => [?linkWidget, ...buttons.reversed],
      },
    );
  }

  Widget? _link() {
    final link = this.link;
    if (link == null) return null;
    final linkColor = this.linkColor;
    return StratumLinkText(
      text: link.label,
      onPressed: link.onPressed,
      isExternal: link.isExternal,
      externalLabel: link.externalLabel,
      size: linkSize,
      themeMode: themeMode,
      customStyle: linkColor == null
          ? null
          : StratumLinkTextStyle(color: linkColor),
    );
  }

  Widget _button(
    StratumFeedbackAction action,
    StratumButtonStyle style,
    ThemeMode? mode,
  ) => StratumButton(
    label: action.label,
    onPressed: action.onPressed,
    style: style,
    size: buttonSize,
    themeMode: mode,
  );
}
