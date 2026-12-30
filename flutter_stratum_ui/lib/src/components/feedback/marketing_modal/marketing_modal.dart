/// @docImport 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/show_marketing_modal.dart';
library;

import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_content.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_parts_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/clipped_media_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_content_spec.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/illustration_tint.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/leave_focus.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_first_focus.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Delivers one promotional message, over the page or as a card in it.
///
/// Also called: Promo modal, Announcement. It draws a graphic, the [title], the
/// [description], [content] below them, then its buttons, or [actions] in their
/// place. With a [textInput], the field and the primary button stand in the
/// buttons' place. The graphic is the one slot passed among [icon],
/// [illustration], and [media]; with none, a lightbulb in the brand circle.
///
/// [showMarketingModal] opens it over the page on a [ModalLayout]: a centered
/// modal on a wide window, else a floating or a bottom sheet. A sheet draws the
/// graphic on top whatever [position] says, with [media] at its top edge under
/// the handle, and shares the button row in equal parts. A centered one with
/// its graphic at the start or end and less room than that needs takes the
/// whole look of [StratumMarketingModalPosition.top].
///
/// Over the page, focus starts on the first button that can take it: primary,
/// secondary, tertiary, each one whose style is destructive only after all the
/// others. With no such button it starts on the first other control, else on
/// the modal itself, and never on the [textInput]. In a modal so long that this
/// would scroll the title away, it rests on the modal itself. A screen reader
/// reads a dialog named by the [title] and then the [description]; the show
/// call's own label replaces the title.
///
/// In a page, it is a card on the surface of the centered modal that fills its
/// parent up to the width of its look, moves no focus, and announces nothing.
/// Inside another modal layout, such as a pushed page, it draws its content
/// alone, and that layout's close button and size apply.
///
/// It reports no intrinsic size, so it cannot sit under [IntrinsicWidth] or
/// [IntrinsicHeight]. Over [media] the close button and the handle take the
/// media ground look of what lies under them, with no ground from the app: the
/// strong look while [media] is a `StratumImage` or `StratumVideo` that loads
/// or has failed, or has drawn nothing. What an [Image]'s own builders draw is
/// read as the media.
///
/// ## Use when
///
/// - A new feature or an upgrade offer is announced at a natural pause
///
/// ## Don't use when
///
/// - The message reports an error, a warning, or a system status; use an alert
///   instead
/// - The user must decide before going on; use an alert modal instead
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
    this.showClose = true,
    this.closeButtonStyle,
    this.layoutSize,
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

  /// An image or a video, spanning a side or the top of the modal.
  ///
  /// A `StratumImage`, `StratumVideo`, or `StratumMediaPreview` here has
  /// square corners, so only the modal's own are round. A radius in the style
  /// of an image or a video wins.
  final Widget? media;

  /// Where the graphic sits; start and end follow the text direction. A sheet
  /// draws it on top.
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

  /// Where the buttons sit; when null, in equal parts in a sheet, else at the
  /// center with the graphic on top and at the start with it beside the text.
  final StratumBottomActionsPosition? actionsPosition;

  /// Whether the centered modal shows its close button; a card in a page also
  /// needs [onClose]. A sheet has none.
  final bool showClose;

  /// Runs alone when the close button is pressed: the app then closes the modal
  /// or removes the card.
  ///
  /// Null closes a modal over the page with null, and a card in a page then
  /// shows no close button. Before it runs in a page, focus moves to the next
  /// control outside the card, else to the previous one.
  final VoidCallback? onClose;

  /// The width of the modal layout; null takes medium with the graphic on top,
  /// large with an icon or an illustration beside the text, and huge with
  /// [media] beside it.
  final ModalLayoutSize? layoutSize;

  /// The styles of the modal layout's parts, over the theme's; they draw
  /// nothing inside another modal layout.
  final ModalLayoutCustomStyle? customStyle;

  /// The close button's own style. A color set here wins over the look taken
  /// from [media], an opaque background takes none of that look, and you answer
  /// for the contrast.
  final StratumModalCloseButtonCustomStyle? closeButtonStyle;

  @override
  State<StratumMarketingModal> createState() => _StratumMarketingModalState();
}

class _StratumMarketingModalState extends State<StratumMarketingModal> {
  /// Null outside a modal route.
  ModalContentController? _content;

  /// Carries the text and its slots, with their state, between looks.
  final GlobalKey _textKey = GlobalKey();

  /// Carries the passed graphic, with its state, between looks.
  final GlobalKey _graphicKey = GlobalKey();

  final GlobalKey _titleKey = GlobalKey(debugLabel: 'MarketingTitle');

  /// Ties the media while no control of a modal layout lies on it.
  final MediaGroundPictureLink _unreadPicture = MediaGroundPictureLink();

  final FocusNode _primaryFocus = FocusNode(debugLabel: 'MarketingPrimary');
  final FocusNode _secondaryFocus = FocusNode(debugLabel: 'MarketingSecondary');
  final FocusNode _tertiaryFocus = FocusNode(debugLabel: 'MarketingTertiary');

  /// Around the text input, whose own node the app may hold.
  final FocusNode _fieldFocus = FocusNode(
    debugLabel: 'MarketingField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final content = ModalContentScope.maybeOf(context);
    if (content != _content) _content?.detach(this);
    _content = content;
    _attach();
  }

  @override
  void didUpdateWidget(StratumMarketingModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    _attach();
  }

  @override
  void dispose() {
    _content?.detach(this);
    _primaryFocus.dispose();
    _secondaryFocus.dispose();
    _tertiaryFocus.dispose();
    _fieldFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Read from here: below its own layout, the layout's page stack shows.
    final isNested = ModalPages.maybeOf(context) != null;
    Widget body = _MarketingContent(
      modal: widget,
      textKey: _textKey,
      graphicKey: _graphicKey,
      titleKey: _titleKey,
      unreadPicture: _unreadPicture,
      primaryFocus: _primaryFocus,
      secondaryFocus: _secondaryFocus,
      tertiaryFocus: _tertiaryFocus,
      fieldFocus: _fieldFocus,
    );
    // A card in a page leaves the focus alone.
    if (_content != null) {
      body = ModalFirstFocus(
        preferred: _focusOrder,
        skipped: [_fieldFocus],
        keptInView: _titleKey,
        child: body,
      );
    }
    if (isNested) return body;
    final route = ModalLayoutScope.maybeOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => route == null
          ? _card(context, constraints.maxWidth, body)
          : _overPage(context, constraints.maxWidth, route, body),
    );
  }

  Widget _overPage(
    BuildContext context,
    double maxWidth,
    ModalLayoutScope route,
    Widget body,
  ) {
    final isCentered = route.style == ModalLayoutStyle.modal;
    final room =
        context.deviceWindow.width - 2 * StratumTheme.of(context).space.lg;
    return _layout(
      size: isCentered
          ? _sizeIn(context, math.min(maxWidth, room))
          : widget.layoutSize ?? ModalLayoutSize.medium,
      customStyle: widget.customStyle,
      // A sheet has no close button, and its handle dismisses the route.
      onClose: isCentered ? widget.onClose : null,
      body: body,
    );
  }

  Widget _card(BuildContext context, double maxWidth, Widget body) {
    final size = _sizeIn(context, maxWidth);
    // The parent bounds the card, not the window a modal layout measures.
    final width = math.min(_widthOf(size), maxWidth);
    final onClose = widget.onClose;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        child: Builder(
          builder: (card) => Align(
            alignment: Alignment.topCenter,
            widthFactor: 1,
            heightFactor: 1,
            child: _layout(
              style: ModalLayoutStyle.modal,
              size: size,
              customStyle: ModalLayoutCustomStyle(
                surface: WidgetStyle(width: width.isFinite ? width : null),
              ).merge(widget.customStyle),
              onClose: onClose == null
                  ? null
                  : () {
                      // The close button holds the card's last node.
                      leaveGroupFocus(card, card);
                      onClose();
                    },
              body: body,
            ),
          ),
        ),
      ),
    );
  }

  Widget _layout({
    ModalLayoutStyle? style,
    required ModalLayoutSize size,
    required ModalLayoutCustomStyle? customStyle,
    required VoidCallback? onClose,
    required Widget body,
  }) => ModalPartsScope(
    closeButtonStyle: widget.closeButtonStyle,
    readsCloseLast: true,
    child: ModalLayout(
      style: style,
      size: size,
      showClose: widget.showClose,
      showIndicatorSpace: widget.media == null,
      customStyle: customStyle,
      onClose: onClose,
      body: body,
    ),
  );

  /// The set size, else the one of the look that fits in [room].
  ModalLayoutSize _sizeIn(BuildContext context, double room) {
    final own = widget.layoutSize;
    if (own != null) return own;
    final size = MarketingModalLook.of(
      StratumTheme.of(context),
      position: widget.position,
      graphic: _graphicOf(widget),
    ).size;
    return _widthOf(size) <= room ? size : ModalLayoutSize.medium;
  }

  /// The buttons' nodes by rank, those of destructive buttons last.
  List<FocusNode> get _focusOrder {
    final ranked = [
      (widget.primaryButton, _primaryFocus),
      (widget.secondaryButton, _secondaryFocus),
      (widget.tertiaryButton, _tertiaryFocus),
    ];
    return [
      for (final destructive in [false, true])
        for (final (button, node) in ranked)
          if ((button?.style == StratumButtonStyle.destructive) == destructive)
            node,
    ];
  }

  void _attach() => _content?.attach(
    this,
    ModalContentSpec(name: widget.title, description: widget.description),
  );
}

MarketingGraphic _graphicOf(StratumMarketingModal modal) {
  if (modal.media != null) return MarketingGraphic.media;
  if (modal.illustration != null) return MarketingGraphic.illustration;
  return MarketingGraphic.icon;
}

/// The width a centered modal layout of [size] has in a window with room for
/// it.
double _widthOf(ModalLayoutSize size) => modalContentWidth(
  style: ModalLayoutStyle.modal,
  size: size,
  window: WindowSize.desktop,
  windowWidth: double.infinity,
  edgeMargin: 0,
  modalMargin: 0,
);

/// The graphic, the text, and the buttons of a marketing modal.
///
/// Its context sits under the modal's given theme mode, which the modal's own
/// `State` context does not.
class _MarketingContent extends StatelessWidget {
  const new({
    required this.modal,
    required this.textKey,
    required this.graphicKey,
    required this.titleKey,
    required this.unreadPicture,
    required this.primaryFocus,
    required this.secondaryFocus,
    required this.tertiaryFocus,
    required this.fieldFocus,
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

  final GlobalKey titleKey;

  /// Takes the media where the modal layout's own link does not.
  final MediaGroundPictureLink unreadPicture;

  final FocusNode primaryFocus;
  final FocusNode secondaryFocus;
  final FocusNode tertiaryFocus;
  final FocusNode fieldFocus;

  MarketingGraphic get _graphic => _graphicOf(modal);

  @override
  Widget build(BuildContext context) =>
      // A group of its own, so an order the app's content sets never sorts
      // against the layout's.
      FocusTraversalGroup(child: LayoutBuilder(builder: _contentOf));

  /// The look of the modal's position, or the top one in a sheet and in less
  /// width than that needs.
  MarketingModalLook _lookOf(
    StratumTheme theme, {
    required bool isSheet,
    required double width,
  }) {
    if (!isSheet) {
      final look = MarketingModalLook.of(
        theme,
        position: modal.position,
        graphic: _graphic,
      );
      if (width >= _widthOf(look.size)) return look;
    }
    return MarketingModalLook.top(theme, graphic: _graphic, isSheet: isSheet);
  }

  Widget _contentOf(BuildContext context, BoxConstraints constraints) {
    final theme = StratumTheme.of(context);
    final parts = ModalPartsScope.maybeOf(context);
    final isSheet = parts?.isSheet ?? false;
    final width = constraints.maxWidth;
    final look = _lookOf(theme, isSheet: isSheet, width: width);
    // At the start the media lies under neither the close button nor a handle.
    final picture = look.arrangement == MarketingArrangement.graphicStart
        ? null
        : parts?.picture;
    final text = _textOf(context, theme, look, isSheet: isSheet);
    if (look.arrangement == MarketingArrangement.stacked) {
      return _stacked(theme, look, text, picture);
    }
    return _graphic == MarketingGraphic.media
        ? _besideMedia(theme, look, text, picture, look.mediaSideIn(width))
        : _beside(theme, look, text);
  }

  Widget _stacked(
    StratumTheme theme,
    MarketingModalLook look,
    Widget text,
    MediaGroundPictureLink? picture,
  ) {
    final onMedia = _graphic == MarketingGraphic.media;
    return ColumnLayout(
      style: WidgetStyle(padding: look.padding),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: look.gap,
      children: [
        if (onMedia)
          ContainerLayout(ratio: _mediaRatio, child: _mediaOf(theme, picture))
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

  Widget _beside(StratumTheme theme, MarketingModalLook look, Widget text) {
    final graphic = _markOf(theme, look);
    final wide = Expanded(child: text);
    return RowLayout(
      style: WidgetStyle(padding: look.padding),
      crossAxisAlignment: look.graphicAlignment,
      gap: look.gap,
      children: look.arrangement == MarketingArrangement.graphicEnd
          ? [wide, graphic]
          : [graphic, wide],
    );
  }

  /// The media fills a [side] px wide side, at least as tall as wide; the text
  /// carries that width as an inset, so the media grows with the text.
  Widget _besideMedia(
    StratumTheme theme,
    MarketingModalLook look,
    Widget text,
    MediaGroundPictureLink? picture,
    double side,
  ) {
    final atEnd = look.arrangement == MarketingArrangement.graphicEnd;
    final inset = side + look.gap;
    return StackLayout(
      fit: StackFit.passthrough,
      children: [
        ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          style: WidgetStyle(
            minHeight: side,
            padding: EdgeInsetsDirectional.only(
              start: atEnd ? look.padding.start : inset,
              end: atEnd ? inset : look.padding.end,
            ),
          ),
          children: [text],
        ),
        PositionedDirectional(
          start: atEnd ? null : 0,
          end: atEnd ? 0 : null,
          top: 0,
          bottom: 0,
          width: side,
          child: _mediaOf(theme, picture),
        ),
      ],
    );
  }

  // The surface is read with the media, so the cut corners of a rounded one
  // do not count as dark; the hold keeps a media that has drawn nothing from
  // being read as that surface. No layout box: it would round its own corners
  // to the modal's, and those would count as dark.
  Widget _mediaOf(StratumTheme theme, MediaGroundPictureLink? picture) =>
      MediaGroundPicture(
        link: picture ?? unreadPicture,
        child: ClipRect(
          child: ColoredBox(
            color: theme.color.background.defaults.surface,
            child: MediaGroundHold(
              onlyWhileEmpty: true,
              child: ClippedMediaScope(child: _keptGraphic(modal.media!)),
            ),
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
    MarketingModalLook look, {
    required bool isSheet,
  }) {
    final color = theme.color.text.defaults.primary;
    final textAlign = look.textAlign;
    final cross = textAlign == TextAlign.center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.stretch;
    final content = modal.content;
    final actions =
        modal.actions ?? _buttonRowOf(theme, look, isSheet: isSheet);
    final message = ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: cross,
      gap: _textGap,
      children: [
        Semantics(
          key: titleKey,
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

  /// The button row, read as one group: beside a tall picture, a screen reader
  /// would otherwise read wrapped buttons column by column.
  Widget? _buttonRowOf(
    StratumTheme theme,
    MarketingModalLook look, {
    required bool isSheet,
  }) {
    final field = modal.textInput;
    final row = ModalActionRow.maybe(
      field: field == null
          ? null
          : Focus(focusNode: fieldFocus, includeSemantics: false, child: field),
      primary: modal.primaryButton,
      secondary: modal.secondaryButton,
      tertiary: modal.tertiaryButton,
      primaryFocus: primaryFocus,
      secondaryFocus: secondaryFocus,
      tertiaryFocus: tertiaryFocus,
      position:
          modal.actionsPosition ??
          (isSheet
              ? StratumBottomActionsPosition.horizontal
              : look.arrangement == MarketingArrangement.stacked
              ? StratumBottomActionsPosition.center
              : StratumBottomActionsPosition.start),
      primaryLast: false,
      space: theme.space,
    );
    return row == null
        ? null
        : Semantics(container: true, explicitChildNodes: true, child: row);
  }
}
