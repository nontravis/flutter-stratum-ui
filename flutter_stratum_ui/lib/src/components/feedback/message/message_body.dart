import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/backdrop_root.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_reflow.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_text_row.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The size-step values of one message widget, which [MessageBody] draws
/// with the colors of a [MessageLook].
class MessageBodyStyle {
  const new({
    required this.look,
    required this.radius,
    required this.padding,
    required this.iconSize,
    required this.iconGap,
    required this.textGap,
    required this.title,
    required this.description,
    required this.layout,
    required this.minWidth,
    this.minHeight,
    this.textCanStack = false,
    this.actionsGap = 0,
    this.stackedBottomSpace = 0,
    this.closeGap = 0,
    this.lineHeight = 0,
    this.textPadding = 0,
    this.textLeastWidth = 0,
    this.centersIconOnFirstLine = false,
  });

  final MessageLook look;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double iconSize;

  /// The space between the icon and the text.
  final double iconGap;

  /// The space between the title and the description.
  final double textGap;

  final StratumTextStyle title;
  final StratumTextStyle description;

  /// The least width of the whole surface; a customWidth below it is raised,
  /// while a tighter parent still wins.
  final double minWidth;

  /// The least height of the whole surface; null sets none.
  final double? minHeight;

  /// Where the actions sit: under the text in a [MessageRowOrder.block]
  /// surface, which draws the description under the title, or at the end of
  /// the row in a [MessageRowOrder.inline] one, which draws the title and the
  /// description side by side.
  final MessageRowOrder layout;

  /// Whether the description moves under the title once they do not fit side
  /// by side; used by an inline surface only, whose title otherwise narrows.
  final bool textCanStack;

  /// The space between the text and the action row under it, in a block
  /// surface and once an inline one moves its actions under the text.
  final double actionsGap;

  /// The extra height under the actions once an inline surface moves them
  /// under the text.
  final double stackedBottomSpace;

  /// The space between the icon and text group and the close button; used by
  /// a block surface only.
  final double closeGap;

  /// The height of the icon's box and of the first line box; used by an
  /// inline surface only.
  final double lineHeight;

  /// The space above and below the text; used by an inline surface only.
  final double textPadding;

  /// The least width the text keeps beside the actions, or its one line when
  /// that is narrower; used by an inline surface only.
  final double textLeastWidth;

  /// Whether the icon centers on the first line of text rather than sitting
  /// at its top; used by a block surface only.
  final bool centersIconOnFirstLine;
}

/// The height of one line of [style] at the text scale of [context].
double firstLineHeightOf(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;

/// The surface and body of one message widget: an optional icon beside an
/// optional title above the description.
///
/// The four alert and callout widgets build on it, so each draws the same
/// body.
class MessageBody extends StatelessWidget {
  const new({
    super.key,
    required this.description,
    required this.icon,
    this.title,
    this.statusLabel,
    this.statusIsLiveRegion = false,
    this.showIcon = true,
    this.actions,
    this.close,
    required this.style,
    this.customWidth,
    this.customHeight,
  });

  /// The tab order of the actions, which come before the close button.
  static const double _actionsFocusOrder = 0;
  static const double _closeFocusOrder = 1;

  final String description;

  /// The icon drawn before the text while [showIcon] is true, in a box of the
  /// style's icon size that it cannot outgrow; a screen reader skips it. An
  /// icon that sets no color or size takes the look's icon color and that
  /// size.
  final Widget icon;

  /// The headline above the description; null draws none.
  final String? title;

  /// The one label a screen reader reads for the title and description
  /// together, which leaves the actions and the close button their own nodes;
  /// null reads the title and the description as two nodes.
  final String? statusLabel;

  /// Whether the [statusLabel] node is a live region, so TalkBack speaks it
  /// again when it appears.
  final bool statusIsLiveRegion;

  final bool showIcon;

  /// The actions of the message; null draws no row and no gap for one.
  final MessageActionRow? actions;

  /// The close button, at the end of the row; null draws none.
  final MessageCloseButton? close;

  /// The width of the surface; null takes the parent's.
  final double? customWidth;

  /// The least height of the surface, which grows past it with longer text;
  /// null sets none. An inline surface never goes below its size step's least
  /// height.
  final double? customHeight;

  /// The look and size step.
  final MessageBodyStyle style;

  @override
  Widget build(BuildContext context) {
    final look = style.look;
    final title = this.title;
    final titleStyle = style.title.color(look.text).shadows(look.textShadows);
    final descriptionStyle = style.description
        .color(look.text)
        .shadows(look.textShadows);
    final isInline = style.layout == MessageRowOrder.inline;
    final actions = this.actions;
    final orderedActions = actions == null
        ? null
        : FocusTraversalOrder(
            order: const NumericFocusOrder(_actionsFocusOrder),
            child: actions,
          );
    final titleText = title == null
        ? null
        : Text(title, style: titleStyle.build(context));
    final descriptionText = Text(
      description,
      style: descriptionStyle.build(context),
    );
    final texts = [?titleText, descriptionText];
    final close = this.close;
    final orderedClose = close == null
        ? null
        : FocusTraversalOrder(
            order: const NumericFocusOrder(_closeFocusOrder),
            child: close,
          );
    final iconWidget = showIcon
        ? ExcludeSemantics(
            child: SizedBox.square(
              dimension: style.iconSize,
              child: ClipRect(
                child: IconTheme(
                  data: IconThemeData(
                    color: look.icon,
                    size: style.iconSize,
                    shadows: look.textShadows,
                  ),
                  child: icon,
                ),
              ),
            ),
          )
        : null;
    // Actions first, then the close button, whatever the geometry: the block
    // layout puts the close button beside the text, so reading order would
    // sort it before the actions, and widget order follows the order the
    // nodes were first built in, not the order the widgets sit in.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        // A pressed ghost button blurs its backdrop; near the surface's edge
        // the blur would read the page past it.
        child: BackdropRoot(
          child: ContainerLayout(
            style: WidgetStyle(
              width: customWidth ?? double.infinity,
              minWidth: style.minWidth,
              minHeight: isInline ? null : customHeight,
              padding: style.padding,
              backgroundColor: look.background,
              border: look.border,
              borderRadius: BorderRadius.circular(style.radius),
            ),
            child: isInline
                ? _inlineRow(
                    icon: iconWidget,
                    text: _status(
                      titleText == null
                          ? descriptionText
                          : MessageTextRow(
                              gap: style.textGap,
                              canStack: style.textCanStack,
                              title: titleText,
                              description: descriptionText,
                            ),
                    ),
                    actions: orderedActions,
                    close: orderedClose,
                  )
                : RowLayout(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    gap: style.closeGap,
                    children: [
                      Expanded(
                        child: RowLayout(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          gap: style.iconGap,
                          children: [
                            if (iconWidget != null)
                              _blockIcon(
                                context,
                                iconWidget,
                                title == null ? descriptionStyle : titleStyle,
                              ),
                            Expanded(child: _textColumn(texts, orderedActions)),
                          ],
                        ),
                      ),
                      ?orderedClose,
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  /// [icon] of a block surface, centered on the first line of [firstStyle]
  /// where the size step asks for it.
  Widget _blockIcon(
    BuildContext context,
    Widget icon,
    StratumTextStyle firstStyle,
  ) {
    if (!style.centersIconOnFirstLine) return icon;
    return SizedBox(
      height: firstLineHeightOf(context, firstStyle.build(context)),
      child: Center(child: icon),
    );
  }

  /// The inline row: the icon and the text, with the close button at the end
  /// of the first row; the actions move alone under the text, from its start
  /// edge, once they do not fit beside it.
  Widget _inlineRow({
    required Widget? icon,
    required Widget text,
    required Widget? actions,
    required Widget? close,
  }) {
    assert(
      style.lineHeight > 0,
      'An inline MessageBodyStyle needs a lineHeight above 0.',
    );
    assert(
      style.textLeastWidth > 0,
      'An inline MessageBodyStyle needs a textLeastWidth above 0.',
    );
    final lineHeight = style.lineHeight;
    return MessageReflow(
      gap: style.iconGap,
      minHeight: _rowMinHeightOf(style, customHeight),
      actionsWrap: MessageActionsWrap(
        inset: icon == null ? 0 : style.iconSize + style.iconGap,
        textLeastWidth: style.textLeastWidth,
        lineHeight: lineHeight,
        runGap: style.actionsGap,
        stackedBottomSpace: style.stackedBottomSpace,
      ),
      message: RowLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: style.iconGap,
        children: [
          if (icon != null)
            SizedBox(
              height: lineHeight,
              child: Center(child: icon),
            ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: style.textPadding),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: text,
              ),
            ),
          ),
        ],
      ),
      actions: actions,
      close: close,
    );
  }

  /// [text] read as one node labeled [statusLabel] when it is set, so the
  /// node covers the text alone and leaves the actions their own nodes.
  Widget _status(Widget text) {
    final label = statusLabel;
    if (label == null) return text;
    return Semantics(
      container: true,
      liveRegion: statusIsLiveRegion,
      label: label,
      child: ExcludeSemantics(child: text),
    );
  }

  /// The text column, with [actions] under it when there are any.
  Widget _textColumn(List<Widget> texts, Widget? actions) {
    final column = _status(
      ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: style.textGap,
        children: texts,
      ),
    );
    if (actions == null) return column;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: style.actionsGap,
      children: [column, actions],
    );
  }

  /// The row grows to the surface's least height less its padding: the size
  /// step's, or [customHeight] when that is higher.
  static double _rowMinHeightOf(MessageBodyStyle style, double? customHeight) {
    final minHeight = math.max(style.minHeight ?? 0, customHeight ?? 0);
    if (minHeight == 0) return 0;
    final vertical = style.padding.resolve(TextDirection.ltr).vertical;
    return minHeight - vertical;
  }
}
