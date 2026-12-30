import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_close_look.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_controls.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_parts_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/responsive/responsive.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/solid_fill.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// How a [ModalLayout] sits on the screen, the Figma
/// `style` values `BOTTOM_SHEET`, `FLOAT`, and `MODAL`.
enum ModalLayoutStyle {
  /// Rises from the bottom edge, as wide as the window up to 400 px and
  /// centred, with a drag handle.
  bottomSheet,

  /// A sheet 8 px in from the screen edges, with corners concentric with
  /// the screen's and the same drag handle.
  float,

  /// A centered card with a close button.
  modal,
}

/// The content width of a [ModalLayout], the Figma
/// `size` values `MEDIUM`, `LARGE`, `HUGE`, and `FILL_WIDTH`.
///
/// Below [WindowSize.tablet] a bottom sheet takes the window width up to 440
/// and 400 above, centred, and a floating sheet that less its margin, both
/// ignoring the size.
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

/// The [ModalLayoutStyle] shown for [style] in a [window]: [style] when set,
/// else a centered modal at tablet and above, below it a floating sheet when
/// the smaller bottom corner of [screen] is 32 px or more, else a bottom
/// sheet.
///
/// A null [screen] means the radius is unknown. Internal: `layout.dart` hides
/// it; the show functions import this file.
ModalLayoutStyle resolveModalLayoutStyle(
  ModalLayoutStyle? style,
  WindowSize window, {
  BorderRadius? screen,
}) {
  if (style != null) return style;
  if (!_belowTablet.resolve(window)) return ModalLayoutStyle.modal;
  final bottom = screen == null
      ? 0.0
      : math.min(screen.bottomLeft.x, screen.bottomRight.x);
  return bottom >= _floatingMinScreenRadius
      ? ModalLayoutStyle.float
      : ModalLayoutStyle.bottomSheet;
}

/// Whether a window is below tablet: true below it, false from tablet up.
const Responsive<bool> _belowTablet = Responsive(true, tablet: false);

/// The smaller bottom screen corner radius from which a no-style modal below
/// tablet floats.
const double _floatingMinScreenRadius = 32;

/// The content width of a modal layout of [style] and [size] in a window
/// [windowWidth] wide.
///
/// Fill width takes [windowWidth] for a bottom sheet, less its 8 px margin
/// on each side for a floating sheet, and less [modalMargin] on each side
/// for a modal, never below 0. Otherwise, below [WindowSize.tablet] a
/// bottom sheet takes [windowWidth] up to 440 and 400 above, and a floating
/// sheet that less its 8 px edge margin on each side, both ignoring [size];
/// from tablet up, and for a modal, [size] sets
/// the width (a floating sheet's less its 8 px margin on each side), clamped to
/// [windowWidth] less [edgeMargin] on each side, never below 0.
///
/// Internal: `layout.dart` hides it.
double modalContentWidth({
  required ModalLayoutStyle style,
  required ModalLayoutSize size,
  required WindowSize window,
  required double windowWidth,
  required double edgeMargin,
  required double modalMargin,
}) {
  if (size == ModalLayoutSize.fillWidth) {
    return math.max(0, switch (style) {
      ModalLayoutStyle.bottomSheet => windowWidth,
      ModalLayoutStyle.float => windowWidth - 2 * _floatingMargin,
      ModalLayoutStyle.modal => windowWidth - 2 * modalMargin,
    });
  }
  if (style != ModalLayoutStyle.modal && _belowTablet.resolve(window)) {
    final sheet = windowWidth <= _fullWidthSheetBand
        ? windowWidth
        : _sheetMaxWidth;
    return style == ModalLayoutStyle.float
        ? math.max(0, sheet - 2 * _floatingMargin)
        : sheet;
  }
  final limit = math.max(0.0, windowWidth - 2 * edgeMargin);
  final step = switch (size) {
    ModalLayoutSize.medium => 400.0,
    ModalLayoutSize.large => 600.0,
    ModalLayoutSize.huge => 800.0,
    ModalLayoutSize.fillWidth => limit,
  };
  final width = style == ModalLayoutStyle.float
      ? step - 2 * _floatingMargin
      : step;
  return math.min(width, limit);
}

/// The floating sheet's edge margin.
const double _floatingMargin = 8;

/// The floating sheet's corner radius where it sits clear of the screen's
/// corners.
const double _floatingRadius = 38;

/// The widest a sheet that spans the window is, a floating sheet's margins
/// included, as the design draws it.
const double _sheetMaxWidth = 400;

/// The window width up to which a sheet below tablet takes the whole window
/// instead of [_sheetMaxWidth].
const double _fullWidthSheetBand = 440;

/// The close button's painted box side.
const double _closeSide = 36;

/// The corners of a modal layout of [style], concentric with the [screen]
/// corners where it sits on or near them.
///
/// A bottom sheet's top corners take [sheetTop], or the screen radius once
/// its top edge [reachesTop] the status bar, else [sheetTop]; its bottom
/// corners take the screen radius, else 0. A bottom sheet narrower than the
/// window, [touchesScreenSides] false, sits clear of the screen's corners,
/// whatever [reachesTop] says: [sheetTop] on top and 0 at the bottom. A
/// floating sheet's four corners take the screen radius less its 8 px edge
/// margin, never under 38, and 38 where it leaves a gap at the screen's
/// sides. A modal's four take [cardLarge].
/// A null [screen] means the radius is unknown.
///
/// Internal: `layout.dart` hides it.
BorderRadius modalCorners({
  required ModalLayoutStyle style,
  required BorderRadius? screen,
  required double sheetTop,
  required double cardLarge,
  bool reachesTop = false,
  bool touchesScreenSides = true,
}) {
  Radius floating(Radius? corner) => Radius.circular(
    math.max(_floatingRadius, (corner?.x ?? 0) - _floatingMargin),
  );
  final top = Radius.circular(sheetTop);
  return switch (style) {
    ModalLayoutStyle.bottomSheet when !touchesScreenSides =>
      BorderRadius.vertical(top: top),
    ModalLayoutStyle.bottomSheet => BorderRadius.only(
      topLeft: reachesTop ? screen?.topLeft ?? top : top,
      topRight: reachesTop ? screen?.topRight ?? top : top,
      bottomLeft: screen?.bottomLeft ?? Radius.zero,
      bottomRight: screen?.bottomRight ?? Radius.zero,
    ),
    ModalLayoutStyle.float when !touchesScreenSides => const BorderRadius.all(
      Radius.circular(_floatingRadius),
    ),
    ModalLayoutStyle.float => BorderRadius.only(
      topLeft: floating(screen?.topLeft),
      topRight: floating(screen?.topRight),
      bottomLeft: floating(screen?.bottomLeft),
      bottomRight: floating(screen?.bottomRight),
    ),
    ModalLayoutStyle.modal => BorderRadius.all(Radius.circular(cardLarge)),
  };
}

/// The state a modal route hands the [ModalLayout] it shows: a [ModalLayout]
/// reads each value where its own field is null.
///
/// Internal: `layout.dart` hides it; the show functions publish it.
class ModalLayoutScope extends InheritedWidget {
  const new({
    super.key,
    this.showBackground = true,
    this.reachesTop = false,
    this.dismissOnDrag = true,
    this.dragsSheet = false,
    this.pulledUp = false,
    this.handleTapDismisses = true,
    this.pages,
    required super.child,
    required this.style,
    this.onPop,
    this.onPageSwitched,
    required this.onDismiss,
  });

  /// The style the route resolved and shows.
  final ModalLayoutStyle style;

  /// Closes the whole route with no value, whatever page shows; the centered
  /// modal's close button and a sheet's handle call it when
  /// [ModalLayout.onClose] is null; the handle does not unless
  /// [dismissOnDrag] is true, and a pointer tap on it does not while
  /// [handleTapDismisses] is false.
  final VoidCallback onDismiss;

  /// Leaves the shown page, or the route itself on the first page; Esc calls
  /// it. Null makes Esc leave a page through [pages] only.
  final VoidCallback? onPop;

  /// Runs when the shown page changes by a push or a pop; a sheet fills it to
  /// settle at the full height of the page that shows. Null inline and on a
  /// modal.
  final VoidCallback? onPageSwitched;

  /// The route's page stack, which a [ModalLayout] in it shows; null lets
  /// each layout hold its own.
  final ModalPagesController? pages;

  /// Whether a scrim draws behind the route; without one the surface also
  /// draws its outline.
  final bool showBackground;

  /// Whether the sheet's top edge reaches the status bar.
  final bool reachesTop;

  /// Whether a sheet's handle takes a tap; false makes it decoration only.
  final bool dismissOnDrag;

  /// Whether the route shown is a sheet that a drag moves, so its handle
  /// shows a grab cursor.
  final bool dragsSheet;

  /// Whether the route's sheet is pulled up past its height, so a bottom
  /// sheet's surface fills the band under it.
  final bool pulledUp;

  /// Whether a pointer tap on a sheet's handle dismisses the route; false
  /// leaves the handle for dragging, while the keyboard and the screen
  /// reader's dismiss action still close it. The route sets it true when no
  /// scrim tap can close it: with tap-outside dismissal off, or when no scrim
  /// is left to tap, as with a sheet whose top is under the status bar by
  /// less than a tap target and which spans the window, with no scrim strip at
  /// its sides to tap.
  final bool handleTapDismisses;

  /// The nearest scope above [context], else null for an inline modal
  /// layout.
  static ModalLayoutScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ModalLayoutScope>();

  /// The scope of the route whose own layout sits at [context]; null for an
  /// inline layout, one inside another layout's page included.
  static ModalLayoutScope? ofOwnRoute(BuildContext context) =>
      ModalPages.maybeOf(context) == null ? maybeOf(context) : null;

  @override
  bool updateShouldNotify(ModalLayoutScope oldWidget) =>
      style != oldWidget.style ||
      onDismiss != oldWidget.onDismiss ||
      onPop != oldWidget.onPop ||
      onPageSwitched != oldWidget.onPageSwitched ||
      pages != oldWidget.pages ||
      showBackground != oldWidget.showBackground ||
      reachesTop != oldWidget.reachesTop ||
      dismissOnDrag != oldWidget.dismissOnDrag ||
      dragsSheet != oldWidget.dragsSheet ||
      pulledUp != oldWidget.pulledUp ||
      handleTapDismisses != oldWidget.handleTapDismisses;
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
/// stop. A route whose scrim tap dismisses it keeps the handle for dragging
/// while some scrim is left to tap: a pointer tap on the handle does nothing
/// there, while Enter or Space on the focused handle and the
/// screen reader's dismiss action still close it.
/// Place it inline in a page, where it draws no scrim and no route, or show
/// it through a show function, whose route state it reads where its own
/// fields are null. Inline with no [onClose], nothing closes: no close
/// button shows and the handle is decoration that screen readers and Tab
/// skip. Inside a page of another modal layout it is inline too, with pages of
/// its own. With a bounded height the [body] takes the height left under the
/// other slots and, unless [scrollBody] is false, scrolls inside it.
///
/// Each part's style layers the theme defaults, then the app-wide
/// [ModalLayoutCustomStyle] the application registers for [ModalLayout], then
/// [borderRadius], then [customStyle].
///
/// Tab visits [top], [tab], and [body], then the handle on a sheet and the
/// close button on the modal, whatever their place on screen.
///
/// [ModalPages.push] shows a [ModalPage] over these slots in the same
/// surface; the pages live in the layout's own state, so a parent rebuild
/// keeps them and a new [key] drops them.
///
/// The surface declares the solid color it paints wherever it covers a
/// system bar's point, and a sheet that a picture starts declares the color
/// of the picture where that lies under the status bar.
class ModalLayout extends StatelessWidget {
  const new({
    super.key,
    this.top,
    this.tab,
    required this.body,
    this.showClose = true,
    this.showIndicatorSpace = true,
    this.borderRadius,
    this.safeArea,
    this.reachesTop,
    this.scrollBody = true,
    this.style,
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

  /// The style shown; null takes the route's, else a modal at
  /// [WindowSize.tablet] and above, and below it a floating sheet when the
  /// screen's smaller bottom corner radius is 32 px or more, else a bottom
  /// sheet.
  final ModalLayoutStyle? style;

  /// The content width.
  final ModalLayoutSize size;

  /// Whether the centered modal's close button shows, when it has an action:
  /// [onClose] or the route's dismissal. A sheet has no close button; its
  /// handle closes it by the keyboard or the screen reader, and by a pointer
  /// tap only where a scrim tap cannot close the route, unless the route turns
  /// drag dismissal off.
  final bool showClose;

  /// Whether a sheet keeps a space at its top for the handle. False starts the
  /// content at the sheet's top edge, the status bar included, with the handle
  /// over it, as for a photo; a page pushed over it keeps the space. A centered
  /// modal ignores it.
  final bool showIndicatorSpace;

  /// Called by the modal's close button and a sheet's handle; the handle
  /// does not call it when the route turns drag dismissal off, nor on a
  /// pointer tap where a scrim tap can close the route. Null dismisses
  /// the route that shows this layout; inline, with no route, the modal
  /// shows no close button and a sheet's handle is decoration.
  final VoidCallback? onClose;

  /// The surface's corners, winning over the concentric-corner rule;
  /// [customStyle]'s surface radius wins over it.
  final BorderRadiusGeometry? borderRadius;

  /// Whether the content keeps clear of the system insets: the home
  /// indicator, inside a bottom sheet and under a floating one, and the
  /// status bar once its top edge [reachesTop]; every inset for a modal,
  /// though a show function already keeps it clear of the top and bottom
  /// ones. Null is true for a sheet and false for a modal. The slots read
  /// no inset the layout keeps clear of, so a scrolling body pads none twice.
  final bool? safeArea;

  /// Whether a bottom sheet's top edge reaches the status bar, so its top
  /// corners take the screen radius and its content clears the status bar.
  /// Null takes the route's, else false.
  final bool? reachesTop;

  /// Whether a scroll view wraps [body], so a body taller than the height
  /// left scrolls, as at large text. Pass false for a body that scrolls
  /// itself, such as a list view: it then gets that height unwrapped.
  /// The wrapper takes the route's primary scroll
  /// controller under a show function, and never inline, where it would
  /// take the host page's.
  final bool scrollBody;

  /// The per-instance part styles, the highest layer.
  final ModalLayoutCustomStyle? customStyle;

  /// The keys that activate the handle when a pointer tap does not.
  static const List<LogicalKeyboardKey> _activationKeys = [
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  ];

  /// The handle pill's size, from the Figma bottom sheet.
  static const Size _handleSize = Size(40, 4);

  @override
  Widget build(BuildContext context) =>
      ModalPictureHost(builder: (picture) => _layoutOver(context, picture));

  /// The layout, whose close button and handle lie on [picture].
  Widget _layoutOver(BuildContext context, ModalPictureLink picture) {
    final theme = context.theme;
    final window = context.deviceWindow;
    final scope = ModalLayoutScope.ofOwnRoute(context);
    final style =
        this.style ??
        scope?.style ??
        resolveModalLayoutStyle(null, window.windowSize, screen: window.radius);
    final reachesTop = this.reachesTop ?? scope?.reachesTop ?? false;
    final onClose = this.onClose ?? scope?.onDismiss;
    final labels = builtInLabelsOf(context);
    final defaults = StratumComponentDefaults.partsOf<ModalLayoutCustomStyle>(
      context,
      ModalLayout,
    );
    final themed = _themeStyle(context, theme, style, reachesTop, scope, [
      defaults,
      customStyle,
    ]).merge(defaults);
    final partStyles = _resolved(
      context,
      themed
          .merge(
            ModalLayoutCustomStyle(
              surface: WidgetStyle(borderRadius: borderRadius),
            ),
          )
          .merge(customStyle),
    );
    // A page past the first never takes the first page's own top style.
    final pageTop =
        partStyles.pageTop ??
        themed.top?.resolvedIn(context) ??
        const WidgetStyle();
    final surface = partStyles.surface ?? const WidgetStyle();
    final insets = _insets(window.safeArea, style, reachesTop);

    final ownStyle = _resolved(
      context,
      (defaults ?? const ModalLayoutCustomStyle()).merge(customStyle),
    );
    final parts = ModalPartsScope.maybeOf(context);
    final closeButtonStyle = parts?.closeButtonStyle;
    final readsCloseLast = parts?.readsCloseLast ?? false;
    final closeStyle = (partStyles.close ?? const WidgetStyle()).merge(
      _closeBoxOf(closeButtonStyle, theme),
    );
    final close =
        style == ModalLayoutStyle.modal && showClose && onClose != null
        ? FocusTraversalOrder(
            order: const NumericFocusOrder(5),
            child: ModalPictureGround(
              picture: picture,
              child: ModalLayoutCloseButton(
                label: labels.closeButtonLabel,
                style: closeStyle,
                ownBorderRadius:
                    closeButtonStyle?.borderRadius ??
                    ownStyle.close?.borderRadius,
                customStyle: closeButtonStyle,
                onPressed: onClose,
              ),
            ),
          )
        : null;
    final hasHandle = style != ModalLayoutStyle.modal;
    final handleStyle = partStyles.handle ?? const WidgetStyle();
    final hidesSpace = hasHandle && !showIndicatorSpace;
    final padding = (surface.padding ?? EdgeInsets.zero)
        .add(hidesSpace ? insets.copyWith(top: 0) : insets)
        .resolve(Directionality.of(context));
    final margin = (surface.margin ?? EdgeInsets.zero)
        .add(_floatClearance(window.safeArea, style))
        .resolve(Directionality.of(context));
    // The handle's tap target takes the platform minimum, centered on the
    // pill, which centers on the slots' top edge; it never starts above the
    // layout, where no hit reaches it. It lies above the slots in hit order,
    // so it may cover a control in the first slot's top band.
    final minimum = TapTargetSize.currentMinimum;
    final handleTargetSize = Size(
      math.max(handleStyle.width ?? 0, minimum.width),
      math.max(handleStyle.height ?? 0, minimum.height),
    );
    // Without its space the pill stays where the space would put it.
    final pillCenterY =
        margin.top + (hidesSpace ? theme.space.lg + insets.top : padding.top);
    final dismissesOnTap =
        hasHandle && onClose != null && (scope?.dismissOnDrag ?? true);
    final grabsCursor = hasHandle && (scope?.dragsSheet ?? false);
    final handleTaps = scope?.handleTapDismisses ?? true;
    final dismiss = onClose;
    Widget dismissBox(MouseCursor? cursor) => FocusTraversalOrder(
      order: const NumericFocusOrder(4),
      child: ContainerLayout(
        // A press fill would cover the first slot's top.
        interaction: Interaction(
          onTap: handleTaps ? onClose : null,
          mouseCursor: cursor,
          disabledPressAnimation: true,
          shortcuts: handleTaps || dismiss == null
              ? const {}
              : {
                  for (final key in _activationKeys)
                    SingleActivator(key): dismiss,
                },
        ),
        semantics: SemanticsProperties(
          label: labels.dismissLabel,
          button: handleTaps ? null : true,
          enabled: handleTaps ? null : true,
          onTap: handleTaps ? null : onClose,
        ),
        child: SizedBox.fromSize(size: handleTargetSize),
      ),
    );
    final handleTarget = !dismissesOnTap && !grabsCursor
        ? null
        : grabsCursor
        ? _HandleCursor(
            builder: (cursor) => dismissesOnTap
                ? dismissBox(cursor)
                : ExcludeSemantics(
                    child: MouseRegion(
                      cursor: cursor,
                      opaque: false,
                      child: SizedBox.fromSize(size: handleTargetSize),
                    ),
                  ),
          )
        : dismissBox(null);
    final handleTop = math.max(0.0, pillCenterY - handleTargetSize.height / 2);
    final handle = hasHandle
        ? Positioned(
            top: handleTop,
            left: margin.left + padding.left,
            right: margin.right + padding.right,
            height: handleTargetSize.height,
            child: ModalPictureGround(
              picture: picture,
              reachesPicture: hidesSpace,
              child: StackLayout(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: pillCenterY - handleTop - handleTargetSize.height / 2,
                    left: 0,
                    right: 0,
                    height: handleTargetSize.height,
                    child: ExcludeSemantics(
                      child: IgnorePointer(
                        child: Center(
                          child: ModalHandlePill(
                            style: handleStyle,
                            ownColor: ownStyle.handle?.backgroundColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (handleTarget != null) MediaRingScope(child: handleTarget),
                ],
              ),
            ),
          )
        : null;

    // A route's bottom sheet is pulled up past its height by a drag that
    // lifts it off the bottom edge. While the route says so, a box below the
    // sheet paints the surface's own color there; at rest nothing paints
    // outside the surface. It paints above the surface, over the surface's
    // shadow, but clipped to what lies outside the surface's rounded shape:
    // the band under the bottom edge and the corner notches, so it never
    // covers content. It reaches past the window so no lift shows a gap. A
    // surface that is not one solid color has no fill to continue, so it
    // paints none. It takes no tap, node, or focus.
    final pullFill =
        style == ModalLayoutStyle.bottomSheet &&
            (scope?.pulledUp ?? false) &&
            paintsSolidFill(surface)
        ? _pullFill(context, surface, margin)
        : null;

    // The tap surface pads the painted box out to the platform target, so
    // the box sits that far further in; pull it back to keep the box where
    // the margin says.
    final closeReach = Offset(
      math.max(
        0,
        (TapTargetSize.currentMinimum.width -
                (closeStyle.width ?? _closeSide)) /
            2,
      ),
      math.max(
        0,
        (TapTargetSize.currentMinimum.height -
                (closeStyle.height ?? _closeSide)) /
            2,
      ),
    );
    // The card is at least as tall as the close button's tap target, which
    // sits its margin in from the inset top, so a short modal never lets
    // the button hang out of it.
    final closeTop = (closeStyle.margin ?? EdgeInsets.zero)
        .resolve(Directionality.of(context))
        .top;
    final closeMinHeight = close == null
        ? null
        : insets.top +
              closeTop +
              (closeStyle.height ?? _closeSide) +
              closeReach.dy;

    // A sheet is at least as tall as its handle's tap target, so one line
    // of content never leaves part of the target outside it.
    final handleMinHeight = hasHandle
        ? math.max(0, pillCenterY - handleTargetSize.height / 2) +
              handleTargetSize.height -
              margin.top
        : null;
    final partMinHeight = closeMinHeight ?? handleMinHeight;

    // The surface paints through AnimatedStyledBox itself, the box under
    // every box layout, for its box builder: the mark there wraps the
    // painted box inside the margin, so the parts bend to its corners.
    Widget surfaceBox() => ModalShapeSurface(
      corners:
          surface.borderRadius?.resolve(Directionality.of(context)) ??
          BorderRadius.zero,
      builder: (mark) => AnimatedStyledBox(
        style: surface
            .copyWith(
              margin: margin,
              padding: padding,
              minHeight: partMinHeight == null
                  ? surface.minHeight
                  : math.max(surface.minHeight ?? 0, partMinHeight),
            )
            .resolvedIn(context),
        boxBuilder: (boxStyle, box) => mark(boxStyle.borderRadius, box),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: theme.color.text.defaults.primary),
          child: IconTheme.merge(
            data: IconThemeData(color: theme.color.icon.defaults.primary),
            child: StackLayout(
              alignment: AlignmentDirectional.topEnd,
              clipBehavior: Clip.none,
              children: [
                // The slots clip along the painted surface's own curve, not
                // one drawn on the padded slot box, so the padding trims
                // nothing the surface keeps; the shadow stays outside.
                ModalSurfaceClip(
                  child: LayoutBuilder(
                    builder: (context, constraints) => _slotMedia(
                      context,
                      style,
                      reachesTop: reachesTop,
                      child: _slots(
                        partStyles,
                        pageTop: pageTop,
                        // The gap between the handle and the first slot.
                        handleGap: hasHandle && !hidesSpace
                            ? theme.space.xs4
                            : null,
                        pushedPageTop: hidesSpace
                            ? theme.space.lg + insets.top + theme.space.xs4
                            : 0,
                        isSheet: hasHandle,
                        picture: picture,
                        bounded: constraints.hasBoundedHeight,
                        inRoute: scope != null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
      // is always there too, with the surface first and the pull fill's slot
      // next, so the slots keep their State when the close button, the
      // handle, or the fill comes and goes.
      child: SystemBarFill(
        color: solidFillColor(surface),
        child: StackLayout(
          clipBehavior: Clip.none,
          children: [
            Semantics(
              container: readsCloseLast,
              explicitChildNodes: readsCloseLast,
              sortKey: readsCloseLast ? const OrdinalSortKey(0) : null,
              child: surfaceBox(),
            ),
            pullFill ?? const SizedBox.shrink(),
            ?handle,
            if (hidesSpace)
              Positioned(
                top: margin.top,
                left: margin.left,
                right: margin.right,
                height: window.safeArea.top,
                child: ModalPictureBarFill(picture: picture),
              ),
            if (close != null)
              PositionedDirectional(
                top: margin.top + insets.top - closeReach.dy,
                end: closeEnd - closeReach.dx,
                child: Semantics(
                  container: readsCloseLast,
                  sortKey: readsCloseLast ? const OrdinalSortKey(1) : null,
                  child: close,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The box under a route bottom sheet's bottom edge that paints [surface]'s
  /// solid color, so a pull up past the sheet's height shows no gap.
  Widget _pullFill(
    BuildContext context,
    WidgetStyle surface,
    EdgeInsets margin,
  ) {
    final corners =
        surface.borderRadius?.resolve(Directionality.of(context)) ??
        BorderRadius.zero;
    // The box starts at least a whole pixel row above the surface's bottom
    // edge, so the fill overlaps the surface's edge row, and as far up as
    // the bottom corners are round, to cover their notches.
    final lift = math.max(
      math.max(corners.bottomLeft.y, corners.bottomRight.y),
      _OutsideSurfaceClipper.overlap,
    );
    final reach = MediaQuery.sizeOf(context).height;
    return Positioned(
      left: margin.left,
      right: margin.right,
      bottom: margin.bottom - reach,
      height: reach + lift,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: ClipPath(
            clipper: _OutsideSurfaceClipper(
              bottomLeft: corners.bottomLeft,
              bottomRight: corners.bottomRight,
              edge: lift,
            ),
            child: ColoredBox(color: solidFillColor(surface)),
          ),
        ),
      ),
    );
  }

  /// The part of [style] that shapes and fills the close button's box.
  static WidgetStyle? _closeBoxOf(
    StratumModalCloseButtonCustomStyle? style,
    StratumTheme theme,
  ) {
    if (style == null) return null;
    final borderColor = style.borderColor;
    return WidgetStyle(
      width: style.side,
      height: style.side,
      borderRadius: style.borderRadius,
      backgroundColor: style.background,
      border: borderColor == null
          ? null
          : Border.all(color: borderColor, width: theme.border.md),
    );
  }

  /// [partStyles] with each part resolved for the window size.
  ///
  /// Resolved before any part's field is read: the surface adds the
  /// safe-area insets to its padding and declares its fill to the system
  /// bars, and an override replaces the whole field.
  static ModalLayoutCustomStyle _resolved(
    BuildContext context,
    ModalLayoutCustomStyle partStyles,
  ) {
    WidgetStyle? resolved(WidgetStyle? part) => part?.resolvedIn(context);
    return partStyles.copyWith(
      surface: resolved(partStyles.surface),
      top: resolved(partStyles.top),
      pageTop: resolved(partStyles.pageTop),
      tab: resolved(partStyles.tab),
      body: resolved(partStyles.body),
      handle: resolved(partStyles.handle),
      close: resolved(partStyles.close),
    );
  }

  /// The width a sheet takes at the screen, with the margins of the
  /// layers above the theme's: the last of [overrides] that sets the surface
  /// width or margin wins, as the merge does.
  double _sheetWidth(
    BuildContext context,
    double themeWidth,
    ModalLayoutStyle style,
    List<ModalLayoutCustomStyle?> overrides,
  ) {
    var width = themeWidth;
    var margin = style == ModalLayoutStyle.float
        ? const EdgeInsets.all(_floatingMargin)
        : EdgeInsets.zero;
    for (final layer in overrides) {
      final surface = layer?.surface?.resolvedIn(context);
      width = surface?.width ?? width;
      final layerMargin = surface?.margin;
      if (layerMargin != null) {
        margin = layerMargin.resolve(Directionality.of(context));
      }
    }
    return width + margin.horizontal;
  }

  /// The theme layer of every part.
  ModalLayoutCustomStyle _themeStyle(
    BuildContext context,
    StratumTheme theme,
    ModalLayoutStyle style,
    bool reachesTop,
    ModalLayoutScope? scope,
    List<ModalLayoutCustomStyle?> overrides,
  ) {
    final window = context.deviceWindow;
    final space = theme.space;
    final width = modalContentWidth(
      style: style,
      size: size,
      window: window.windowSize,
      windowWidth: window.width,
      edgeMargin: space.lg,
      modalMargin: space.xl4,
    );
    return ModalLayoutCustomStyle(
      surface: WidgetStyle(
        width: width,
        margin: style == ModalLayoutStyle.float
            ? const EdgeInsets.all(_floatingMargin)
            : null,
        padding: style == ModalLayoutStyle.modal
            ? EdgeInsets.zero
            : EdgeInsets.only(top: showIndicatorSpace ? space.lg : 0),
        backgroundColor: theme.color.background.defaults.normal,
        border: scope?.showBackground ?? true
            ? null
            : Border.all(
                color: theme.color.border.defaults.normal,
                width: theme.border.sm,
              ),
        borderRadius: modalCorners(
          style: style,
          screen: window.radius,
          sheetTop: theme.radius.sheet,
          cardLarge: theme.radius.cardLarge,
          reachesTop: reachesTop,
          touchesScreenSides:
              _sheetWidth(context, width, style, overrides) >= window.width,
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
        borderRadius: ModalCloseLook(theme).borderRadius,
        margin: EdgeInsetsDirectional.only(top: space.sm, end: space.sm),
      ),
    );
  }

  /// The system insets the content keeps clear of.
  EdgeInsets _insets(
    EdgeInsets system,
    ModalLayoutStyle style,
    bool reachesTop,
  ) {
    final isModal = style == ModalLayoutStyle.modal;
    if (!(safeArea ?? !isModal)) return EdgeInsets.zero;
    if (isModal) return system;
    return EdgeInsets.only(
      top: reachesTop ? system.top : 0,
      bottom: style == ModalLayoutStyle.float ? 0 : system.bottom,
    );
  }

  /// The room a floating sheet leaves under its card for the home
  /// indicator; the other styles keep clear of it inside the surface.
  EdgeInsets _floatClearance(EdgeInsets system, ModalLayoutStyle style) =>
      style == ModalLayoutStyle.float && (safeArea ?? true)
      ? EdgeInsets.only(bottom: system.bottom)
      : EdgeInsets.zero;

  /// [child] under media data without the insets the surface pads by, as
  /// [_insets] picks them, nor a sheet's top inset while its top edge sits
  /// below the status bar, so a scroll view in a slot pads none of them
  /// again; an inset the surface leaves to its content stays.
  Widget _slotMedia(
    BuildContext context,
    ModalLayoutStyle style, {
    required bool reachesTop,
    required Widget child,
  }) {
    if (MediaQuery.maybeOf(context) == null) return child;
    final isModal = style == ModalLayoutStyle.modal;
    final safe = safeArea ?? !isModal;
    return MediaQuery.removePadding(
      context: context,
      removeTop: safe || !(isModal || reachesTop),
      removeBottom: safe,
      removeLeft: safe && isModal,
      removeRight: safe && isModal,
      child: child,
    );
  }

  /// The [handleGap], then the shown page's slots, top to bottom. When
  /// [bounded], the body takes the height left and, under [scrollBody],
  /// scrolls on the route's primary scroll controller when [inRoute] and on
  /// its own otherwise; unbounded, it sizes to its content. A page past the
  /// first draws its top slot in [pageTop], [pushedPageTop] down.
  Widget _slots(
    ModalLayoutCustomStyle partStyles, {
    required WidgetStyle pageTop,
    required double? handleGap,
    required double pushedPageTop,
    required bool isSheet,
    required MediaGroundPictureLink picture,
    required bool bounded,
    required bool inRoute,
  }) {
    final pages = _ModalPagesHost(
      isSheet: isSheet,
      picture: picture,
      first: _PageParts(top: top, tab: tab, body: body, scrollBody: scrollBody),
      pageBuilder: (context, parts, onBack) => _pageSlots(
        context,
        partStyles,
        parts,
        pageTop: pageTop,
        pushedPageTop: pushedPageTop,
        onBack: onBack,
        bounded: bounded,
        inRoute: inRoute,
      ),
    );
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (handleGap != null) SizedBox(height: handleGap),
        Flexible(flex: bounded ? 1 : 0, child: pages),
      ],
    );
  }

  /// The slots of one page: its header when [onBack] is set, then its top,
  /// tab, and body.
  Widget _pageSlots(
    BuildContext context,
    ModalLayoutCustomStyle partStyles,
    _PageParts parts, {
    required WidgetStyle pageTop,
    required double pushedPageTop,
    required VoidCallback? onBack,
    required bool bounded,
    required bool inRoute,
  }) {
    final top = parts.top;
    final tab = parts.tab;
    final title = parts.title;
    final header = onBack == null || title == null
        ? null
        : _header(context, title, onBack);
    final bodyBox = FocusTraversalOrder(
      order: const NumericFocusOrder(3),
      child: ContainerLayout(
        style: partStyles.body ?? const WidgetStyle(),
        scroll: bounded && parts.scrollBody ? Scroll(primary: inRoute) : null,
        child: parts.body,
      ),
    );
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onBack != null && pushedPageTop > 0)
          SizedBox(height: pushedPageTop),
        if (onBack != null)
          FocusTraversalOrder(
            order: const NumericFocusOrder(1),
            child: ContainerLayout(
              style: pageTop,
              child: ColumnLayout(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [?header, ?top],
              ),
            ),
          )
        else if (top != null)
          FocusTraversalOrder(
            order: const NumericFocusOrder(1),
            child: ContainerLayout(
              style: partStyles.top ?? const WidgetStyle(),
              child: top,
            ),
          ),
        if (tab != null)
          FocusTraversalOrder(
            order: const NumericFocusOrder(2),
            child: ContainerLayout(
              style: partStyles.tab ?? const WidgetStyle(),
              child: tab,
            ),
          ),
        Flexible(flex: bounded ? 1 : 0, child: bodyBox),
      ],
    );
  }

  /// The header the app's [ModalPageHeaderScope] builds for [title].
  Widget? _header(BuildContext context, String title, VoidCallback onBack) {
    final scope = ModalPageHeaderScope.maybeOf(context);
    assert(
      scope != null,
      'A ModalLayout page past the first needs a ModalPageHeaderScope above '
      'it; StratumApplication provides one.',
    );
    return scope?.builder(context, title: title, onBack: onBack);
  }
}

/// The slots of one page of a [ModalLayout]: the first page's own, or a
/// pushed [ModalPage]'s.
class _PageParts {
  const new({
    this.entry,
    this.title,
    this.top,
    this.tab,
    required this.body,
    required this.scrollBody,
  });

  /// The page in the stack; null for the first page.
  final ModalPageEntry? entry;

  /// The header text of a page past the first; null for the first page.
  final String? title;

  final Widget? top;
  final Widget? tab;
  final Widget body;
  final bool scrollBody;

  /// Whether nothing of the page lies above [body].
  bool get isBodyAtTop => entry == null && top == null && tab == null;
}

/// Shows the last page of a modal layout's stack and keeps the pages below
/// it mounted, so a pop shows the page below as it was left.
///
/// A private child of the stateless [ModalLayout]: it holds the stack, so a
/// parent rebuild keeps the pushed pages, a new key on the layout drops
/// them, and leaving the tree completes every open push with null.
class _ModalPagesHost extends StatefulWidget {
  const new({
    required this.isSheet,
    required this.picture,
    required this.first,
    required this.pageBuilder,
  });

  final bool isSheet;

  /// The link the first page's body gets while it shows at the top edge.
  final MediaGroundPictureLink picture;
  final _PageParts first;

  /// Builds one page's slots; `onBack` is null for the first page.
  final Widget Function(
    BuildContext context,
    _PageParts parts,
    VoidCallback? onBack,
  )
  pageBuilder;

  @override
  State<_ModalPagesHost> createState() => _ModalPagesHostState();
}

class _ModalPagesHostState extends State<_ModalPagesHost> {
  /// The stack this layout holds when no route hands one; null in a route.
  ModalPagesController? _owned;

  /// The route's stack when a route shows this layout, else [_owned].
  late ModalPagesController _controller;

  /// Whether [_controller] has been listened to yet.
  var _listening = false;

  /// What Esc runs in a route: leave the shown page, or the route itself.
  VoidCallback? _onPop;

  /// What the route runs after the shown page changes; a sheet's settle.
  VoidCallback? _onPageSwitched;

  /// The pages the last notice left in the stack, oldest first.
  List<ModalPageEntry> _known = const [];

  /// The pages pushed since the last build, of which the shown one slides in.
  final Set<ModalPageEntry> _entering = {};

  /// The pages popped and still sliding out, which paint over the shown one.
  final List<ModalPageEntry> _leaving = [];

  /// Whether a page switch is moving, so the height animates with it and
  /// never for a change inside a page.
  var _switching = false;

  /// Whether the last build asked for reduced motion.
  var _reduced = false;

  /// The page the last build showed; null is the first page. A page pushed
  /// and popped before a build is never it, so it never shows, slides, or
  /// counts as a switch.
  ModalPageEntry? _drawnShown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = ModalLayoutScope.ofOwnRoute(context);
    final next = scope?.pages ?? (_owned ??= ModalPagesController());
    if (!_listening || !identical(next, _controller)) {
      if (_listening) _controller.removeListener(_onStackChanged);
      _controller = next..addListener(_onStackChanged);
      _listening = true;
      _known = next.entries;
      _entering.clear();
      _leaving.clear();
      _drawnShown = next.entries.lastOrNull;
    }
    _onPop = scope?.onPop;
    _onPageSwitched = scope?.onPageSwitched;
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onStackChanged)
      ..completeAllWithNull();
    _owned?.dispose();
    super.dispose();
  }

  /// Slides in what the stack gained, keeps what it lost until it has slid
  /// out, and tells the route the shown page changed.
  void _onStackChanged() {
    final before = _known;
    final now = _controller.entries;
    final drawnShown = _drawnShown;
    _known = now;
    // Only the page the last build showed slides out, and only the shown one
    // slides in: a page pushed under another before a frame, or popped
    // before it showed, rests where it belongs.
    setState(() {
      _entering
        ..removeWhere((entry) => !now.contains(entry))
        ..addAll(now.where((entry) => !before.contains(entry)));
      if (!_reduced &&
          drawnShown != null &&
          !now.contains(drawnShown) &&
          !_leaving.contains(drawnShown)) {
        _leaving.add(drawnShown);
      }
    });
    if (now.lastOrNull != _drawnShown) _onPageSwitched?.call();
  }

  /// The Back button of a page that is leaving: it takes no press.
  static void _inert() {}

  void _onSettled() {
    if (_switching) setState(() => _switching = false);
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.theme.animation.normal;
    _reduced = context.reducesMotion;
    final duration = motion.duration ?? Duration.zero;
    final curve = motion.curve ?? Curves.easeInOutSine;
    // A switch counts once a build shows another page, so a page pushed and
    // popped before a build moves nothing.
    if (_known.lastOrNull != _drawnShown) _switching = true;
    final animating = _switching && !_reduced;
    return ModalPagesScope(
      controller: _controller,
      leaveShown: _leavePage,
      // A plain focus handler, not `Shortcuts`: that widget's focus node adds
      // a semantics node that merges the slots' labels into one.
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _popOnEscape,
        child: ModalPageHeight(
          animate: animating,
          duration: duration,
          curve: curve,
          child: _stack(context, duration, curve),
        ),
      ),
    );
  }

  /// Leaves the shown page on Esc, and lets the key go on while the first
  /// page shows.
  KeyEventResult _popOnEscape(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !_controller.canPop) {
      return KeyEventResult.ignored;
    }
    _leavePage();
    return KeyEventResult.handled;
  }

  /// Leaves the shown page, as Esc and the header's Back button do. In a
  /// route the pop goes through the navigator, so a pop guard stays in
  /// charge; inline there is no route, so the stack pops, once a guard that
  /// holds the page let it.
  void _leavePage() {
    final onPop = _onPop;
    if (onPop != null) return onPop();
    final shown = _controller.entries.lastOrNull;
    void leave() {
      if (mounted && _controller.entries.lastOrNull == shown) {
        _controller.pop<Object?>();
      }
    }

    if (!_controller.askToLeaveShown(leave)) leave();
  }

  /// Every page stays in the stack under its own key, so the one below the
  /// last keeps its State; a popped page stays on top until it has left.
  Widget _stack(BuildContext context, Duration duration, Curve curve) {
    final entries = _known;
    _drawnShown = entries.lastOrNull;
    // Each page enters once, on the build that first shows it.
    final entering = {..._entering};
    _entering.clear();
    Widget page(
      Key key,
      _PageParts parts, {
      required ModalPagePlacement placement,
      required bool entering,
      required VoidCallback? onBack,
      VoidCallback? onGone,
    }) => _page(
      key,
      parts,
      placement: placement,
      entering: entering,
      onBack: onBack,
      duration: duration,
      curve: curve,
      onGone: onGone,
    );
    _PageParts partsOf(ModalPageEntry entry) => _PageParts(
      entry: entry,
      title: entry.page.title,
      top: entry.page.top,
      tab: entry.page.tab,
      body: entry.page.body,
      scrollBody: entry.page.scrollBody,
    );
    return StackLayout(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        page(
          const PageStorageKey<String>('first'),
          widget.first,
          placement: entries.isEmpty
              ? ModalPagePlacement.shown
              : ModalPagePlacement.covered,
          entering: false,
          onBack: null,
        ),
        for (var i = 0; i < entries.length; i++)
          page(
            PageStorageKey<ModalPageEntry>(entries[i]),
            partsOf(entries[i]),
            placement: i == entries.length - 1
                ? ModalPagePlacement.shown
                : ModalPagePlacement.covered,
            entering: i == entries.length - 1 && entering.contains(entries[i]),
            onBack: _leavePage,
          ),
        for (final entry in _leaving)
          page(
            PageStorageKey<ModalPageEntry>(entry),
            partsOf(entry),
            placement: ModalPagePlacement.popped,
            entering: false,
            onBack: _inert,
            onGone: () {
              if (mounted) setState(() => _leaving.remove(entry));
            },
          ),
      ],
    );
  }

  Widget _page(
    Key key,
    _PageParts parts, {
    required ModalPagePlacement placement,
    required bool entering,
    required VoidCallback? onBack,
    required Duration duration,
    required Curve curve,
    required VoidCallback? onGone,
  }) {
    final shown = placement == ModalPagePlacement.shown;
    // Only a shown page past the first reads as a named screen; any other
    // page sets no property, so the first page's labels keep merging as
    // they did with no stack.
    final named = onBack != null && shown;
    final isAtTop = shown && parts.isBodyAtTop;
    return KeyedSubtree(
      key: key,
      child: ModalPageMotion(
        placement: placement,
        entering: entering,
        duration: duration,
        curve: curve,
        reduced: _reduced,
        onSettled: _onSettled,
        onGone: onGone ?? () {},
        child: _PageGate(
          shown: shown,
          child: Semantics(
            scopesRoute: named ? true : null,
            namesRoute: named ? true : null,
            // Set for every page past the first, shown or not: a page that
            // stops being named keeps it, since the framework asserts when
            // `scopesRoute` outlasts it for one update.
            explicitChildNodes: onBack != null,
            label: named ? parts.title : null,
            child: ModalPageEntryScope(
              pages: _controller,
              entry: parts.entry,
              child: ModalPartsScope(
                isSheet: widget.isSheet,
                picture: isAtTop ? widget.picture : null,
                child: Builder(
                  builder: (context) =>
                      widget.pageBuilder(context, parts, onBack),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps a page below the shown one out of ticks, focus, semantics, and the
/// route's primary scroll controller.
class _PageGate extends StatelessWidget {
  const new({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inherited = context
        .dependOnInheritedWidgetOfExactType<PrimaryScrollController>();
    return TickerMode(
      enabled: shown,
      child: ExcludeFocus(
        excluding: !shown,
        child: ExcludeSemantics(
          excluding: !shown,
          // The same widget type in both states keeps the page's State
          // when the shown page changes.
          child: shown && inherited?.controller != null
              ? PrimaryScrollController(
                  controller: inherited!.controller!,
                  scrollDirection: inherited.scrollDirection,
                  automaticallyInheritForPlatforms:
                      inherited.automaticallyInheritForPlatforms,
                  child: child,
                )
              : PrimaryScrollController.none(child: child),
        ),
      ),
    );
  }
}

/// Reads the grab cursor for a sheet handle, and the grabbing cursor while the
/// primary button is pressed on it, then hands it to [builder].
///
/// The listener joins no gesture arena, so a drag and a tap on the handle
/// reach their own detectors as before.
class _HandleCursor extends StatefulWidget {
  const new({required this.builder});

  final Widget Function(MouseCursor cursor) builder;

  @override
  State<_HandleCursor> createState() => _HandleCursorState();
}

class _HandleCursorState extends State<_HandleCursor> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) => _press(event.buttons & kPrimaryButton != 0),
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      child: widget.builder(
        _pressed ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
      ),
    );
  }
}

/// Clips to the part of a box that lies outside a surface whose bottom edge
/// sits [edge] below the box's top and whose bottom corners are round.
class _OutsideSurfaceClipper extends CustomClipper<Path> {
  const new({
    required this.bottomLeft,
    required this.bottomRight,
    required this.edge,
  });

  final Radius bottomLeft;
  final Radius bottomRight;
  final double edge;

  /// How far the surface's bottom edge is moved up for the clip, so the fill
  /// overlaps it by a whole pixel row: where the edge lands between pixels,
  /// the edge row holds only part surface and part fill, and a smaller
  /// overlap lets the scrim show through that row as a gray line.
  static const double overlap = 1;

  @override
  Path getClip(Size size) {
    final surface = RRect.fromLTRBAndCorners(
      0,
      -size.height,
      size.width,
      edge - overlap,
      bottomLeft: bottomLeft,
      bottomRight: bottomRight,
    );
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(surface),
    );
  }

  @override
  bool shouldReclip(_OutsideSurfaceClipper oldClipper) =>
      bottomLeft != oldClipper.bottomLeft ||
      bottomRight != oldClipper.bottomRight ||
      edge != oldClipper.edge;
}
