import 'package:flutter/rendering.dart' show RenderDecoratedBox, RenderObject;
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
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
import 'package:flutter_stratum_ui/src/components/common/style/backdrop_root.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_card_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_content_change.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_inline_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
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
const double _mediumCardIconGap = 16;
const double _smallCardIconGap = 8;

/// The least width the text of a card keeps beside its icon before the icon
/// moves above it, which Figma binds to no token.
const double _mediumCardTextLeastWidth = 200;
const double _smallCardTextLeastWidth = 180;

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
/// Give it a bounded width, as a child of a `Column` or a box with a
/// width: it fills the width it gets, so an unbounded width, as in a `Row`
/// or a horizontal list, throws a layout error.
class StratumToastPlainLook extends StatelessWidget {
  const new({super.key, required this.notice, this.corners});

  final StratumToastNotice notice;

  /// The surface's corners at the theme-token layer, null keeping the Figma
  /// radius of the notice's layout and size, and square for a solid notice;
  /// the host passes a float notice's, curved next to a screen corner.
  final BorderRadius? corners;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = _ToastColors.of(context, theme, notice.kind, notice.accent);
    final metrics = StratumToastMetrics.of(notice.layout, notice.size);
    final change = ToastChangeScope.maybeOf(context);
    var style = _style(context, theme, colors, metrics);
    // Only while the content changes, so a theme change stays as it is.
    if (change != null && change.isChanging) {
      style = style.copyWith(
        animationStyle: AnimationStyle(
          duration: change.duration,
          curve: Curves.easeInOutSine,
        ),
      );
    }
    final band = style.border == null
        ? _accentBand(context, style, colors, metrics)
        : null;
    final box = ContainerLayout(
      style: style.copyWith(width: double.infinity),
      // A pressed ghost button blurs its backdrop; near the edge the blur
      // would read the page past the notice. Inside the box, so the drop
      // shadow stays out of the layer.
      child: BackdropRoot(
        child: Padding(
          padding: notice.insets,
          child: ToastCardContent(child: _content(context, colors, metrics)),
        ),
      ),
    );
    // One wrapper for every accent: a change to or from the medium one
    // keeps the content mounted.
    final surface = _AccentBar(
      band: band,
      duration: change != null && change.isChanging ? change.duration : null,
      child: box,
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
                        StratumToastMetrics.radiusOf(
                          theme,
                          notice.layout,
                          notice.size,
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
  /// small card with no kind alone goes without; the medium accent's bar is
  /// [_accentBand].
  Border? _border(
    StratumTheme theme,
    _ToastColors colors,
    StratumToastMetrics metrics,
  ) {
    final isBare =
        notice.layout == StratumToastLayout.card &&
        notice.kind == null &&
        _isSmall;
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

  /// The medium accent's bar in the kind's icon color, on top of a card and
  /// at the start of an inline row, curved with the surface's corners as
  /// Figma's inside stroke on one side draws it; null for any other accent.
  _AccentBand? _accentBand(
    BuildContext context,
    WidgetStyle style,
    _ToastColors colors,
    StratumToastMetrics metrics,
  ) {
    if (notice.accent != StratumFeedbackAccent.medium) return null;
    final direction = Directionality.of(context);
    return _AccentBand(
      color: colors.icon,
      width: metrics.barWidth,
      side: switch (notice.layout) {
        StratumToastLayout.card => AxisDirection.up,
        StratumToastLayout.inline =>
          direction == TextDirection.rtl
              ? AxisDirection.right
              : AxisDirection.left,
      },
      corners: style.borderRadius?.resolve(direction) ?? BorderRadius.zero,
      margin: style.margin?.resolve(direction) ?? EdgeInsets.zero,
    );
  }

  /// The Figma padding of the notice's layout, size, and accent; an inline
  /// row's start side widens past its medium accent's bar.
  EdgeInsetsGeometry _padding(StratumTheme theme) {
    final space = theme.space;
    final hasBar = notice.accent == StratumFeedbackAccent.medium;
    return switch ((notice.layout, _isSmall)) {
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
        start: hasBar ? space.xs : space.xs2,
        top: space.xs4,
        end: space.xs2,
        bottom: space.xs4,
      ),
    };
  }

  bool get _isSmall => StratumToastMetrics.isSmallStep(notice.size);

  /// The parts in the notice's layout, read and focused in the order icon,
  /// title, message, buttons and link, then the close button.
  Widget _content(
    BuildContext context,
    _ToastColors colors,
    StratumToastMetrics metrics,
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
        iconGap: _isSmall ? _smallCardIconGap : _mediumCardIconGap,
        contentGap: _isSmall ? space.sm : space.md,
        textGap: metrics.textGap,
        textLeastWidth: _isSmall
            ? _smallCardTextLeastWidth
            : _mediumCardTextLeastWidth,
      ),
      StratumToastLayout.inline => ToastInlineLook(
        icon: icon,
        title: titleWidget,
        message: message,
        actions: orderedActions,
        close: close,
        iconSize: metrics.iconSize,
        gap: _isSmall ? space.xs2 : space.sm,
        textGap: metrics.textGap,
        lineHeight: space.xl3,
        textPadding: _isSmall ? space.xs2 : space.xs4,
        textLeastWidth: _inlineTextLeastWidth,
        runGap: _isSmall ? space.zero : space.xs4,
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

  /// The title or the message in the Figma type of the notice's layout and
  /// size; it wraps and is never cut.
  Widget _text(
    BuildContext context,
    String text,
    _ToastColors colors, {
    required bool isTitle,
  }) {
    final style = switch ((notice.layout, _isSmall, isTitle)) {
      (_, false, true) => StratumTextStyle.body.s14.semiBold,
      (_, true, true) => StratumTextStyle.body.s12.semiBold,
      (StratumToastLayout.card, false, false) =>
        StratumTextStyle.paragraph.s14.regular,
      (StratumToastLayout.inline, false, false) =>
        StratumTextStyle.body.s14.regular,
      (_, true, false) => StratumTextStyle.body.s12.regular,
    };
    return Text(
      text,
      softWrap: true,
      style: style
          .color(colors.text)
          .shadows(colors.textShadows)
          .build(context),
    );
  }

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
                  data: IconThemeData(color: colors.icon, size: size),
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
          StratumToastLayout.inline => MessageRowOrder.inline,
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

/// Paints [band] over [child], the surface, easing to a new color from the one
/// on screen; a bar that comes or goes fades.
class _AccentBar extends StatefulWidget {
  const new({required this.band, required this.duration, required this.child});

  /// The bar to show, null for none.
  final _AccentBand? band;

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

  /// The bar the running ease started at.
  _AccentBand? _from;

  @override
  void didUpdateWidget(_AccentBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final duration = widget.duration;
    if (duration == null) {
      if (_motion.isAnimating) _motion.value = 1;
      return;
    }
    if (oldWidget.band?.color == widget.band?.color) return;
    _from = _AccentBand.lerp(_from, oldWidget.band, _progress.value);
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

  /// The corners the surface painted in this frame, which ease on a run of its
  /// own; null when it painted no box.
  BorderRadius? _paintedCorners() {
    BorderRadius? corners;
    void visit(RenderObject node) {
      if (corners != null) return;
      if (node case RenderDecoratedBox(
        decoration: StyleDecoration(:final borderRadius),
        :final configuration,
      )) {
        corners =
            borderRadius?.resolve(configuration.textDirection) ??
            BorderRadius.zero;
        return;
      }
      node.visitChildren(visit);
    }

    context.findRenderObject()?.visitChildren(visit);
    return corners;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    builder: (context, child) => CustomPaint(
      foregroundPainter: _AccentBand.lerp(
        _from,
        widget.band,
        _progress.value,
      )?.keptTo(_paintedCorners),
      child: child,
    ),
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
    required this.margin,
    this.paintedCorners,
  });

  final Color color;

  /// The bar's thickness, in logical px.
  final double width;

  /// The surface side the bar runs along.
  final AxisDirection side;

  /// The corners the surface rests at.
  final BorderRadius corners;

  /// The space around the surface inside the painted box.
  final EdgeInsets margin;

  /// Reads, as the bar paints, the corners the surface has just painted; null,
  /// or a null result, keeps to [corners].
  final ValueGetter<BorderRadius?>? paintedCorners;

  /// The bar [t] of the way from [from] to [to], shaped as [to], or as
  /// [from] while it fades out.
  static _AccentBand? lerp(_AccentBand? from, _AccentBand? to, double t) {
    final shape = to ?? from;
    if (t >= 1 || shape == null) return to;
    return _AccentBand(
      color: Color.lerp(from?.color, to?.color, t)!,
      width: shape.width,
      side: shape.side,
      corners: shape.corners,
      margin: shape.margin,
    );
  }

  /// This bar on the corners [paintedCorners] reads.
  _AccentBand keptTo(ValueGetter<BorderRadius?> paintedCorners) => _AccentBand(
    color: color,
    width: width,
    side: side,
    corners: corners,
    margin: margin,
    paintedCorners: paintedCorners,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final corners = paintedCorners?.call() ?? this.corners;
    final card = margin.deflateRect(Offset.zero & size);
    final inset = switch (side) {
      AxisDirection.up => EdgeInsets.only(top: width),
      AxisDirection.down => EdgeInsets.only(bottom: width),
      AxisDirection.left => EdgeInsets.only(left: width),
      AxisDirection.right => EdgeInsets.only(right: width),
    };
    canvas.drawDRRect(
      corners.toRRect(card),
      corners.toRRect(inset.deflateRect(card)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_AccentBand oldDelegate) =>
      color != oldDelegate.color ||
      width != oldDelegate.width ||
      side != oldDelegate.side ||
      corners != oldDelegate.corners ||
      margin != oldDelegate.margin ||
      paintedCorners != oldDelegate.paintedCorners;
}
