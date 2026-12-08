import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/solid_fill.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// How a [ModalLayout] sits on the screen, the Figma
/// `type` values `BOTTOM_SHEET`, `FLOATING`, and `MODAL`.
enum ModalLayoutType {
  /// Rises from the bottom edge across the window, with a drag handle.
  bottomSheet,

  /// A sheet 8 px in from the screen edges, with corners concentric with
  /// the screen's and the same drag handle.
  floating,

  /// A centered card with a close button.
  modal,
}

/// The content width of a [ModalLayout], the Figma
/// `size` values `MEDIUM`, `LARGE`, `HUGE`, and `FILL_WIDTH`.
///
/// Below [WindowSize.tablet] a sheet takes the full window width and
/// ignores the size.
enum ModalLayoutSize {
  /// 400 px, the Figma default.
  medium,

  /// 600 px.
  large,

  /// 800 px.
  huge,

  /// The window width for a bottom sheet, less 8 px on each side for a
  /// floating sheet, and less the theme's `4xl` space token on each side for
  /// a centered modal.
  fillWidth,
}

/// The [ModalLayoutType] shown for [type] in a [window]: [type] when set,
/// else a bottom sheet below [WindowSize.tablet] and a modal at tablet and
/// above.
///
/// Internal: `layout.dart` hides it; `showModalLayout` imports this file.
ModalLayoutType resolveModalLayoutType(
  ModalLayoutType? type,
  WindowSize window,
) => type ?? _defaultModalType.resolve(window);

/// The layout a call that passes no [ModalLayoutType] gets per window:
/// a bottom sheet below tablet, a modal from tablet up.
const Responsive<ModalLayoutType> _defaultModalType = Responsive(
  ModalLayoutType.bottomSheet,
  tablet: ModalLayoutType.modal,
);

/// The content width of a modal layout of [type] and [size] in a window
/// [windowWidth] wide.
///
/// Fill width takes [windowWidth] for a bottom sheet, less its 8 px margin
/// on each side for a floating sheet, and less [modalMargin] on each side
/// for a modal, never below 0. Otherwise, below [WindowSize.tablet] a
/// bottom sheet takes [windowWidth] and a floating sheet [windowWidth] less
/// its 8 px edge margin on each side, both ignoring [size]; from tablet up,
/// and for a modal, [size] sets the width (a floating sheet's less its 8 px
/// margin on each side), clamped to [windowWidth] less [edgeMargin] on each
/// side, never below 0.
///
/// Internal: `layout.dart` hides it.
double modalContentWidth({
  required ModalLayoutType type,
  required ModalLayoutSize size,
  required WindowSize window,
  required double windowWidth,
  required double edgeMargin,
  required double modalMargin,
}) {
  if (size == ModalLayoutSize.fillWidth) {
    return math.max(0, switch (type) {
      ModalLayoutType.bottomSheet => windowWidth,
      ModalLayoutType.floating => windowWidth - 2 * _floatingMargin,
      ModalLayoutType.modal => windowWidth - 2 * modalMargin,
    });
  }
  if (type != ModalLayoutType.modal && _sheetSpansWindow.resolve(window)) {
    return switch (type) {
      ModalLayoutType.floating => math.max(
        0,
        windowWidth - 2 * _floatingMargin,
      ),
      _ => windowWidth,
    };
  }
  final limit = math.max(0.0, windowWidth - 2 * edgeMargin);
  final step = switch (size) {
    ModalLayoutSize.medium => 400.0,
    ModalLayoutSize.large => 600.0,
    ModalLayoutSize.huge => 800.0,
    ModalLayoutSize.fillWidth => limit,
  };
  final width = type == ModalLayoutType.floating
      ? step - 2 * _floatingMargin
      : step;
  return math.min(width, limit);
}

/// Whether a bottom sheet or floating sheet spans the window, ignoring its
/// size: true below tablet, false from tablet up.
const Responsive<bool> _sheetSpansWindow = Responsive(true, tablet: false);

/// The floating sheet's edge margin.
const double _floatingMargin = 8;

/// The close glyph's size, as its design node draws it.
const double _closeIconSize = 20;

/// The close button's painted box side.
const double _closeSide = 36;

/// The corners of a modal layout of [type], concentric with the [screen]
/// corners where it sits on or near them.
///
/// A bottom sheet's top corners take [sheetTop], or at [fullHeight] the
/// screen radius, else [sheetTop]; its bottom corners take the screen
/// radius, else 0. A floating sheet's four corners take the screen radius
/// less its 8 px edge margin, else 38. A modal's four take [cardLarge].
/// A null [screen] means the radius is unknown.
///
/// Internal: `layout.dart` hides it.
BorderRadius modalCorners({
  required ModalLayoutType type,
  required BorderRadius? screen,
  required double sheetTop,
  required double cardLarge,
  bool fullHeight = false,
}) {
  Radius inset(Radius? corner, double fallback) => corner == null
      ? Radius.circular(fallback)
      : Radius.circular(math.max(0, corner.x - _floatingMargin));
  final top = Radius.circular(sheetTop);
  return switch (type) {
    ModalLayoutType.bottomSheet => BorderRadius.only(
      topLeft: fullHeight ? screen?.topLeft ?? top : top,
      topRight: fullHeight ? screen?.topRight ?? top : top,
      bottomLeft: screen?.bottomLeft ?? Radius.zero,
      bottomRight: screen?.bottomRight ?? Radius.zero,
    ),
    ModalLayoutType.floating => BorderRadius.only(
      topLeft: inset(screen?.topLeft, 38),
      topRight: inset(screen?.topRight, 38),
      bottomLeft: inset(screen?.bottomLeft, 38),
      bottomRight: inset(screen?.bottomRight, 38),
    ),
    ModalLayoutType.modal => BorderRadius.all(Radius.circular(cardLarge)),
  };
}

/// The state a modal route hands the [ModalLayout] it shows: a [ModalLayout]
/// reads each value where its own field is null.
///
/// Internal: `layout.dart` hides it; `showModalLayout` publishes it.
class ModalLayoutScope extends InheritedWidget {
  const new({
    super.key,
    this.showBackground = true,
    this.fullHeight = false,
    this.dismissOnDrag = true,
    required super.child,
    required this.type,
    required this.onDismiss,
  });

  /// The type the route resolved and shows.
  final ModalLayoutType type;

  /// Dismisses the route with no value; the centered modal's close button
  /// and a sheet's handle call it when [ModalLayout.onClose] is null; the
  /// handle does not unless [dismissOnDrag] is true.
  final VoidCallback onDismiss;

  /// Whether a scrim draws behind the route; without one the surface also
  /// draws its outline.
  final bool showBackground;

  /// Whether the sheet is dragged to full height.
  final bool fullHeight;

  /// Whether a sheet's handle takes a tap; false makes it decoration only.
  final bool dismissOnDrag;

  /// The nearest scope above [context], else null for an inline modal
  /// layout.
  static ModalLayoutScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ModalLayoutScope>();

  @override
  bool updateShouldNotify(ModalLayoutScope oldWidget) =>
      type != oldWidget.type ||
      onDismiss != oldWidget.onDismiss ||
      showBackground != oldWidget.showBackground ||
      fullHeight != oldWidget.fullHeight ||
      dismissOnDrag != oldWidget.dismissOnDrag;
}

/// The slot widget of a sheet or a modal: an optional
/// [top], an optional [tab], and a required [body], in that order, on a surface
/// drawn from theme tokens.
///
/// A bottom sheet and a floating sheet show a drag handle above the slots,
/// and the centered modal shows a close button at the surface's top end
/// corner unless [showClose] is false. The handle's tap target is the
/// platform's minimum tap size centered on the pill, above the slots, so it
/// takes a tap on the top center of the first slot. A route that turns drag
/// dismissal off leaves the handle as decoration with no tap, node, or Tab
/// stop.
/// Place it inline in a page, where it draws no scrim and no route, or show
/// it through `showModalLayout`, whose route state it reads where its own
/// fields are null. Inline with no [onClose], nothing closes: no close
/// button shows and the handle is decoration that screen readers and Tab
/// skip. With a bounded height the [body] takes the height left under the
/// other slots and, unless [scrollBody] is false, scrolls inside it.
///
/// Each part's style layers the theme defaults, then the app-wide
/// [ModalLayoutStyle] the application registers for [ModalLayout], then
/// [borderRadius], then [customStyle].
///
/// Tab visits [top], [tab], and [body], then the handle on a sheet and the
/// close button on the modal, whatever their place on screen.
///
/// The surface declares the solid color it paints wherever it covers a
/// system bar's point.
class ModalLayout extends StatelessWidget {
  const new({
    super.key,
    this.top,
    this.tab,
    required this.body,
    this.showClose = true,
    this.borderRadius,
    this.safeArea,
    this.fullHeight,
    this.scrollBody = true,
    this.type,
    this.size = ModalLayoutSize.medium,
    this.onClose,
    this.customStyle,
  });

  /// The first slot; null shows none.
  final Widget? top;

  /// The slot below [top]; null shows none.
  final Widget? tab;

  /// The slot below [tab].
  final Widget body;

  /// The type shown; null takes the route's, else a bottom sheet below
  /// [WindowSize.tablet] and a modal at tablet and above.
  final ModalLayoutType? type;

  /// The content width.
  final ModalLayoutSize size;

  /// Whether the centered modal's close button shows, when it has an action:
  /// [onClose] or the route's dismissal. A sheet has no close button; its
  /// handle closes it, unless the route turns drag dismissal off.
  final bool showClose;

  /// Called by the modal's close button and a sheet's handle; the handle
  /// does not call it when the route turns drag dismissal off. Null dismisses
  /// the route that shows this layout; inline, with no route, the modal
  /// shows no close button and a sheet's handle is decoration.
  final VoidCallback? onClose;

  /// The surface's corners, winning over the concentric-corner rule;
  /// [customStyle]'s surface radius wins over it.
  final BorderRadiusGeometry? borderRadius;

  /// Whether the content keeps clear of the system insets: the home
  /// indicator for a sheet, and the status bar once [fullHeight]; every
  /// inset for a modal, though under `showModalLayout` the route already
  /// keeps a modal clear of the top and bottom ones. Null is true for a
  /// sheet and false for a modal.
  final bool? safeArea;

  /// Whether a bottom sheet is dragged to full height, so its top corners
  /// take the screen radius. Null takes the route's,
  /// else false.
  final bool? fullHeight;

  /// Whether a scroll view wraps [body], so a body taller than the height
  /// left scrolls, as at large text. Pass false for a body that scrolls
  /// itself, such as a list view: it then gets that height unwrapped.
  /// The wrapper takes the route's primary scroll
  /// controller under `showModalLayout`, and never inline, where it would
  /// take the host page's.
  final bool scrollBody;

  /// The per-instance part styles, the highest layer.
  final ModalLayoutStyle? customStyle;

  /// The handle pill's size, from the Figma bottom sheet.
  static const Size _handleSize = Size(44, 4);

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final window = context.deviceWindow;
    final scope = ModalLayoutScope.maybeOf(context);
    final type =
        this.type ??
        scope?.type ??
        resolveModalLayoutType(null, window.windowSize);
    final fullHeight = this.fullHeight ?? scope?.fullHeight ?? false;
    final onClose = this.onClose ?? scope?.onDismiss;
    final labels = builtInLabelsOf(context);
    final style = _resolved(
      context,
      _themeStyle(context, theme, type, fullHeight, scope)
          .merge(
            StratumComponentDefaults.partsOf<ModalLayoutStyle>(
              context,
              ModalLayout,
            ),
          )
          .merge(
            ModalLayoutStyle(surface: WidgetStyle(borderRadius: borderRadius)),
          )
          .merge(customStyle),
    );
    final surface = style.surface ?? const WidgetStyle();
    final insets = _insets(window.safeArea, type, fullHeight);

    final close = type == ModalLayoutType.modal && showClose && onClose != null
        ? FocusTraversalOrder(
            order: const NumericFocusOrder(5),
            child: ContainerLayout(
              style: style.close ?? const WidgetStyle(),
              interaction: Interaction(
                onTap: onClose,
                // The fill below is the hover and press look; the surface's
                // own overlay would darken it a second time.
                disabledPressAnimation: true,
              ),
              semantics: SemanticsProperties(label: labels.closeButtonLabel),
              builder: (context, state) =>
                  _closeFace(theme, state, style.close?.borderRadius),
            ),
          )
        : null;
    final hasHandle = type != ModalLayoutType.modal;
    final handleStyle = style.handle ?? const WidgetStyle();
    final handleLine = hasHandle ? _handleLine(theme, handleStyle) : null;
    final padding = (surface.padding ?? EdgeInsets.zero)
        .add(insets)
        .resolve(Directionality.of(context));
    final margin = (surface.margin ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );
    // The handle's tap target takes the platform minimum, centered on the
    // pill, which centers on the slots' top edge; it never starts above the
    // layout, where no hit reaches it. It lies above the slots in hit order,
    // so it may cover a control in the first slot's top band.
    final minimum = TapTargetSize.currentMinimum;
    final handleTargetSize = Size(
      math.max(handleStyle.width ?? 0, minimum.width),
      math.max(handleStyle.height ?? 0, minimum.height),
    );
    final pillCenterY = margin.top + padding.top;
    final handleTarget =
        hasHandle && onClose != null && (scope?.dismissOnDrag ?? true)
        ? Positioned(
            top: math.max(0, pillCenterY - handleTargetSize.height / 2),
            left: margin.left + padding.left,
            right: margin.right + padding.right,
            child: Align(
              alignment: Alignment.topCenter,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(4),
                child: ContainerLayout(
                  // A press fill would cover the first slot's top.
                  interaction: Interaction(
                    onTap: onClose,
                    disabledPressAnimation: true,
                  ),
                  semantics: SemanticsProperties(label: labels.dismissLabel),
                  child: SizedBox.fromSize(size: handleTargetSize),
                ),
              ),
            ),
          )
        : null;

    // The tap surface pads the painted box out to the platform target, so
    // the box sits that far further in; pull it back to keep the box where
    // the margin says.
    final closeStyle = style.close;
    final closeReach = Offset(
      math.max(
        0,
        (TapTargetSize.currentMinimum.width -
                (closeStyle?.width ?? _closeSide)) /
            2,
      ),
      math.max(
        0,
        (TapTargetSize.currentMinimum.height -
                (closeStyle?.height ?? _closeSide)) /
            2,
      ),
    );
    // The card is at least as tall as the close button's tap target, which
    // sits its margin in from the inset top, so a short modal never lets
    // the button hang out of it.
    final closeTop = (closeStyle?.margin ?? EdgeInsets.zero)
        .resolve(Directionality.of(context))
        .top;
    final closeMinHeight = close == null
        ? null
        : insets.top +
              closeTop +
              (closeStyle?.height ?? _closeSide) +
              closeReach.dy;

    Widget surfaceBox() => ContainerLayout(
      style: surface.copyWith(
        padding: padding,
        minHeight: closeMinHeight == null
            ? surface.minHeight
            : math.max(surface.minHeight ?? 0, closeMinHeight),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: theme.color.text.defaults.primary),
        child: IconTheme.merge(
          data: IconThemeData(color: theme.color.icon.defaults.primary),
          child: StackLayout(
            alignment: AlignmentDirectional.topEnd,
            clipBehavior: Clip.none,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => _slots(
                  style,
                  handle: handleLine,
                  bounded: constraints.hasBoundedHeight,
                  inRoute: scope != null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // The close button keeps clear of the same insets the slots do.
    final closeEnd = Directionality.of(context) == TextDirection.ltr
        ? margin.right + insets.right
        : margin.left + insets.left;
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      // Always wraps, so a style animation crossing the solid/non-solid
      // line resets no State; the surface
      // declares the solid color it paints wherever it covers a bar's
      // point, else fully transparent, which blends as nothing. The stack
      // is always there too, with the surface first, so the slots keep
      // their State when the close button or the handle comes and goes.
      child: SystemBarFill(
        color: solidFillColor(surface),
        child: StackLayout(
          clipBehavior: Clip.none,
          children: [
            surfaceBox(),
            ?handleTarget,
            if (close != null)
              PositionedDirectional(
                top: margin.top + insets.top - closeReach.dy,
                end: closeEnd - closeReach.dx,
                child: close,
              ),
          ],
        ),
      ),
    );
  }

  /// The close button's fill and glyph for [state]: a light hover or press
  /// fill in the close part's [radius] behind the glyph, which darkens with
  /// it.
  Widget _closeFace(
    StratumTheme theme,
    InteractionState state,
    BorderRadiusGeometry? radius,
  ) {
    final active = state.hovered || state.pressed;
    final fill = state.pressed
        ? theme.color.state.pressLight
        : state.hovered
        ? theme.color.state.hoverLight
        : null;
    final icon = theme.color.icon.defaults;
    return ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsets.all(theme.space.xs2),
        borderRadius: radius,
        backgroundColor: fill,
      ),
      child: Icon(
        StratumIcons.x,
        size: _closeIconSize,
        color: active ? icon.secondary : icon.tertiary,
      ),
    );
  }

  /// The handle's layout line, as tall as the gap above the first slot, with
  /// [pill] painted centered on the line's top edge.
  Widget _handleLine(StratumTheme theme, WidgetStyle pill) {
    final height = pill.height ?? 0;
    return ContainerLayout(
      style: WidgetStyle(height: theme.space.xs4),
      child: StackLayout(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -height / 2,
            left: 0,
            right: 0,
            height: height,
            child: ContainerLayout(
              style: const WidgetStyle(alignment: Alignment.center),
              child: ContainerLayout(style: pill),
            ),
          ),
        ],
      ),
    );
  }

  /// [style] with each part resolved for the window size.
  ///
  /// Resolved before any part's field is read: the surface adds the
  /// safe-area insets to its padding and declares its fill to the system
  /// bars, and an override replaces the whole field.
  static ModalLayoutStyle _resolved(
    BuildContext context,
    ModalLayoutStyle style,
  ) {
    WidgetStyle? resolved(WidgetStyle? part) => part?.resolvedIn(context);
    return style.copyWith(
      surface: resolved(style.surface),
      top: resolved(style.top),
      tab: resolved(style.tab),
      body: resolved(style.body),
      handle: resolved(style.handle),
      close: resolved(style.close),
    );
  }

  /// The theme layer of every part.
  ModalLayoutStyle _themeStyle(
    BuildContext context,
    StratumTheme theme,
    ModalLayoutType type,
    bool fullHeight,
    ModalLayoutScope? scope,
  ) {
    final window = context.deviceWindow;
    final space = theme.space;
    return ModalLayoutStyle(
      surface: WidgetStyle(
        width: modalContentWidth(
          type: type,
          size: size,
          window: window.windowSize,
          windowWidth: window.width,
          edgeMargin: space.lg,
          modalMargin: space.xl4,
        ),
        margin: type == ModalLayoutType.floating
            ? const EdgeInsets.all(_floatingMargin)
            : null,
        padding: type == ModalLayoutType.modal
            ? EdgeInsets.zero
            : EdgeInsets.symmetric(vertical: space.lg),
        backgroundColor: theme.color.background.defaults.normal,
        border: scope?.showBackground ?? true
            ? null
            : Border.all(
                color: theme.color.border.defaults.normal,
                width: theme.border.sm,
              ),
        borderRadius: modalCorners(
          type: type,
          screen: window.radius,
          sheetTop: theme.radius.sheet,
          cardLarge: theme.radius.cardLarge,
          fullHeight: fullHeight,
        ),
        dropShadow: theme.shadow.level4,
      ),
      top: const WidgetStyle(),
      tab: const WidgetStyle(),
      body: const WidgetStyle(),
      handle: WidgetStyle(
        width: _handleSize.width,
        height: _handleSize.height,
        borderRadius: BorderRadius.circular(theme.radius.full),
        backgroundColor: theme.color.misc.sheetHandle,
      ),
      close: WidgetStyle(
        width: _closeSide,
        height: _closeSide,
        borderRadius: BorderRadius.circular(theme.radius.md),
        margin: EdgeInsetsDirectional.only(top: space.sm, end: space.sm),
      ),
    );
  }

  /// The system insets the content keeps clear of.
  EdgeInsets _insets(EdgeInsets system, ModalLayoutType type, bool fullHeight) {
    final isModal = type == ModalLayoutType.modal;
    if (!(safeArea ?? !isModal)) return EdgeInsets.zero;
    if (isModal) return system;
    return EdgeInsets.only(
      top: fullHeight ? system.top : 0,
      bottom: system.bottom,
    );
  }

  /// The handle and the slots, top to bottom. When [bounded], the body
  /// takes the height left and, under [scrollBody], scrolls on the route's
  /// primary scroll controller when [inRoute] and on its own otherwise;
  /// unbounded, it sizes to its content.
  Widget _slots(
    ModalLayoutStyle style, {
    required Widget? handle,
    required bool bounded,
    required bool inRoute,
  }) {
    final top = this.top;
    final tab = this.tab;
    final bodyBox = FocusTraversalOrder(
      order: const NumericFocusOrder(3),
      child: ContainerLayout(
        style: style.body ?? const WidgetStyle(),
        scroll: bounded && scrollBody ? Scroll(primary: inRoute) : null,
        child: body,
      ),
    );
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?handle,
        if (top != null)
          FocusTraversalOrder(
            order: const NumericFocusOrder(1),
            child: ContainerLayout(
              style: style.top ?? const WidgetStyle(),
              child: top,
            ),
          ),
        if (tab != null)
          FocusTraversalOrder(
            order: const NumericFocusOrder(2),
            child: ContainerLayout(
              style: style.tab ?? const WidgetStyle(),
              child: tab,
            ),
          ),
        if (bounded) Flexible(child: bodyBox) else bodyBox,
      ],
    );
  }
}
