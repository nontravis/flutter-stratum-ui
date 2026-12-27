import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/solid_fill.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/common/style/backdrop_root.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_body.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_card_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_content_change.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_inline_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_stack.dart'
    show ToastCardContent;
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_surface_colors.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The close time of a notice: 4 s with no button or link, 8 s with any, and
/// none for a busy one, or for one with an action under a screen reader.
Duration? toastCloseTime({
  required bool hasAction,
  required bool screenReader,
  bool isBusy = false,
}) {
  if (isBusy || (hasAction && screenReader)) return null;
  return Duration(seconds: hasAction ? 8 : 4);
}

/// The card's gap between the icon and the text, which Figma leaves unbound
/// to a token.
const double _largeCardIconGap = 16;
const double _mediumCardIconGap = 8;

/// The least width the text of a card keeps beside its icon before the icon
/// moves above it, which Figma binds to no token.
const double _largeCardTextLeastWidth = 200;
const double _mediumCardTextLeastWidth = 180;

/// The width of the strong accent's ring.
const double _strongRingWidth = 1;

/// The least width the text of an inline row keeps beside its buttons before
/// they move under it, which Figma binds to no token.
const double _inlineTextLeastWidth = 120;

// The reading order of the notice's parts, each a semantics sort key.
const double _kIconOrder = 0;
const double _kTitleOrder = 1;
const double _kMessageOrder = 2;
const double _kActionsOrder = 3;
const double _kCloseOrder = 4;

// The tab order of the buttons and the link, which come before the close
// button whatever the geometry.
const double _kActionsFocusOrder = 0;
const double _kCloseFocusOrder = 1;

/// The keys of the two parts that hold controls, so the one that stays keeps
/// its element and focus when the other comes or goes.
const Key _actionsKey = ValueKey('actions');
const Key _closeKey = ValueKey('close');

/// The Figma look of one notice in its layout, size, and accent: the icon
/// unless turned off, the title and the message, the notice's own buttons
/// and link, and the close button unless turned off, every visual value from
/// theme tokens. A busy notice draws a spinner for the icon and keeps the
/// close button.
///
/// The host builds it unless an app `builder` replaces it; an app also draws
/// it on its own, outside any host, or inside its own look. Drawn alone it
/// starts no timer, makes no announcement, and adds no motion but a busy
/// notice's spinner: a tap on a button or the link runs its callback, then
/// the notice's `close`, which the close button runs too and which is the
/// one way it leaves.
/// A compact notice with no title, button, or link hugs its content under a
/// loose width and fills a tight one.
/// Give it a bounded width, as a child of a `Column` or a box with a
/// width: every notice but a pill fills the width it gets, so an unbounded
/// width, as in a `Row` or a horizontal list, throws a layout error.
class StratumToastPlainLook extends StatelessWidget {
  const new({super.key, required this.notice, this.corners});

  final StratumToastNotice notice;

  /// The surface's corners at the theme-token layer, null keeping the Figma
  /// radius of the notice's layout and size, and square for a solid notice;
  /// the host passes a float notice's, curved next to a screen corner.
  final BorderRadius? corners;

  @override
  Widget build(BuildContext context) {
    final drawn = notice.drawnLayout;
    final isPill = drawn == StratumToastLayout.compact;
    return _ToastFace(
      notice: notice.copyWith(
        layout: drawn,
        // A pill's round ends would break a bar.
        accent: isPill && notice.accent == StratumFeedbackAccent.medium
            ? StratumFeedbackAccent.light
            : notice.accent,
        // A busy pill still draws its close button.
        showCloseable: !isPill && notice.showCloseable,
      ),
      isCompact: notice.layout == StratumToastLayout.compact,
      corners: corners,
    );
  }
}

/// The look of one notice as drawn: its layout, accent, and show closeable
/// already hold what [StratumToastPlainLook] draws.
class _ToastFace extends StatelessWidget {
  const new({
    required this.notice,
    required this.isCompact,
    required this.corners,
  });

  final StratumToastNotice notice;

  /// Whether the call asked for the compact layout, whichever one it draws.
  final bool isCompact;
  final BorderRadius? corners;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = _ToastColors.of(context, theme, notice.kind, notice.accent);
    final metrics = StratumToastMetrics.of(notice.layout, notice.size);
    final change = ToastChangeScope.maybeOf(context);
    final look = _style(context, theme, colors, metrics);
    final lineSlack = _lineSlack(theme, look);
    var style = lineSlack == 0
        ? look
        : look.copyWith(
            padding: look.padding?.subtract(
              SpaceDirectional.insetOnly(bottom: lineSlack),
            ),
          );
    // Only while the content changes, so a theme change stays as it is.
    if (change != null && change.isChanging) {
      style = style.copyWith(
        animationStyle: AnimationStyle(
          duration: change.duration,
          curve: change.curve,
        ),
      );
    }
    final hasBar =
        notice.accent == StratumFeedbackAccent.medium && style.border == null;
    final isPill = notice.layout == StratumToastLayout.compact;
    // The corner eases the width an update gives a compact notice, so its
    // padding and least size take their new values at once: easing them too
    // would give the corner a new size to ease to on every frame. Drawn alone,
    // nothing eases.
    final cornerEases = isCompact && change != null;
    final padding = cornerEases ? style.padding : null;
    final leastSize = BoxConstraints(
      // A row fills the width it gets, up to its own greatest one.
      minWidth: isPill
          ? style.minWidth ?? 0
          : style.maxWidth ?? double.infinity,
      minHeight: style.minHeight ?? 0,
    );
    if (cornerEases) {
      style = style.copyWith(padding: null, minWidth: null, minHeight: null);
    }
    // The surface paints through AnimatedStyledBox itself, the box under every
    // box layout, for its box builder: the bar takes the corners of the frame
    // the box draws. One wrapper for every accent, so a change to or from the
    // medium one keeps the content mounted.
    final surface = AnimatedStyledBox(
      style: isPill || cornerEases
          ? style
          : style.copyWith(width: double.infinity),
      boxBuilder: (frame, box) => _AccentBar(
        color: hasBar ? colors.icon : null,
        width: metrics.barWidth,
        side: _barSide(context),
        corners:
            frame.borderRadius?.resolve(Directionality.of(context)) ??
            BorderRadius.zero,
        duration: change != null && change.isChanging ? change.duration : null,
        child: cornerEases
            ? ConstrainedBox(constraints: leastSize, child: box)
            : box,
      ),
      // A pressed ghost button blurs its backdrop; near the edge the blur
      // would read the page past the notice. Inside the box, so the drop
      // shadow stays out of the layer.
      child: BackdropRoot(
        child: Padding(
          padding: padding == null ? notice.insets : padding.add(notice.insets),
          child: ToastCardContent(
            cutsToWidth: cornerEases,
            child: _content(context, colors, metrics, lineSlack),
          ),
        ),
      ),
    );
    // A solid notice's surface declares the one solid color it paints,
    // opacity folded, on both edges.
    // The host sizes and places every look, so a float one is the surface
    // alone.
    return notice.placement is StratumToastSolid
        ? SystemBarFill(color: solidFillColor(style), child: surface)
        : surface;
  }

  /// The notice's surface style, each later source winning: the Figma
  /// tokens of its layout, size, kind, and accent, the app-wide notice
  /// defaults, the page's `snack` layer, then the call's `customStyle`,
  /// resolved for the window size.
  ///
  /// Resolved before the surface declares its fill to the system bars and
  /// sets its width: an `.at()` override replaces the whole field.
  WidgetStyle _style(
    BuildContext context,
    StratumTheme theme,
    _ToastColors colors,
    StratumToastMetrics metrics,
  ) =>
      WidgetStyle(
            backgroundColor: colors.fill,
            border: _border(theme, colors, metrics),
            borderRadius:
                corners ??
                (notice.placement is StratumToastSolid
                    ? BorderRadius.zero
                    : BorderRadius.circular(
                        toastRadiusOf(
                          context,
                          drawn: notice.layout,
                          size: notice.size,
                          isBusy: notice.isBusy,
                          pageSnack: notice.pageSnack,
                          customStyle: notice.customStyle,
                        ),
                      )),
            dropShadow: theme.shadow.level4,
            padding: _padding(theme),
            minWidth: metrics.minWidth,
            minHeight: metrics.minHeight,
          )
          .merge(
            StratumComponentDefaults.partsOf<WidgetStyle>(
              context,
              StratumToastHost,
            ),
          )
          .merge(notice.pageSnack)
          .merge(notice.customStyle)
          .resolvedIn(context);

  /// The light accent's thin ring, or the strong accent's ring, which a
  /// medium card with no kind alone goes without; the medium accent's bar is
  /// [_AccentBar].
  Border? _border(
    StratumTheme theme,
    _ToastColors colors,
    StratumToastMetrics metrics,
  ) {
    final isBare =
        notice.layout == StratumToastLayout.card &&
        notice.kind == null &&
        _isMedium;
    return switch (notice.accent) {
      StratumFeedbackAccent.light => Border.all(
        color: colors.ring,
        width: metrics.ringWidth,
      ),
      StratumFeedbackAccent.medium => null,
      StratumFeedbackAccent.strong =>
        isBare
            ? null
            : Border.all(
                color: theme.color.border.control.solidOnColor,
                width: _strongRingWidth,
              ),
    };
  }

  /// The side of the medium accent's bar: on top of a card and at the start of
  /// an inline row.
  AxisDirection _barSide(BuildContext context) => switch (notice.layout) {
    StratumToastLayout.card => AxisDirection.up,
    // A pill draws no bar.
    StratumToastLayout.inline || StratumToastLayout.compact =>
      Directionality.of(context) == TextDirection.rtl
          ? AxisDirection.right
          : AxisDirection.left,
  };

  /// The Figma padding of the notice's layout, size, and accent; an inline
  /// row's start side widens past its medium accent's bar.
  EdgeInsetsGeometry _padding(StratumTheme theme) {
    final space = theme.space;
    final hasBar = notice.accent == StratumFeedbackAccent.medium;
    return switch ((notice.layout, _isMedium)) {
      (StratumToastLayout.compact, _) => toastPillPaddingOf(theme, notice.size),
      (StratumToastLayout.card, false) => SpaceDirectional.insetAll(space.lg),
      (StratumToastLayout.card, true) => SpaceDirectional.insetOnly(
        start: space.sm,
        top: space.sm,
        end: space.sm,
        bottom: space.md,
      ),
      (StratumToastLayout.inline, false) => SpaceDirectional.insetOnly(
        start: hasBar ? space.md : space.sm,
        top: space.xs2,
        end: space.sm,
        bottom: space.xs2,
      ),
      (StratumToastLayout.inline, true) => SpaceDirectional.insetOnly(
        start: hasBar ? space.md : space.sm,
        top: space.xs4,
        end: space.xs2,
        bottom: space.xs4,
      ),
    };
  }

  /// The part of Figma's bottom padding a card of a message alone hands to its
  /// row, so one line can sit on the card's middle; a padding set in a style
  /// stays whole.
  double _lineSlack(StratumTheme theme, WidgetStyle look) {
    final isMessageAlone =
        notice.layout == StratumToastLayout.card &&
        notice.title == null &&
        !_hasActions;
    final padding = _padding(theme);
    if (!isMessageAlone || look.padding != padding) return 0;
    final EdgeInsets(:top, :bottom) = padding.resolve(TextDirection.ltr);
    return bottom - top;
  }

  bool get _hasActions =>
      notice.primaryButton != null ||
      notice.secondaryButton != null ||
      notice.link != null;

  bool get _isMedium => StratumToastMetrics.isMediumStep(notice.size);

  /// The parts in the notice's layout, read and focused in the order icon,
  /// title, message, buttons and link, then the close button.
  Widget _content(
    BuildContext context,
    _ToastColors colors,
    StratumToastMetrics metrics,
    double lineSlack,
  ) {
    final theme = context.theme;
    final space = theme.space;
    final title = notice.title;
    final titleText = title == null
        ? null
        : _text(context, title, colors, isTitle: true);
    final messageText = _text(context, notice.message, colors, isTitle: false);
    final titleWidget = titleText == null
        ? null
        : _ordered(_kTitleOrder, _namingKind(context, titleText));
    final message = _ordered(
      _kMessageOrder,
      titleText == null ? _namingKind(context, messageText) : messageText,
    );
    final icon = _icon(context, colors, metrics);
    final actions = _actions(theme, colors);
    final orderedActions = actions == null
        ? null
        : FocusTraversalOrder(
            key: _actionsKey,
            order: const NumericFocusOrder(_kActionsFocusOrder),
            child: _ordered(_kActionsOrder, actions),
          );
    final close = notice.showCloseable || notice.isBusy
        ? FocusTraversalOrder(
            key: _closeKey,
            order: const NumericFocusOrder(_kCloseFocusOrder),
            child: _ordered(_kCloseOrder, _close(colors)),
          )
        : null;
    final layout = switch (notice.layout) {
      StratumToastLayout.card => ToastCardLook(
        icon: icon,
        title: titleWidget,
        message: message,
        actions: orderedActions,
        close: close,
        closeGap: space.md,
        iconGap: _isMedium ? _mediumCardIconGap : _largeCardIconGap,
        contentGap: _isMedium ? space.sm : space.md,
        textGap: metrics.textGap,
        textLeastWidth: _isMedium
            ? _mediumCardTextLeastWidth
            : _largeCardTextLeastWidth,
        iconLineHeight: _isMedium
            ? firstLineHeightOf(
                context,
                (title == null ? _messageStyle : _titleStyle).build(context),
              )
            : null,
        lineSlack: lineSlack,
      ),
      StratumToastLayout.inline => ToastInlineLook(
        icon: icon,
        title: titleWidget,
        message: message,
        actions: orderedActions,
        close: close,
        iconSize: metrics.iconSize,
        gap: _isMedium ? space.xs2 : space.sm,
        textGap: metrics.textGap,
        lineHeight: toastLineBoxOf(theme, notice.layout),
        textPadding: toastTextPaddingOf(theme, notice.layout),
        textLeastWidth: _inlineTextLeastWidth,
        runGap: _isMedium ? space.zero : space.xs4,
        stackedBottomSpace: math.max(
          0,
          space.sm - (_isMedium ? space.xs4 : space.xs2),
        ),
        minHeight: _rowMinHeight(theme, metrics),
      ),
      StratumToastLayout.compact => ToastInlineLook(
        hugsWidth: true,
        icon: icon,
        title: null,
        message: message,
        actions: null,
        close: close,
        iconSize: metrics.iconSize,
        gap: space.xs4,
        textGap: metrics.textGap,
        textSidePadding: _isMedium ? space.xs4 : space.xs2,
        lineHeight: toastLineBoxOf(theme, notice.layout),
        textPadding: toastTextPaddingOf(theme, notice.layout),
        textLeastWidth: _inlineTextLeastWidth,
        runGap: space.zero,
        stackedBottomSpace: space.zero,
        minHeight: _rowMinHeight(theme, metrics),
      ),
    };
    return FocusTraversalGroup(policy: OrderedTraversalPolicy(), child: layout);
  }

  /// [text] with the icon's label read before it when no icon draws.
  Widget _namingKind(BuildContext context, Widget text) {
    final label = _iconLabel(context);
    if (notice.showIcon || label == null) return text;
    return Semantics(label: label, child: text);
  }

  /// What a screen reader hears for the icon: the kind's name, then the
  /// loading label while busy; null with neither.
  String? _iconLabel(BuildContext context) {
    final parts = [
      ?notice.kindLabel,
      if (notice.isBusy) builtInLabelsOf(context).loadingLabel,
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// The inline row's least height inside the padding.
  double _rowMinHeight(StratumTheme theme, StratumToastMetrics metrics) {
    final minHeight = metrics.minHeight ?? 0;
    final vertical = _padding(theme).resolve(TextDirection.ltr).vertical;
    return minHeight > vertical ? minHeight - vertical : 0;
  }

  /// The title or the message in the Figma type of the notice's layout; it
  /// wraps and is never cut.
  Widget _text(
    BuildContext context,
    String text,
    _ToastColors colors, {
    required bool isTitle,
  }) {
    final style = isTitle ? _titleStyle : _messageStyle;
    return Text(
      text,
      softWrap: true,
      style: style
          .color(colors.text)
          .shadows(colors.textShadows)
          .build(context),
    );
  }

  StratumTextStyle get _titleStyle => StratumTextStyle.body.s14.semiBold;

  StratumTextStyle get _messageStyle => switch (notice.layout) {
    StratumToastLayout.card => StratumTextStyle.paragraph.s14.regular,
    StratumToastLayout.inline ||
    StratumToastLayout.compact => StratumTextStyle.body.s14.regular,
  };

  /// A spinner while busy, else the notice's icon, else the kind's, in a box
  /// of the icon size it cannot outgrow, named by [_iconLabel]; null with
  /// show icon off. A notice with no kind draws the info icon.
  Widget? _icon(
    BuildContext context,
    _ToastColors colors,
    StratumToastMetrics metrics,
  ) {
    if (!notice.showIcon) return null;
    final size = metrics.iconSize;
    final icon = ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: ClipRect(
          child: notice.isBusy
              ? StratumSpinnerIndeterminate(
                  customSize: size,
                  customStyle: WidgetStyle(foregroundColor: colors.icon),
                )
              : IconTheme(
                  data: IconThemeData(
                    color: colors.icon,
                    size: size,
                    shadows: colors.textShadows,
                  ),
                  child:
                      notice.icon ??
                      Icon(
                        _iconOf(notice.kind),
                        color: colors.icon,
                        size: size,
                      ),
                ),
        ),
      ),
    );
    final label = _iconLabel(context);
    if (label == null) return icon;
    // `container: true` gives the icon its own semantics node; a bare
    // `Icon.semanticLabel` merges into the nearest node above it.
    return Semantics(
      container: true,
      label: label,
      sortKey: const OrdinalSortKey(_kIconOrder),
      child: icon,
    );
  }

  /// The kind's icon: every kind differs by icon as well as color.
  static IconData _iconOf(FeedbackState? kind) => switch (kind) {
    FeedbackState.positive => PhosphorIconsFill.checkCircle,
    FeedbackState.info || null => PhosphorIconsFill.info,
    FeedbackState.warning => PhosphorIconsFill.warning,
    FeedbackState.negative => PhosphorIconsFill.warningCircle,
  };

  /// The notice's own buttons and link in the Figma order of the layout, null
  /// with none; each unset style, size, and mode takes its slot's default,
  /// and a tap on any runs its callback, then closes the notice.
  Widget? _actions(StratumTheme theme, _ToastColors colors) =>
      MessageActionRow.maybe(
        primary: notice.primaryButton,
        secondary: notice.secondaryButton,
        link: notice.link,
        afterPress: notice.close,
        primaryStyle: _primaryStyle(notice.kind, notice.accent),
        secondaryStyle: StratumButtonStyle.ghost,
        order: switch (notice.layout) {
          StratumToastLayout.card => MessageRowOrder.block,
          StratumToastLayout.inline ||
          StratumToastLayout.compact => MessageRowOrder.inline,
        },
        size: notice.size,
        theme: theme,
        themeMode: colors.contentMode,
        primaryThemeMode: colors.primaryMode,
        secondaryThemeMode: colors.secondaryMode,
        linkColor: colors.link,
      );

  /// The primary button's Figma style: shaded on the light and medium
  /// accents, and on the strong accent filled on a kind's color, or filled
  /// brand on the inverse surface of a notice with no kind.
  static StratumButtonStyle _primaryStyle(
    FeedbackState? kind,
    StratumFeedbackAccent accent,
  ) => switch ((accent, kind)) {
    (StratumFeedbackAccent.strong, null) => StratumButtonStyle.filledBrand,
    (StratumFeedbackAccent.strong, _) => StratumButtonStyle.filled,
    (StratumFeedbackAccent.light || StratumFeedbackAccent.medium, _) =>
      StratumButtonStyle.shaded,
  };

  /// The close button, labeled by the notice's close label; a tap closes
  /// the notice, and the host returns focus.
  ///
  /// It shows no tooltip: a tooltip opened by focus would take the first
  /// Esc, which closes the notice.
  Widget _close(_ToastColors colors) {
    final color = colors.close;
    return StratumModalCloseButton(
      semanticLabel: notice.closeLabel,
      tooltip: '',
      showEscHint: false,
      size: WidgetSize.small,
      themeMode: colors.contentMode,
      customStyle: color == null
          ? null
          : StratumModalCloseButtonCustomStyle(foreground: color),
      onPressed: notice.close,
    );
  }

  /// [child] on its own semantics node, sorted at [order] among its
  /// siblings so a screen reader keeps the Figma order.
  static Widget _ordered(double order, Widget child) =>
      Semantics(container: true, sortKey: OrdinalSortKey(order), child: child);
}

/// The colors and theme modes one notice draws for its kind and accent, as
/// Figma gives them for both layouts.
///
/// A warning on the strong accent is the one exception: its yellow fill
/// keeps the light theme's text, icon, link, and close colors in every
/// theme, and its secondary button follows them.
class _ToastColors {
  const new({
    required this.fill,
    required this.text,
    required this.icon,
    required this.ring,
    required this.link,
    required this.textShadows,
    required this.close,
    required this.contentMode,
    required this.primaryMode,
    required this.secondaryMode,
  });

  final Color fill;

  /// The color of the title and the message.
  final Color text;
  final Color icon;

  /// The color of the light accent's ring.
  final Color ring;
  final Color link;
  final List<Shadow> textShadows;

  /// The color of the close button's X; null keeps the button's own.
  final Color? close;

  /// The theme mode of the link and the close button; null follows the
  /// app's.
  final ThemeMode? contentMode;

  /// The theme mode of the primary button; null takes [contentMode].
  final ThemeMode? primaryMode;

  /// The theme mode of the secondary button; null takes [contentMode].
  final ThemeMode? secondaryMode;

  static _ToastColors of(
    BuildContext context,
    StratumTheme theme,
    FeedbackState? kind,
    StratumFeedbackAccent accent,
  ) {
    final c = theme.color;
    if (accent != StratumFeedbackAccent.strong) {
      return _ToastColors(
        fill: toastFillOf(theme, kind, accent),
        text: c.text.defaults.primary,
        icon: toastSoftIconOf(theme, kind),
        ring: c.border.defaults.normal,
        link: c.text.color.blue,
        textShadows: const [],
        close: null,
        contentMode: null,
        primaryMode: null,
        secondaryMode: null,
      );
    }
    return switch (kind) {
      null => _inverse(theme, toastFillOf(theme, kind, accent)),
      FeedbackState.warning => _lightOn(
        context,
        toastFillOf(theme, kind, accent),
      ),
      FeedbackState.info => _onColor(theme, toastFillOf(theme, kind, accent)),
      FeedbackState.negative => _onColor(
        theme,
        toastFillOf(theme, kind, accent),
      ),
      FeedbackState.positive => _onColor(
        theme,
        toastFillOf(theme, kind, accent),
      ),
    };
  }

  /// The strong accent with no kind: [fill] is the inverse of the app's
  /// surface. The secondary button draws in the mode of [fill], and on a
  /// light [fill] the other controls do too.
  static _ToastColors _inverse(StratumTheme theme, Color fill) {
    final c = theme.color;
    final isLight =
        ThemeData.estimateBrightnessForColor(fill) == Brightness.light;
    return _ToastColors(
      fill: fill,
      text: c.text.defaults.primaryInverse,
      icon: c.icon.defaults.primaryInverse,
      ring: c.border.defaults.normal,
      link: c.text.defaults.primaryInverse,
      textShadows: const [],
      close: c.icon.defaults.primaryInverse,
      contentMode: isLight ? ThemeMode.light : null,
      primaryMode: null,
      secondaryMode: isLight ? ThemeMode.light : ThemeMode.dark,
    );
  }

  /// A strong fill of a kind with the on-color text, icon, and link.
  static _ToastColors _onColor(StratumTheme theme, Color fill) {
    final c = theme.color;
    return _ToastColors(
      fill: fill,
      text: c.text.defaults.primaryOnColor,
      icon: c.icon.defaults.primaryOnColor,
      ring: c.border.defaults.normal,
      link: c.text.defaults.primaryOnColor,
      textShadows: theme.shadow.text,
      close: c.icon.defaults.primaryOnColor,
      contentMode: null,
      primaryMode: ThemeMode.dark,
      secondaryMode: ThemeMode.dark,
    );
  }

  /// The strong warning: [fill] under the light theme's content colors.
  static _ToastColors _lightOn(BuildContext context, Color fill) {
    final light = StratumTheme.of(context, themeMode: ThemeMode.light).color;
    return _ToastColors(
      fill: fill,
      text: light.text.defaults.primary,
      icon: light.icon.defaults.primary,
      ring: light.border.defaults.normal,
      link: light.text.defaults.primary,
      textShadows: const [],
      close: null,
      contentMode: ThemeMode.light,
      primaryMode: ThemeMode.dark,
      secondaryMode: null,
    );
  }
}

/// Paints the medium accent's bar over [child], the surface, easing to a new
/// color from the one on screen; a bar that comes or goes fades.
class _AccentBar extends StatefulWidget {
  const new({
    required this.color,
    required this.width,
    required this.side,
    required this.corners,
    required this.duration,
    required this.child,
  });

  /// Null for no bar.
  final Color? color;

  /// The bar's thickness, in logical px.
  final double width;

  /// The surface side the bar runs along.
  final AxisDirection side;

  /// The corners the surface draws in this frame.
  final BorderRadius corners;

  /// The time a new color takes, null to show it at once.
  final Duration? duration;
  final Widget child;

  @override
  State<_AccentBar> createState() => _AccentBarState();
}

class _AccentBarState extends State<_AccentBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    value: 1,
  );
  late final CurvedAnimation _progress = CurvedAnimation(
    parent: _motion,
    curve: Curves.easeInOutSine,
  );

  /// The color the running ease started at, null from no bar.
  Color? _from;

  /// The color on the way from [_from] to [to].
  Color? _easedTo(Color? to) =>
      _progress.value >= 1 ? to : Color.lerp(_from, to, _progress.value);

  @override
  void didUpdateWidget(_AccentBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final duration = widget.duration;
    if (duration == null) {
      if (_motion.isAnimating) _motion.value = 1;
      return;
    }
    if (oldWidget.color == widget.color) return;
    _from = _easedTo(oldWidget.color);
    _motion
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _progress.dispose();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    builder: (context, child) {
      final color = _easedTo(widget.color);
      return CustomPaint(
        foregroundPainter: color == null
            ? null
            : _AccentBand(
                color: color,
                width: widget.width,
                side: widget.side,
                corners: widget.corners,
              ),
        child: child,
      );
    },
    child: widget.child,
  );
}

/// One side's accent bar inside the surface: what lies between the surface's
/// rounded rect and the same rect inset by [width] on that side, so both of
/// the bar's edges curve with the corners.
class _AccentBand extends CustomPainter {
  const new({
    required this.color,
    required this.width,
    required this.side,
    required this.corners,
  });

  final Color color;
  final double width;
  final AxisDirection side;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) {
    final card = Offset.zero & size;
    final inset = switch (side) {
      AxisDirection.up => EdgeInsets.only(top: width),
      AxisDirection.down => EdgeInsets.only(bottom: width),
      AxisDirection.left => EdgeInsets.only(left: width),
      AxisDirection.right => EdgeInsets.only(right: width),
    };
    canvas
      ..save()
      ..clipPath(_barStrip(card))
      ..drawDRRect(
        corners.toRRect(card),
        corners.toRRect(inset.deflateRect(card)),
        Paint()..color = color,
      )
      ..restore();
  }

  static Radius _swapped(Radius radius) =>
      Radius.elliptical(radius.y, radius.x);

  /// Where the band has area: the bar's width along its side, plus a box at
  /// each of that side's corners, as long as the corner's radius and as deep
  /// as the radius and the width. Past them the band's two edges coincide,
  /// and antialiasing each apart would leave a hairline.
  Path _barStrip(Rect card) {
    final outer = corners.toRRect(card).scaleRadii();
    // Whether the bar's side runs top to bottom.
    final isUpright = axisDirectionToAxis(side) == Axis.horizontal;
    // Past the card's own edges, so the clip softens none of the band's.
    final bounds = card.inflate(1);
    // The box from the bar's side inwards over [depth], [from] to [to] along.
    Rect box(double from, double to, double depth) => switch (side) {
      AxisDirection.up => Rect.fromLTRB(from, bounds.top, to, card.top + depth),
      AxisDirection.down => Rect.fromLTRB(
        from,
        card.bottom - depth,
        to,
        bounds.bottom,
      ),
      AxisDirection.left => Rect.fromLTRB(
        bounds.left,
        from,
        card.left + depth,
        to,
      ),
      AxisDirection.right => Rect.fromLTRB(
        card.right - depth,
        from,
        bounds.right,
        to,
      ),
    };
    // The side's two corners, each as its radius along the side and inwards.
    final (first, last) = switch (side) {
      AxisDirection.up => (outer.tlRadius, outer.trRadius),
      AxisDirection.down => (outer.blRadius, outer.brRadius),
      AxisDirection.left => (
        _swapped(outer.tlRadius),
        _swapped(outer.blRadius),
      ),
      AxisDirection.right => (
        _swapped(outer.trRadius),
        _swapped(outer.brRadius),
      ),
    };
    final start = isUpright ? bounds.top : bounds.left;
    final end = isUpright ? bounds.bottom : bounds.right;
    final cardStart = isUpright ? card.top : card.left;
    final cardEnd = isUpright ? card.bottom : card.right;
    return Path()
      ..addRect(box(start, end, width))
      ..addRect(box(start, cardStart + first.x, width + first.y))
      ..addRect(box(cardEnd - last.x, end, width + last.y));
  }

  @override
  bool shouldRepaint(_AccentBand oldDelegate) =>
      color != oldDelegate.color ||
      width != oldDelegate.width ||
      side != oldDelegate.side ||
      corners != oldDelegate.corners;
}
