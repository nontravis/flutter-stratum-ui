import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/illustration_tint.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/leave_focus.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A promotional card that delivers one message in the page, with no backdrop.
///
/// It draws a graphic, the [title], the [description], [content] below them,
/// then its buttons, or [actions] in their place. With a [textInput], the
/// field and the primary button stand in the buttons' place. The graphic is
/// the one slot passed among [icon], [illustration], and [media]; with none, a
/// lightbulb in the brand circle. The card fills its parent up to the greatest
/// width of its look. With its graphic at the start or end and less width than
/// that, it takes the whole look of [StratumMarketingModalPosition.top]. It
/// reports no intrinsic size, so it cannot sit under [IntrinsicWidth] or
/// [IntrinsicHeight]. With [onClose] it draws a close button at its top end.
/// Over [media] that button takes the media ground look of what lies under it,
/// with no ground from the app: the strong look while [media] is a
/// `StratumImage` or `StratumVideo` that loads or has failed, or has drawn
/// nothing. What an [Image]'s own builders draw is read as the media.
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
    this.textInput,
    this.actions,
    this.actionsPosition,
    this.closeLabel,
    this.closeButtonStyle,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.onClose,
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
       ),
       assert(
         closeLabel != '',
         'A StratumMarketingModal closeLabel must not be empty; pass null for '
         'the built-in label.',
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

  /// A field beside the primary button, large unless it sets a size. The
  /// secondary and tertiary buttons are not drawn with it.
  final StratumTextInput? textInput;

  /// Drawn in place of the buttons and the field.
  final Widget? actions;

  /// Where the buttons sit; when null, at the center with the graphic on top
  /// and at the start with it beside the text. A row too narrow for them stacks
  /// them.
  final StratumMarketingModalActionsPosition? actionsPosition;

  /// The close button's spoken name; null reads the built-in "Close" in the
  /// language of the locale. Must not be empty: a debug build asserts.
  final String? closeLabel;

  /// Runs when the close button is pressed, after focus has moved to the next
  /// control outside the card, else the previous one; null draws no close
  /// button. The card never hides itself: the app removes it.
  final VoidCallback? onClose;

  /// The card's surface styles, over its own.
  final WidgetStyle? customStyle;

  /// The close button's own style. A color set here wins over the look taken
  /// from [media], an opaque background takes none of that look, and you answer
  /// for the contrast.
  final StratumModalCloseButtonCustomStyle? closeButtonStyle;

  @override
  State<StratumMarketingModal> createState() => _StratumMarketingModalState();
}

class _StratumMarketingModalState extends State<StratumMarketingModal> {
  /// Carries the text and its slots, with their state, between looks.
  final GlobalKey _textKey = GlobalKey();

  /// Carries the passed graphic, with its state, between looks.
  final GlobalKey _graphicKey = GlobalKey();

  final MediaGroundPictureLink _ground = MediaGroundPictureLink();

  @override
  Widget build(BuildContext context) => _MarketingCard(
    modal: widget,
    textKey: _textKey,
    graphicKey: _graphicKey,
    ground: _ground,
  );
}

/// The card of a marketing modal.
///
/// Its context sits under the modal's given theme mode, which the modal's own
/// `State` context does not.
class _MarketingCard extends StatelessWidget {
  const new({
    required this.modal,
    required this.textKey,
    required this.graphicKey,
    required this.ground,
  });

  static const double _mediaRatio = 16 / 10;
  static const double _iconSide = 40;
  static const double _ringWidth = 20;

  /// The space between the title and the description.
  static const double _textGap = 8;

  /// The space between the text, the content, and the actions.
  static const double _contentGap = 24;

  final StratumMarketingModal modal;
  final GlobalKey textKey;
  final GlobalKey graphicKey;

  /// Ties the media to the scope that reads it for the close button.
  final MediaGroundPictureLink ground;

  MarketingGraphic get _graphic {
    if (modal.media != null) return MarketingGraphic.media;
    if (modal.illustration != null) return MarketingGraphic.illustration;
    return MarketingGraphic.icon;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _cardOf);

  /// The look of the modal's position, or the top one when the card draws
  /// narrower than that.
  MarketingModalLook _lookOf(
    BuildContext context,
    StratumTheme theme,
    BoxConstraints constraints,
  ) {
    MarketingModalLook lookAt(StratumMarketingModalPosition position) =>
        MarketingModalLook.of(theme, position: position, graphic: _graphic);
    final look = lookAt(modal.position);
    final style = _surfaceOf(context, theme, look);
    return _drawnWidth(context, style, constraints) < look.maxWidth
        ? lookAt(StratumMarketingModalPosition.top)
        : look;
  }

  /// The width [style] draws at in a parent of [constraints], sized as a
  /// `Container` sizes it.
  double _drawnWidth(
    BuildContext context,
    WidgetStyle style,
    BoxConstraints constraints,
  ) {
    final margin = style.margin?.resolve(Directionality.of(context));
    return BoxConstraints(
          minWidth: style.minWidth ?? 0,
          maxWidth: style.maxWidth ?? double.infinity,
        )
        .normalize()
        .tighten(width: style.width)
        .enforce(constraints.deflate(margin ?? EdgeInsets.zero))
        .maxWidth;
  }

  bool _mediaBeside(MarketingModalLook look) =>
      look.arrangement != MarketingArrangement.stacked &&
      _graphic == MarketingGraphic.media;

  /// The card's surface in [look], with the modal's own style over it,
  /// resolved for the window size. A width from either custom input replaces
  /// the look's greatest width.
  WidgetStyle _surfaceOf(
    BuildContext context,
    StratumTheme theme,
    MarketingModalLook look,
  ) {
    final custom = modal.customStyle?.resolvedIn(context);
    final hasWidth = modal.customWidth != null || custom?.width != null;
    return WidgetStyle(
      width: modal.customWidth ?? double.infinity,
      maxWidth: hasWidth ? null : look.maxWidth,
      minHeight: modal.customHeight,
      padding: _mediaBeside(look) ? null : look.padding,
      backgroundColor: theme.color.background.control.popover,
      borderRadius: BorderRadius.circular(theme.radius.xl3),
      dropShadow: theme.shadow.level6,
      clipBehavior: Clip.antiAlias,
    ).merge(custom);
  }

  Widget _cardOf(BuildContext context, BoxConstraints constraints) {
    final theme = StratumTheme.of(context);
    final look = _lookOf(context, theme, constraints);
    final onTop = look.arrangement == MarketingArrangement.stacked;
    final style = _surfaceOf(context, theme, look);
    final onClose = modal.onClose;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        // The stack is always there, so the slots keep their State when the
        // close button comes or goes.
        child: StackLayout(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            FocusTraversalOrder(
              order: const NumericFocusOrder(1),
              // A screen reader orders by place, where the close button comes
              // before the title: the sort keys read it last, as Tab does.
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                sortKey: const OrdinalSortKey(0),
                // A group of its own, so an order the app's content sets never
                // sorts against the card's.
                child: FocusTraversalGroup(
                  child: ContainerLayout(
                    style: style,
                    child: onTop
                        ? _stacked(context, theme, look)
                        : _mediaBeside(look)
                        ? _besideMedia(context, theme, look)
                        : _beside(context, theme, look),
                  ),
                ),
              ),
            ),
            if (onClose != null)
              _closeOf(context, theme, look, style.margin, onClose),
          ],
        ),
      ),
    );
  }

  /// The close button at the top end of the card inside [margin], last in tab
  /// order.
  Widget _closeOf(
    BuildContext context,
    StratumTheme theme,
    MarketingModalLook look,
    EdgeInsetsGeometry? margin,
    VoidCallback onClose,
  ) {
    final direction = Directionality.of(context);
    final outer = (margin ?? EdgeInsets.zero).resolve(direction);
    // The button centers in a box that holds its tap target, so it draws at
    // the inset whether or not it pads itself out to that target.
    final side = StratumModalCloseButtonMetrics.of(WidgetSize.medium).side;
    final minimum = TapTargetSize.currentMinimum;
    final target = Size(
      math.max(side, minimum.width),
      math.max(side, minimum.height),
    );
    final end = direction == TextDirection.ltr ? outer.right : outer.left;
    final onPicture =
        _graphic == MarketingGraphic.media &&
        look.arrangement != MarketingArrangement.graphicStart;
    return PositionedDirectional(
      top: outer.top + theme.space.sm - (target.height - side) / 2,
      end: end + theme.space.sm - (target.width - side) / 2,
      width: target.width,
      height: target.height,
      child: Semantics(
        container: true,
        sortKey: const OrdinalSortKey(1),
        child: Center(
          child: FocusTraversalOrder(
            order: const NumericFocusOrder(2),
            // Built once the media is laid out, so the button's first frame
            // knows of a placeholder there.
            child: LayoutBuilder(
              // Around the button alone: the card's own action buttons lie on
              // no picture, and keep their look.
              builder: (context, _) => MediaGroundScope(
                picture: ground,
                isOn: onPicture,
                child: _CloseButton(
                  label:
                      modal.closeLabel ??
                      builtInLabelsOf(context).closeButtonLabel,
                  onPicture: onPicture,
                  customStyle: modal.closeButtonStyle,
                  themeMode: modal.themeMode,
                  onClose: onClose,
                ),
              ),
            ),
          ),
        ),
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

  // The surface is read with the media, so the cut corners of a rounded one
  // do not count as dark; the hold keeps a media that has drawn nothing from
  // being read as that surface.
  Widget _mediaOf(StratumTheme theme) => MediaGroundPicture(
    link: ground,
    child: ContainerLayout(
      style: WidgetStyle(
        clipBehavior: Clip.hardEdge,
        backgroundColor: theme.color.background.defaults.surface,
      ),
      child: MediaGroundHold(
        onlyWhileEmpty: true,
        child: _keptGraphic(modal.media!),
      ),
    ),
  );

  Widget _keptGraphic(Widget graphic) =>
      KeyedSubtree(key: graphicKey, child: graphic);

  /// The illustration in its box, or the icon in the brand circle.
  Widget _markOf(StratumTheme theme, MarketingModalLook look) {
    final illustration = modal.illustration;
    if (illustration != null) {
      return ExcludeSemantics(
        child: IllustrationTint(
          color: look.iconColor,
          child: SizedBox.fromSize(
            size: look.graphicSize,
            child: _keptGraphic(illustration),
          ),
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
            child: _keptGraphic(
              modal.icon ??
                  Icon(
                    PhosphorIconsFill.lightbulbFilament,
                    size: _iconSide,
                    color: look.iconColor,
                  ),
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
    final actions = modal.actions ?? _buttonRowOf(theme, look);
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
    return KeyedSubtree(
      key: textKey,
      child: content == null && actions == null
          ? message
          : ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: cross,
              gap: _contentGap,
              children: [
                message,
                // A centered column would hand a slot a loose width. Each key
                // keeps its slot's state while the other comes or goes.
                for (final (key, slot) in [
                  ('contentSlot', content),
                  ('actionsSlot', actions),
                ])
                  if (slot != null)
                    SizedBox(
                      key: ValueKey(key),
                      width: double.infinity,
                      child: slot,
                    ),
              ],
            ),
    );
  }

  Widget? _buttonRowOf(
    StratumTheme theme,
    MarketingModalLook look,
  ) => ModalActionRow.maybe(
    field: modal.textInput,
    primary: modal.primaryButton,
    secondary: modal.secondaryButton,
    tertiary: modal.tertiaryButton,
    flow: switch (modal.actionsPosition ??
        (look.arrangement == MarketingArrangement.stacked
            ? StratumMarketingModalActionsPosition.center
            : StratumMarketingModalActionsPosition.start)) {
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

/// The close button of a marketing card: it moves focus out of the card, then
/// calls the app's callback.
///
/// Sits directly under the card's [FocusTraversalGroup], so the group's own
/// nodes are the card's.
class _CloseButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPicture,
    required this.customStyle,
    required this.themeMode,
    required this.onClose,
  });

  final String label;

  /// Whether the button lies on the card's media.
  final bool onPicture;

  /// The modal's [StratumMarketingModal.closeButtonStyle].
  final StratumModalCloseButtonCustomStyle? customStyle;

  /// The theme mode of the card; null follows the app's.
  final ThemeMode? themeMode;

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    // A node of its own, so the button's focusable nodes are found without
    // reading the group's order.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      child: Builder(
        builder: (buttonContext) => StratumModalCloseButton(
          semanticLabel: label,
          showEscHint: false,
          size: WidgetSize.medium,
          themeMode: themeMode,
          customStyle: onPicture ? _rounded(theme) : customStyle,
          onPressed: () {
            leaveGroupFocus(context, buttonContext);
            onClose();
          },
        ),
      ),
    );
  }

  /// [customStyle] with full corners for the look's fill, unless it sets its
  /// own.
  StratumModalCloseButtonCustomStyle _rounded(StratumTheme theme) {
    final own = customStyle ?? const StratumModalCloseButtonCustomStyle();
    return own.copyWith(
      borderRadius:
          own.borderRadius ?? BorderRadius.circular(theme.radius.full),
    );
  }
}
