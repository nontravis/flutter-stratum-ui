import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/illustration_tint.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A promotional card that delivers one message in the page, with no backdrop.
///
/// It draws a graphic, the [title], the [description], [content] below them,
/// then its buttons, or [actions] in their place. The graphic is the one slot
/// passed among [icon], [illustration], and [media]; with none, a lightbulb in
/// the brand circle. The card fills its parent up to the greatest width of its
/// look.
///
/// ## Use when
///
/// - A new feature or an upgrade offer is announced at a natural pause
///
/// ## Don't use when
///
/// - The message reports an error, a warning, or a system status; use an alert
///   instead
class StratumMarketingModal extends StratumStatefulWidget {
  const new({
    super.key,
    required this.title,
    required this.description,
    this.content,
    this.icon,
    this.illustration,
    this.media,
    this.position = StratumMarketingModalPosition.start,
    this.primaryButton,
    this.secondaryButton,
    this.tertiaryButton,
    this.actions,
    this.actionsPosition,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.customStyle,
  }) : assert(title != '', 'A StratumMarketingModal needs a title.'),
       assert(
         description != '',
         'A StratumMarketingModal needs a description.',
       ),
       assert(
         (icon == null && illustration == null) ||
             (icon == null && media == null) ||
             (illustration == null && media == null),
         'A StratumMarketingModal takes one of an icon, an illustration, or '
         'media.',
       );

  /// The offer, five words or fewer.
  final String title;

  /// The benefit, one to three sentences.
  final String description;

  /// Drawn below the description.
  final Widget? content;

  /// Drawn in the brand circle in the lightbulb's place; a screen reader skips
  /// it.
  final Widget? icon;

  /// Drawn in the illustration box; a screen reader skips it.
  final Widget? illustration;

  /// An image or a video, spanning a side or the top of the card.
  final Widget? media;

  /// Where the graphic sits; start and end follow the text direction.
  final StratumMarketingModalPosition position;

  /// The main action; unset style and size are filled brand and large.
  final StratumButton? primaryButton;

  /// The low-commitment exit; unset style and size are outline and large.
  final StratumButton? secondaryButton;

  /// A third action; unset style and size are ghost and large.
  final StratumButton? tertiaryButton;

  /// Drawn in place of the buttons.
  final Widget? actions;

  /// Where the buttons sit, at the start when null; a row too narrow for them
  /// stacks them.
  final StratumMarketingModalActionsPosition? actionsPosition;

  /// The card's surface styles, over its own.
  final WidgetStyle? customStyle;

  @override
  State<StratumMarketingModal> createState() => _StratumMarketingModalState();
}

class _StratumMarketingModalState extends State<StratumMarketingModal> {
  @override
  Widget build(BuildContext context) => _MarketingCard(modal: widget);
}

/// The card of a marketing modal.
///
/// Its context sits under the modal's given theme mode, which the modal's own
/// `State` context does not.
class _MarketingCard extends StatelessWidget {
  const new({required this.modal});

  static const double _mediaRatio = 16 / 10;
  static const double _iconSide = 40;
  static const double _ringWidth = 20;

  /// The space between the title and the description.
  static const double _textGap = 8;

  /// The space between the text, the content, and the actions.
  static const double _contentGap = 24;

  final StratumMarketingModal modal;

  MarketingGraphic get _graphic {
    if (modal.media != null) return MarketingGraphic.media;
    if (modal.illustration != null) return MarketingGraphic.illustration;
    return MarketingGraphic.icon;
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final look = MarketingModalLook.of(
      theme,
      position: modal.position,
      graphic: _graphic,
    );
    final onTop = look.arrangement == MarketingArrangement.stacked;
    final mediaBeside = !onTop && _graphic == MarketingGraphic.media;
    final base = WidgetStyle(
      width: modal.customWidth ?? double.infinity,
      maxWidth: modal.customWidth == null ? look.maxWidth : null,
      minHeight: modal.customHeight,
      padding: mediaBeside ? null : look.padding,
      backgroundColor: theme.color.background.control.popover,
      borderRadius: BorderRadius.circular(theme.radius.xl3),
      dropShadow: theme.shadow.level6,
      clipBehavior: Clip.antiAlias,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: ContainerLayout(
        style: base.merge(modal.customStyle),
        child: onTop
            ? _stacked(context, theme, look)
            : mediaBeside
            ? _besideMedia(context, theme, look)
            : _beside(context, theme, look),
      ),
    );
  }

  Widget _stacked(
    BuildContext context,
    StratumTheme theme,
    MarketingModalLook look,
  ) {
    final onMedia = _graphic == MarketingGraphic.media;
    final text = _textOf(context, theme, look);
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: look.mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: look.gap,
      children: [
        if (onMedia)
          ContainerLayout(ratio: _mediaRatio, child: _mediaOf(theme))
        else
          Center(child: _markOf(theme, look)),
        if (onMedia)
          ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsets.symmetric(horizontal: look.underMediaInset),
            ),
            child: text,
          )
        else
          text,
      ],
    );
  }

  Widget _beside(
    BuildContext context,
    StratumTheme theme,
    MarketingModalLook look,
  ) {
    final graphic = _markOf(theme, look);
    final text = Expanded(child: _textOf(context, theme, look));
    return RowLayout(
      crossAxisAlignment: look.graphicAlignment,
      gap: look.gap,
      children: look.arrangement == MarketingArrangement.graphicEnd
          ? [text, graphic]
          : [graphic, text],
    );
  }

  /// The media fills a side of the card; the text carries its width as an
  /// inset, so the media grows with the text.
  Widget _besideMedia(
    BuildContext context,
    StratumTheme theme,
    MarketingModalLook look,
  ) {
    final atEnd = look.arrangement == MarketingArrangement.graphicEnd;
    final side = look.graphicSize.width;
    final inset = side + look.gap;
    final minHeight = modal.customHeight ?? 0;
    return StackLayout(
      fit: StackFit.passthrough,
      children: [
        ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: look.mainAxisAlignment,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          style: WidgetStyle(
            minHeight: minHeight > look.graphicSize.height
                ? minHeight
                : look.graphicSize.height,
            padding: EdgeInsetsDirectional.only(
              start: atEnd ? look.padding.start : inset,
              end: atEnd ? inset : look.padding.end,
            ),
          ),
          children: [_textOf(context, theme, look)],
        ),
        PositionedDirectional(
          start: atEnd ? null : 0,
          end: atEnd ? 0 : null,
          top: 0,
          bottom: 0,
          width: side,
          child: _mediaOf(theme),
        ),
      ],
    );
  }

  Widget _mediaOf(StratumTheme theme) => ContainerLayout(
    style: WidgetStyle(
      clipBehavior: Clip.hardEdge,
      backgroundColor: theme.color.background.defaults.surface,
    ),
    child: modal.media,
  );

  /// The illustration in its box, or the icon in the brand circle.
  Widget _markOf(StratumTheme theme, MarketingModalLook look) {
    final illustration = modal.illustration;
    if (illustration != null) {
      return ExcludeSemantics(
        child: IllustrationTint(
          color: look.iconColor,
          child: SizedBox.fromSize(size: look.graphicSize, child: illustration),
        ),
      );
    }
    final background = theme.color.background;
    return ExcludeSemantics(
      child: ContainerLayout(
        style: WidgetStyle(
          width: look.graphicSize.width,
          height: look.graphicSize.height,
          alignment: Alignment.center,
          backgroundColor: background.color.blue,
          border: Border.all(
            color: background.subtle.blue,
            width: _ringWidth,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
          borderRadius: BorderRadius.circular(theme.radius.full),
        ),
        child: IconTheme.merge(
          data: IconThemeData(size: _iconSide, color: look.iconColor),
          child: SizedBox.square(
            dimension: _iconSide,
            child:
                modal.icon ??
                Icon(
                  PhosphorIconsFill.lightbulbFilament,
                  size: _iconSide,
                  color: look.iconColor,
                ),
          ),
        ),
      ),
    );
  }

  Widget _textOf(
    BuildContext context,
    StratumTheme theme,
    MarketingModalLook look,
  ) {
    final color = theme.color.text.defaults.primary;
    final textAlign = look.textAlign;
    final cross = textAlign == TextAlign.center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.stretch;
    final content = modal.content;
    final actions = modal.actions ?? _buttonRowOf(theme);
    final message = ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: cross,
      gap: _textGap,
      children: [
        Semantics(
          container: true,
          header: true,
          child: Text(
            modal.title,
            textAlign: textAlign,
            style: StratumTextStyle.header.s24.color(color).build(context),
          ),
        ),
        Text(
          modal.description,
          textAlign: textAlign,
          style: look.descriptionStyle.color(color).build(context),
        ),
      ],
    );
    if (content == null && actions == null) return message;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: cross,
      gap: _contentGap,
      children: [
        message,
        // A centered column would hand a slot a loose width. Each key keeps
        // its slot's state while the other comes or goes.
        for (final (key, slot) in [
          ('contentSlot', content),
          ('actionsSlot', actions),
        ])
          if (slot != null)
            SizedBox(key: ValueKey(key), width: double.infinity, child: slot),
      ],
    );
  }

  Widget? _buttonRowOf(StratumTheme theme) => ModalActionRow.maybe(
    primary: modal.primaryButton,
    secondary: modal.secondaryButton,
    tertiary: modal.tertiaryButton,
    flow: switch (modal.actionsPosition) {
      null ||
      StratumMarketingModalActionsPosition.start => ModalActionsFlow.start,
      StratumMarketingModalActionsPosition.center => ModalActionsFlow.center,
      StratumMarketingModalActionsPosition.fullWidth => ModalActionsFlow.fill,
      StratumMarketingModalActionsPosition.fullWidthStacked =>
        ModalActionsFlow.stack,
    },
    primaryLast: false,
    gap: theme.space.md,
    stackGap: theme.space.sm,
  );
}
