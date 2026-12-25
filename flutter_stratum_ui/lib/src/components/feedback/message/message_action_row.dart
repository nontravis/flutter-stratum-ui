import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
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

/// The key of each slot by its role, never by the button or link passed, so a
/// rebuild with a new instance keeps the control's element and focus.
const Key _primaryKey = ValueKey('primary');
const Key _secondaryKey = ValueKey('secondary');
const Key _linkKey = ValueKey('link');

/// The link, the primary button, and the secondary button of one message
/// widget, each handed the look the widget fixes for its slot.
///
/// A button or link the Developer passes keeps every style, size, mode, and
/// color it sets itself; the rest comes from the [FeedbackSlotScope] the row
/// puts around each slot.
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
    required this.afterPress,
  });

  /// The row for the slots that are passed; null when none is, so the widget
  /// draws no row and no gap for one.
  ///
  /// [size] is the widget's resolved size: [WidgetSize.medium] and below draw
  /// the medium step, every other size the large one. A
  /// [MessageRowOrder.block] row draws small buttons at the medium step and
  /// medium ones at the large step, a [MessageRowOrder.inline] row small ones;
  /// the link is medium at both.
  ///
  /// [themeMode] is the link's mode; [primaryThemeMode] and
  /// [secondaryThemeMode] draw their button in another mode, and null keeps
  /// [themeMode]. [afterPress] runs after the press of each passed slot.
  static MessageActionRow? maybe({
    StratumButton? primary,
    StratumButton? secondary,
    StratumLinkText? link,
    required StratumButtonStyle primaryStyle,
    required StratumButtonStyle secondaryStyle,
    required MessageRowOrder order,
    required WidgetSize size,
    required StratumTheme theme,
    ThemeMode? themeMode,
    ThemeMode? primaryThemeMode,
    ThemeMode? secondaryThemeMode,
    Color? linkColor,
    VoidCallback? afterPress,
  }) {
    if (primary == null && secondary == null && link == null) return null;
    final isMediumStep = size <= WidgetSize.medium;
    return MessageActionRow._(
      primary: primary,
      secondary: secondary,
      link: link,
      primaryStyle: primaryStyle,
      secondaryStyle: secondaryStyle,
      buttonSize: switch (order) {
        MessageRowOrder.block =>
          isMediumStep ? WidgetSize.small : WidgetSize.medium,
        MessageRowOrder.inline => WidgetSize.small,
      },
      linkSize: WidgetSize.medium,
      order: order,
      gap: isMediumStep ? theme.space.xs2 : theme.space.sm,
      themeMode: themeMode,
      primaryThemeMode: primaryThemeMode ?? themeMode,
      secondaryThemeMode: secondaryThemeMode ?? themeMode,
      linkColor: linkColor,
      afterPress: afterPress,
    );
  }

  final StratumButton? primary;
  final StratumButton? secondary;
  final StratumLinkText? link;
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

  /// Runs once after the press of a passed slot; null runs nothing.
  final VoidCallback? afterPress;

  @override
  Widget build(BuildContext context) {
    final primary = this.primary;
    final secondary = this.secondary;
    final link = this.link;
    final slots = [?primary, ?secondary, ?link];
    final buttons = [
      if (primary != null)
        _button(_primaryKey, primary, primaryStyle, primaryThemeMode, slots),
      if (secondary != null)
        _button(
          _secondaryKey,
          secondary,
          secondaryStyle,
          secondaryThemeMode,
          slots,
        ),
    ];
    final linkWidget = link == null ? null : _link(link, slots);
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

  Widget _link(StratumLinkText link, List<Widget> slots) {
    final linkColor = this.linkColor;
    return FeedbackSlotScope(
      key: _linkKey,
      linkIsExternal: true,
      linkSize: linkSize,
      linkThemeMode: themeMode,
      linkStyle: linkColor == null
          ? null
          : StratumLinkTextStyle(color: linkColor),
      slots: slots,
      afterPress: afterPress,
      child: link,
    );
  }

  Widget _button(
    Key key,
    StratumButton button,
    StratumButtonStyle style,
    ThemeMode? mode,
    List<Widget> slots,
  ) => FeedbackSlotScope(
    key: key,
    buttonStyle: style,
    buttonSize: buttonSize,
    buttonThemeMode: mode,
    slots: slots,
    afterPress: afterPress,
    child: button,
  );
}
