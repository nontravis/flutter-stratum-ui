import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_reflow.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_text_row.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The Figma InlineToast row of one notice: the icon, the title before the
/// message, the buttons and the link, then the close button.
///
/// The parts come built; this only places them. When the text and the
/// buttons do not fit one row, the message wraps and the buttons move under
/// the text, from its start edge, while the close button keeps the end of
/// the first row.
class ToastInlineLook extends StatelessWidget {
  const new({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    required this.close,
    required this.iconSize,
    required this.gap,
    required this.textGap,
    required this.lineHeight,
    required this.textPadding,
    required this.textLeastWidth,
    required this.runGap,
    required this.stackedBottomSpace,
    required this.minHeight,
    this.hugsWidth = false,
    this.textSidePadding = 0,
  });

  /// Whether the row is as wide as its parts rather than the width it gets.
  final bool hugsWidth;

  /// The space before and after the text.
  final double textSidePadding;

  /// Null draws no icon and no gap for one.
  final Widget? icon;

  /// Null draws no title.
  final Widget? title;
  final Widget message;

  /// The buttons and the link; null draws none.
  final Widget? actions;

  /// Null draws no close button and no gap for one.
  final Widget? close;
  final double iconSize;

  /// The space between the icon, the text, the actions, and the close button.
  final double gap;

  /// The space between the title and the message.
  final double textGap;

  /// The height of the icon's box and of the first line's box.
  final double lineHeight;

  /// The space above and below the text inside the first line's box.
  final double textPadding;

  /// The least width the text keeps beside the actions, or its one line when
  /// that is narrower.
  final double textLeastWidth;

  /// The space between the text and the actions moved under it.
  final double runGap;

  /// The extra height under the actions once they move under the text.
  final double stackedBottomSpace;

  /// The least height of the row, inside the notice's padding.
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final icon = this.icon;
    return MessageReflow(
      hugsWidth: hugsWidth,
      gap: gap,
      minHeight: minHeight,
      actionsWrap: MessageActionsWrap(
        inset: icon == null ? 0 : iconSize + gap,
        textLeastWidth: textLeastWidth,
        lineHeight: lineHeight,
        runGap: runGap,
        stackedBottomSpace: stackedBottomSpace,
      ),
      message: RowLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: gap,
        children: [
          if (icon != null)
            SizedBox(
              height: lineHeight,
              child: Center(child: icon),
            ),
          // One widget for both fits, so a switch mounts nothing anew.
          Flexible(
            fit: hugsWidth ? FlexFit.loose : FlexFit.tight,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: textSidePadding,
                vertical: textPadding,
              ),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: title == null
                    ? message
                    : MessageTextRow(
                        gap: textGap,
                        canStack: false,
                        title: title,
                        description: message,
                      ),
              ),
            ),
          ),
        ],
      ),
      actions: actions,
      close: close,
    );
  }
}
