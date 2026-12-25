import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_line_row.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The Figma Toast card of one notice: the icon beside the title above the
/// message, the buttons and the link under the text, and the close button at
/// the end of the first row.
///
/// The parts come built; this only places them. The text wraps and the card
/// grows taller, and the buttons wrap onto more runs when they do not fit.
/// With no title and no actions, a message of one line sits on one middle
/// with the icon and the close button.
class ToastCardLook extends StatelessWidget {
  const new({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    required this.close,
    required this.closeGap,
    required this.iconGap,
    required this.contentGap,
    required this.textGap,
    this.lineSlack = 0,
  });

  /// Null draws no icon and no gap for one.
  final Widget? icon;

  /// Null draws no title.
  final Widget? title;
  final Widget message;

  /// The buttons and the link; null draws none.
  final Widget? actions;

  /// Null draws no close button and no gap for one.
  final Widget? close;

  /// The space between the content and the close button.
  final double closeGap;

  /// The space between the icon and the text.
  final double iconGap;

  /// The space between the text and the actions.
  final double contentGap;

  /// The space between the title and the message.
  final double textGap;

  /// The height a card of a message alone adds under its parts, shared by the
  /// two sides of one line.
  final double lineSlack;

  @override
  Widget build(BuildContext context) {
    final actions = this.actions;
    final icon = this.icon;
    final close = this.close;
    if (title == null && actions == null) {
      return ToastLineRow(
        slack: lineSlack,
        children: [
          if (icon != null) ...[icon, SizedBox(width: iconGap)],
          Expanded(child: message),
          if (close != null) ...[SizedBox(width: closeGap), close],
        ],
      );
    }
    final text = ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: textGap,
      children: [?title, message],
    );
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: closeGap,
      children: [
        Expanded(
          child: RowLayout(
            crossAxisAlignment: CrossAxisAlignment.start,
            gap: iconGap,
            children: [
              ?icon,
              Expanded(
                child: actions == null
                    ? text
                    : ColumnLayout(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        gap: contentGap,
                        children: [text, actions],
                      ),
              ),
            ],
          ),
        ),
        ?close,
      ],
    );
  }
}
