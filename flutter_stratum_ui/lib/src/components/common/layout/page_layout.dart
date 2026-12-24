import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_drawer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_key_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/side_divider.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_safe_area.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/responsive/responsive.dart';
import 'package:flutter_stratum_ui/src/components/common/model/solid_fill.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_pane.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_setting/widget_setting_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/setting_binding.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style_scope.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_view.dart';

/// The settings namespace and the value names a page remembers its side
/// pane widths under.
const String _settingNamespace = 'stratum.page_layout';
const String _leftWidthName = 'left_width';
const String _rightWidthName = 'right_width';

/// Opens and closes a [PageLayout]'s drawers and holds the chosen widths of its
/// inline side panes; [PageLayout.of] returns it.
///
/// [openLeft], [openRight], and [close] drive the drawers of the page it is
/// attached to; it owns the side the app asked open, while the page owns
/// the drawn, animated drawer, and each open and close reports through
/// `PageLayout.onDrawerChanged`. [leftWidth] and [rightWidth] hold the
/// EndUser's chosen widths, never the window-clamped widths the page draws;
/// null means none is chosen. Pass kept widths to the constructor to restore
/// them, and set them from code. A kept width is data, not misuse: one that is
/// not a finite number of at least 0, such as NaN or infinity read back from
/// storage, reads as null in every build. It
/// notifies only when a set changes a width: from code, or once a pane resize
/// settles; never per drag frame, never when a window clamp changes only the
/// drawn width, and never for a drawer. A [PageLayout] given none makes its
/// own, as a [ScrollController], and disposes only that one.
class PageLayoutController extends ChangeNotifier {
  /// Starts with [leftWidth] and [rightWidth], such as ones the app kept,
  /// to restore them.
  new({double? leftWidth, double? rightWidth})
    : _leftWidth = _checked(leftWidth),
      _rightWidth = _checked(rightWidth);

  double? _leftWidth;
  double? _rightWidth;

  /// The page the drawer calls drive; null while no page holds this.
  _PageLayoutState? _layout;

  /// The side the app asked open; null while no drawer is open or opening.
  PageDrawerSide? _openSide;

  /// The chosen width of the inline `left` pane, in logical pixels.
  double? get leftWidth => _leftWidth;

  set leftWidth(double? value) {
    final checked = _checked(value);
    if (checked == _leftWidth) return;
    _leftWidth = checked;
    notifyListeners();
  }

  /// The chosen width of the inline `right` pane, in logical pixels.
  double? get rightWidth => _rightWidth;

  set rightWidth(double? value) {
    final checked = _checked(value);
    if (checked == _rightWidth) return;
    _rightWidth = checked;
    notifyListeners();
  }

  /// Opens the start drawer and reports it open. Does nothing while `left`
  /// is null or shows inline, where `inlinePanes` resolves yes, or its
  /// drawer is already open.
  void openLeft() => _layout?._open(PageDrawerSide.left);

  /// Opens the end drawer and reports it open, as [openLeft] does for the
  /// start drawer.
  void openRight() => _layout?._open(PageDrawerSide.right);

  /// Closes the open drawer and reports it closed once it is gone; does nothing
  /// and reports nothing while no drawer is open.
  void close() => _layout?._close();

  /// Sets [leftWidth] and [rightWidth] as the setters do, without a notify,
  /// so a page can seed it inside the build phase; a null argument,
  /// or one that is not a finite number of at least 0, keeps that width as
  /// it is.
  @internal
  void restore({double? leftWidth, double? rightWidth}) {
    final checkedLeft = _checked(leftWidth);
    final checkedRight = _checked(rightWidth);
    if (checkedLeft != null) _leftWidth = checkedLeft;
    if (checkedRight != null) _rightWidth = checkedRight;
  }

  /// [width] when it is a finite number of at least 0, else null.
  static double? _checked(double? width) =>
      width != null && width.isFinite && width >= 0 ? width : null;
}

/// A page's slots in the geometry of the Figma page layout: [header] across
/// the full width on top; below it
/// [left], full height between [header] and [footer], beside a main column of
/// [mainTop] over the center column ([top] over [tab] over [body] over
/// [bottom]) and [right], which starts under [mainTop]; [footer] across the
/// full width at the end; and
/// [snack] floating at the bottom center over every slot, taking no layout
/// space.
///
/// A null slot builds nothing and takes no space. [left] is the start side and
/// [right] the end side, so both mirror under [TextDirection.rtl]. Slots take
/// plain widgets: the app picks what rebuilds by placing its own state listener
/// inside one slot or around the whole page. Each slot
/// sits under its own repaint boundary and a transparent [Material], so a slot
/// hosts any SDK widget with no `Scaffold`.
///
/// Every slot that touches a screen edge fills under that edge's system inset
/// while its content pads by it, as [safeArea] allows; [body] instead hands its
/// top and bottom insets to its children, so a body list scrolls under the home
/// indicator with its last item able to scroll clear. Children read the media
/// insets with the page's share removed, so a nested page pads nothing twice.
/// [bottom] floats over the foot of [body]'s room, which runs down to
/// [footer], and takes no layout space. While the keyboard is open and
/// [resizeToAvoidKeyboard] holds, the page above [footer] ends at the
/// keyboard's top, so [bottom] rides above it, and [footer] stays docked at the
/// bottom edge under the keyboard.
///
/// Where [inlinePanes] resolves no, below [WindowSize.tablet] by default,
/// [left] and [right] are drawers that take no space, and the one column
/// stacks [mainTop], [top], [tab], and [body], [bottom] over its foot:
/// [PageLayoutController.openLeft] and
/// [PageLayoutController.openRight] open them, a swipe from their screen
/// edge opens them while [edgeSwipe] holds, and a tap on the scrim, a drag
/// toward their edge, Esc, or back closes them, back before the route pops.
/// [leftSide] and [rightSide] set each drawer's type, width bounds, page
/// scale, and label, and [onDrawerChanged] hears each open and close. An
/// open drawer keeps focus inside it, reads as its own named screen, and
/// hides the page behind from screen readers.
///
/// Where [inlinePanes] resolves yes both sides sit inline beside the center
/// column, as two nested [SplitLayout]s, with a divider the EndUser drags or
/// moves by the arrow, Home, and End keys, within the side's width bounds. A
/// divider paints [StratumSideDivider] with its side's handle, or what
/// [leftDividerBuilder] or [rightDividerBuilder] paints in its place, and
/// always takes the drag, the keys, and focus, and reads as a slider named by
/// its side's divider label. Each seam takes no layout width: the pane sits
/// flush on the center column, and the divider overlays their edge, centered,
/// [StratumSideDivider.thickness] wide, with a hit area of the platform's
/// minimum target size. Each pane opens at the controller's chosen width, else
/// at the theme's `layouts.left-pane-width` or `layouts.right-pane-width` for
/// the window size, and the controller hears each settled resize as the new
/// width. With [rightAsOverlay], [right] opens there instead as a front drawer
/// over a scrim, with a close button. A drawer open as the window crosses into
/// inline panes closes.
///
/// While [loading] holds, a layer over the whole page refuses every tap and
/// keyboard focus, reads as a live region with [loadingLabel] or else the
/// built-in loading label, dims and blurs the page with a wash (the `loading`
/// part of [PageLayoutStyle], dark by default and light with
/// [loadingInverse]) that it declares to the system bars, and shows
/// [loadingBuilder]'s widget over the wash, else the theme's `loading` asset
/// when the theme sets one, else a large [StratumSpinnerIndeterminate],
/// with [loadingLabel], else the built-in loading label, drawn under that
/// default content while [showLoadingLabel] holds; [spinnerMetrics] replaces
/// the default spinner's values; focus returns
/// to where it sat once [loading] turns false. The layer fades in and out
/// over the theme's `fast` level with no other movement.
///
/// Each part's style layers the theme defaults, then the app-wide
/// [PageLayoutStyle] the application registers for [PageLayout], then
/// [customStyle]. Tab visits [header], [left] and its
/// divider, [mainTop], [top], [tab], [body], [bottom], the divider of [right]
/// and [right], [footer], then [snack].
///
/// The page needs bounded constraints, as a route's page has.
///
/// A solid slot fill or page fill declares itself to the system bar
/// resolver, so the automatic bar icons pick against what the page paints
/// under each bar; a gradient or image fill declares nothing, and the app
/// wraps its own `SystemBarFill` or sets explicit icons.
/// [systemStyle] sets this page's bar style as an inner scope over the
/// app-wide one.
class PageLayout extends StatefulWidget {
  const new({
    super.key,
    this.header,
    this.left,
    this.mainTop,
    this.top,
    this.tab,
    this.body,
    this.bottom,
    this.right,
    this.footer,
    this.snack,
    this.safeArea = const PageSafeArea(),
    this.resizeToAvoidKeyboard = true,
    this.loadingBuilder,
    this.loadingLabel,
    this.showLoadingLabel = true,
    this.loadingInverse = false,
    this.controller,
    this.leftSide = const PageSide(),
    this.rightSide = const PageSide(),
    this.inlinePanes = const Responsive(false, tablet: true),
    this.rightAsOverlay = false,
    this.minCenterWidth = 320,
    this.leftDividerBuilder,
    this.rightDividerBuilder,
    this.edgeSwipe = true,
    this.systemStyle,
    this.setting,
    this.loading = false,
    this.onDrawerChanged,
    this.customStyle,
    this.spinnerMetrics,
  }) : assert(
         loadingLabel == null || loadingLabel != '',
         'A loading label is text to read; pass null for the built-in one.',
       );

  /// The slot across the full width on top.
  final Widget? header;

  /// The start-side slot, full height between [header] and [footer].
  final Widget? left;

  /// The slot over the center column and [right].
  final Widget? mainTop;

  /// The center column's slot above [tab].
  final Widget? top;

  /// The center column's slot above [body].
  final Widget? tab;

  /// The center column's slot that takes the room the others leave.
  final Widget? body;

  /// The center column's slot that floats over the foot of [body], above
  /// [footer] and the keyboard, and takes no layout space.
  final Widget? bottom;

  /// The end-side slot, under [mainTop].
  final Widget? right;

  /// The slot across the full width at the end.
  final Widget? footer;

  /// The slot floating at the bottom center over every other slot.
  final Widget? snack;

  /// Which sides pad their slots by the system insets.
  final PageSafeArea safeArea;

  /// Whether the page above [footer] ends at the keyboard's top while the
  /// keyboard is open; false lets the keyboard cover the page's lower part.
  final bool resizeToAvoidKeyboard;

  /// Whether a layer blocks the page and reads as busy.
  final bool loading;

  /// Builds what the loading layer shows; null shows the theme's `loading`
  /// asset when the theme sets one, centered and scaled to fit a box the
  /// spinner's extra-huge side, else a large [StratumSpinnerIndeterminate]
  /// with its own sizes and a theme icon color. The
  /// widget sits over the layer's wash, which, with the blocking, the
  /// announcement, and the fade, stays whatever it builds.
  final WidgetBuilder? loadingBuilder;

  /// The text the loading layer draws under its default content, centered
  /// and wrapping, and announces in place of the built-in loading label; a
  /// [loadingBuilder] draws none of it but the announcement still reads it.
  /// Null stands for the built-in loading label; an empty string is
  /// rejected.
  final String? loadingLabel;

  /// Whether the loading layer draws [loadingLabel], or else the built-in
  /// loading label, under its default content; a screen reader reads the
  /// label either way.
  final bool showLoadingLabel;

  /// Whether the loading wash is the light `normal` background with a
  /// secondary-colored label, in place of the dark `normal-inverse` wash with
  /// a primary-inverse label.
  final bool loadingInverse;

  /// The values of the default loading spinner, passed to it as its `metrics:`;
  /// null draws the spinner's own values at its size. A [loadingBuilder]
  /// draws no spinner, so it ignores this field.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// Opens and closes the drawers and holds the chosen side pane widths;
  /// null makes one of the page's own.
  final PageLayoutController? controller;

  /// How [left] behaves as a drawer, and the width bounds of its inline
  /// pane.
  final PageSide leftSide;

  /// How [right] behaves as a drawer, and the width bounds of its inline
  /// pane.
  final PageSide rightSide;

  /// The page layout's responsive prop: whether [left] and [right] sit
  /// inline beside the center column. Resolves no on
  /// a window size to show both as drawers; the default is no with a
  /// tablet override of yes.
  final Responsive<bool> inlinePanes;

  /// Whether [right] opens where [inlinePanes] resolves yes as a front
  /// overlay drawer with a scrim and a close button, as wide as the
  /// theme's `layouts.overlay-drawer-width` for the window size (450 px at
  /// [WindowSize.bigDesktop], 400 px below it, on the default theme),
  /// instead of an inline pane.
  final bool rightAsOverlay;

  /// The least width, in logical pixels, the center column keeps beside the
  /// inline panes: a divider drag or key step stops there, and a window too
  /// narrow for both panes and this width narrows the panes first.
  final double minCenterWidth;

  /// Paints the divider between the inline [left] pane and the page beside
  /// it, centered on their edge; null paints [StratumSideDivider] with
  /// [leftSide]'s divider handle.
  final SplitDividerBuilder? leftDividerBuilder;

  /// Paints the divider between the center column and the inline [right]
  /// pane, as [leftDividerBuilder] does for [left].
  final SplitDividerBuilder? rightDividerBuilder;

  /// Whether a swipe in from a drawer's edge of the box opens it; turn it off
  /// on a page with sideways gestures of its own. On iOS the start edge of a
  /// page that can go back stays with the back swipe either way.
  final bool edgeSwipe;

  /// Hears the side whose drawer opens, and null once the open drawer has
  /// closed.
  final ValueChanged<PageDrawerSide?>? onDrawerChanged;

  /// The per-instance part styles, the highest layer.
  final PageLayoutStyle? customStyle;

  /// The system bar style of this page, an inner scope over the app-wide
  /// style; null adds no scope.
  final SystemStyle? systemStyle;

  /// The settings key the page remembers [controller]'s side pane widths
  /// under, in the `StratumWidgetSettings` above; null remembers nothing.
  ///
  /// - A stored width wins over [controller]'s, each on its own; a settled
  ///   resize of either saves.
  /// - The restore at the first build notifies no listener of [controller]:
  ///   read the controller after the first frame.
  /// - A later store change moves the pane through [controller], which
  ///   notifies.
  final WidgetSettingKey? setting;

  /// The controller of the nearest [PageLayout] above [context].
  ///
  /// Throws a [FlutterError] when no [PageLayout] is above [context].
  static PageLayoutController of(BuildContext context) {
    final scope = _PageLayoutScope._of(context, _PageAspect.controller);
    if (scope == null) {
      throw FlutterError(
        'PageLayout.of() was called with a context that has no PageLayout '
        'above it.\n'
        'Call it from a widget inside one of the PageLayout slots.',
      );
    }
    return scope.controller;
  }

  @override
  State<PageLayout> createState() => _PageLayoutState();
}

/// The slots, in Tab order.
enum _Slot {
  header,
  left,
  mainTop,
  top,
  tab,
  body,
  bottom,
  right,
  footer,
  snack,
}

/// The screen edges one slot touches, by side from the start.
typedef _Edges = ({bool top, bool bottom, bool start, bool end});

/// What every slot box of one build shares: the system `insets` the page
/// pads by, from [_PageLayoutState._insets], and the slots' `textStyle`.
typedef _SlotLook = ({EdgeInsetsDirectional insets, TextStyle textStyle});

/// What the drawer stage draws: the `shown` side, opening, open, or
/// closing, and whether a drawer is `open` or opening.
typedef _DrawerView = ({PageDrawerSide? shown, bool open});

const _DrawerView _noDrawer = (shown: null, open: false);

/// The fields of [_PageLayoutScope], one dependency aspect each.
enum _PageAspect { controller, drawer }

class _PageLayoutState extends State<PageLayout>
    with SingleTickerProviderStateMixin {
  /// The least release speed, in logical pixels per second toward a side,
  /// that a drag takes as a fling to that side, as Flutter's `Drawer`.
  static const double _flingVelocity = 365;

  /// The widest [PageLayout.bottom] gets on a medium or larger window.
  static const double _bottomMaxWidth = 480;

  /// The gap under [PageLayout.bottom] on a medium or larger window.
  static const double _bottomGap = 16;

  /// The window sizes on which [PageLayout.bottom] floats apart from the
  /// page's edges: tablet and up.
  static const Responsive<bool> _floatsApartOn = Responsive(
    false,
    tablet: true,
  );

  /// The controller the page made, while the app passes none.
  PageLayoutController? _ownController;

  PageLayoutController get _controller =>
      widget.controller ?? (_ownController ??= PageLayoutController());

  /// The node over every slot, whose descendants take no focus while
  /// loading.
  final _slotsNode = FocusNode(
    debugLabel: 'PageLayout slots',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// The node that held focus in a slot when loading turned true.
  FocusNode? _focusBeforeLoading;

  /// The node loading's unfocus moved focus to, once it landed.
  FocusNode? _parkedFocus;

  /// The drawer's 0-to-1 animation, which a drag also drives.
  late final _drawer = AnimationController(vsync: this)
    ..addStatusListener(_onDrawerStatus);

  /// What the drawer stage draws, published to it with no rebuild of the
  /// page.
  final _drawerView = ValueNotifier<_DrawerView>(_noDrawer);

  /// The scope the shown drawer panel keeps focus in.
  final _drawerFocus = FocusScopeNode(debugLabel: 'PageLayout drawer');

  /// The side whose drawer panel shows: opening, open, or closing.
  PageDrawerSide? _shown;

  /// The side `onDrawerChanged` last heard.
  PageDrawerSide? _reported;

  /// The side a drag moves, and the drawer progress the drag has reached.
  PageDrawerSide? _dragSide;
  double _dragValue = 0;

  /// The route a `page` drawer opened, while it shows.
  Route<void>? _pageRoute;

  /// Bumped after each frame in which the app rebuilt this page while a
  /// `page` drawer shows; its route listens, since it keeps its page built
  /// and so would show the slots it opened with.
  final _pageBuilds = ValueNotifier<int>(0);

  /// The splits of `left` beside the main column and of the center column
  /// beside `right`: each hears its EndUser's settled moves, which the page
  /// hands to the controller as widths.
  final _leftSplit = SplitLayoutController();
  final _rightSplit = SplitLayoutController();

  /// Remembers the side pane widths under [PageLayout.setting].
  late final _binding = WidgetSettingBinding(
    namespace: _settingNamespace,
    names: const [_leftWidthName, _rightWidthName],
    onStored: _onStored,
  );

  /// The controller's widths when the page first met it, before any
  /// restore; null for the page's own controller.
  double? _appDefaultLeft;
  double? _appDefaultRight;

  /// The controller's widths as this page last saw them; a settled change
  /// saves only a width that differs.
  double? _seenLeft;
  double? _seenRight;

  /// The page's own published areas; the host above reads the innermost
  /// handle on stage, which the [PageAreasProbe] at the root of [build]
  /// tracks, so no route read subscribes this State.
  final _handle = PageAreasHandle();

  /// The last areas this page wrote, so a reporter for one slot rewrites
  /// only that slot's value: `PageAreas` replaces whole.
  PageAreas? _written;

  /// The resolved `PageLayoutStyle.snack` of the last build, which the
  /// deferred write in [_publishSnack] publishes.
  WidgetStyle? _snackStyle;

  /// Whether a snack write already waits for this frame to end.
  bool _snackPending = false;

  /// The width of each split at its last layout, which turns a settled
  /// fraction into a width.
  double _leftExtent = 0;
  double _rightExtent = 0;

  Curve _curve = Curves.easeInOutSine;
  TargetPlatform _platform = defaultTargetPlatform;
  WindowSize _windowSize = WindowSize.mobile;

  @override
  void initState() {
    super.initState();
    _appDefaultLeft = widget.controller?.leftWidth;
    _appDefaultRight = widget.controller?.rightWidth;
    _controller
      .._layout = this
      ..addListener(_onControllerChanged);
    _leftSplit.addListener(() => _onSettled(PageDrawerSide.left));
    _rightSplit.addListener(() => _onSettled(PageDrawerSide.right));
    FocusManager.instance.addListener(_onPrimaryFocus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _register();
    _restore(_binding.attach(context, widget.setting));
    final motion = context.theme.animation.normal;
    final duration = motion.duration ?? Duration.zero;
    _drawer
      ..duration = duration
      ..reverseDuration = motion.reverseDuration ?? duration;
    _curve = motion.curve ?? Curves.easeInOutSine;
    _platform = Theme.of(context).platform;
    _windowSize = context.deviceWindow.windowSize;
    _closeDrawerGoneInline();
  }

  @override
  void didUpdateWidget(PageLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    final swapped = widget.controller != oldWidget.controller;
    _swapController(oldWidget.controller);
    if (widget.loading != oldWidget.loading) _moveFocusForLoading();
    _closeDrawerGoneInline();
    _rebuildDrawerPage();
    // A swapped-in controller takes the stored widths as at a first build.
    final stored = _binding.rekey(widget.setting);
    _restore(stored ?? (swapped ? _binding.stored() : null));
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onPrimaryFocus);
    _binding.dispose();
    _registryDispose();
    _handle.dispose();
    _detach(_controller);
    _ownController?.dispose();
    _drawer.dispose();
    _drawerView.dispose();
    _bottomRoom.dispose();
    _pageBuilds.dispose();
    _drawerFocus.dispose();
    _slotsNode.dispose();
    _leftSplit.dispose();
    _rightSplit.dispose();
    super.dispose();
  }

  /// The registry the host above this page provides, null with no host;
  /// re-read each dependency change, since an app may mount one above a
  /// live page.
  PageAreasController? _registry;

  /// Registers this page's handle with the nearest registry once it
  /// exists; the handle's value is null until the first layout reports.
  ///
  /// A registration during a build defers to after the frame, since the
  /// registry's scope rebuilds on the version bump; a dispose quiets the
  /// handle instead and defers the removal the same way.
  ///
  /// Reads the registry through [PageAreasRegistry.controllerOf], the
  /// non-dependent accessor: a dependent read here would subscribe this
  /// page to the registry's version notifier for its own bookkeeping
  /// alone, so every other mounted page's write would rebuild this one.
  void _register() {
    final registry = PageAreasRegistry.controllerOf(context);
    if (identical(registry, _registry)) return;
    final old = _registry;
    _registry = registry;
    if (old != null) {
      _deferRegistry(() => old.remove(_handle));
    }
    _written = null;
    _handle.detach();
    if (registry != null) {
      _deferRegistry(() => registry.add(_handle));
    }
  }

  /// Drops this page's handle from the registry it last joined; a
  /// dispose runs while the tree is locked, so the removal defers to a
  /// frame the tree no longer locks, and the quieted handle reads as no
  /// areas meanwhile.
  void _registryDispose() {
    final registry = _registry;
    _registry = null;
    _written = null;
    _handle.detach();
    if (registry == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      registry.remove(_handle);
    });
  }

  /// Runs [write] when the tree is unlocked: at once while idle or in
  /// the post-frame phase, else after this frame.
  void _deferRegistry(void Function() write) {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      write();
      return;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) => write());
  }

  /// Writes the slot [update] changes into this page's handle, so the
  /// host's margin builders read the innermost current page's areas.
  void _writeAreas(PageAreas? Function(PageAreas? areas) update) {
    final areas = update(_written);
    if (areas == _written) return;
    _written = areas;
    if (_registry == null) return;
    _handle.value = areas;
  }

  /// Publishes [snack], the page's resolved `PageLayoutStyle.snack`, once
  /// this frame ends, whether or not the page has a `snack` slot, so a
  /// theme or `customStyle.snack` change, or its removal, reaches the
  /// next notice.
  ///
  /// Writing from `build()` once the registry has a listener would ask an
  /// ancestor to `markNeedsBuild()` mid-build and crash; the write takes
  /// the last build's style, so two builds in one frame publish the later.
  void _publishSnack(WidgetStyle? snack) {
    _snackStyle = snack;
    if (_snackPending || snack == _written?.snack) return;
    _snackPending = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _snackPending = false;
      if (!mounted) return;
      final latest = _snackStyle;
      _writeAreas(
        (areas) => PageAreas(
          body: areas?.body,
          footerTop: areas?.footerTop,
          bottomTop: areas?.bottomTop,
          left: areas?.left,
          snack: latest,
        ),
      );
    });
  }

  /// Disposes the page's own controller once the app passes one, and makes
  /// a new own one from the app's widths once the app passes none; the
  /// controller in use takes over the side asked open.
  void _swapController(PageLayoutController? old) {
    final passed = widget.controller;
    if (passed == old) return;
    final previous = old ?? _ownController;
    final openSide = previous?._openSide;
    if (previous != null) _detach(previous);
    if (passed != null) {
      _ownController?.dispose();
      _ownController = null;
    } else if (old != null) {
      _ownController = PageLayoutController(
        leftWidth: old.leftWidth,
        rightWidth: old.rightWidth,
      );
    }
    _controller
      .._layout = this
      .._openSide = openSide
      ..addListener(_onControllerChanged);
    _appDefaultLeft = widget.controller?.leftWidth;
    _appDefaultRight = widget.controller?.rightWidth;
  }

  /// Lets [controller] go of this page: always drops this page's own
  /// listener, whatever [controller] holds, so a controller a later page
  /// took over never keeps a gone page's listener attached (a route swap
  /// on one shared app controller).
  void _detach(PageLayoutController controller) {
    controller.removeListener(_onControllerChanged);
    if (controller._layout != this) return;
    controller
      .._layout = null
      .._openSide = null;
  }

  /// Keeps the slot node that holds focus as loading turns true, and hands
  /// focus back as loading turns false: to that
  /// node, as long as focus still sits where loading parked it, and then into a
  /// drawer asked open meanwhile, which keeps focus inside. A
  /// route above the page, or a hidden branch, keeps its focus: the page's
  /// [PageAreasProbe] answers that, so this State depends on no route and
  /// rebuilds on no push or pop.
  void _moveFocusForLoading() {
    final manager = FocusManager.instance;
    if (widget.loading) {
      final held = _slotsNode.hasFocus ? manager.primaryFocus : null;
      _focusBeforeLoading = held;
      _parkedFocus = null;
      if (held == null) return;
      // The unfocus lands after this frame's build; read where it went.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.loading || _focusBeforeLoading != held) return;
        manager.applyFocusChangesIfNeeded();
        _parkedFocus = manager.primaryFocus;
      });
      return;
    }
    final node = _focusBeforeLoading;
    final parked = _parkedFocus;
    _focusBeforeLoading = null;
    _parkedFocus = null;
    if (!_handle.isCurrent) return;
    final restore =
        node != null &&
        (node.context?.mounted ?? false) &&
        manager.primaryFocus == parked;
    final drawerOpen = _shown != null && _controller._openSide == _shown;
    if (!restore && !drawerOpen) return;
    // The slots' Focus widget sets the same value as it rebuilds; setting
    // it first lets the requests below land in this frame.
    _slotsNode.descendantsAreFocusable = true;
    // Restoring first puts the node back in the focus history, so closing
    // the drawer returns focus to it.
    if (restore) node.requestFocus();
    if (drawerOpen && !(restore && node.ancestors.contains(_drawerFocus))) {
      _drawerFocus.requestFocus();
    }
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final style = _style(context);
    _underBottom = _UnderBottom.of(context);
    final look = (insets: _insets(context), textStyle: _textStyle(context));
    final keyboard = widget.resizeToAvoidKeyboard
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0.0;
    _publishSnack(style.snack);
    final page = StackLayout(
      fit: StackFit.expand,
      children: [
        _geometry(style, look, keyboard),
        ?_snack(style, look, keyboard),
      ],
    );
    return _UnderBottom(
      // Hides an outer page's bottom from every slot but the body, which
      // provides its own.
      active: false,
      child: PageAreasProbe(
        // Above every other widget of the page, with no render object of
        // its own, so a nested page's probe sits below this one's and the
        // systemStyle switch remounts no probe.
        handle: _handle,
        child: widget.systemStyle == null
            ? _page(style, look, theme, page)
            : SystemStyleScope(
                // Outermost, so the scope's sized look annotation covers both
                // bars' points.
                style: widget.systemStyle!,
                child: _page(style, look, theme, page),
              ),
      ),
    );
  }

  Widget _page(
    PageLayoutStyle style,
    _SlotLook look,
    StratumTheme theme,
    Widget page,
  ) {
    return ValueListenableBuilder<_DrawerView>(
      valueListenable: _drawerView,
      builder: (context, drawer, child) => _PageLayoutScope(
        controller: _controller,
        drawer: drawer,
        child: child ?? const SizedBox.shrink(),
      ),
      // Always wraps, so a style animation crossing the solid/non-solid
      // line resets no State; a page fill
      // declares itself as every slot does, else fully
      // transparent, which blends as nothing.
      child: SystemBarFill(
        color: solidFillColor(style.outer ?? const WidgetStyle()),
        child: _outerBox(style, look, theme, page),
      ),
    );
  }

  /// The page's own box: [child] under the page [style]'s `outer` fill.
  Widget _outerBox(
    PageLayoutStyle style,
    _SlotLook look,
    StratumTheme theme,
    Widget child,
  ) => ContainerLayout(
    style: style.outer ?? const WidgetStyle(),
    child: Material(
      type: MaterialType.transparency,
      textStyle: look.textStyle,
      child: IconTheme.merge(
        data: IconThemeData(color: theme.color.icon.defaults.primary),
        child: StackLayout(
          fit: StackFit.expand,
          children: [
            Focus(
              focusNode: _slotsNode,
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              descendantsAreFocusable: !widget.loading,
              descendantsAreTraversable: !widget.loading,
              child: FocusTraversalGroup(
                policy: OrderedTraversalPolicy(),
                child: _DrawerReader(
                  builder: (drawer) => PageDrawerStage(
                    progress: _drawer,
                    shown: drawer.shown,
                    open: drawer.open,
                    left: _drawerSide(PageDrawerSide.left),
                    right: _drawerSide(PageDrawerSide.right),
                    edgeSwipe: widget.edgeSwipe,
                    focusNode: _drawerFocus,
                    panel: (side, corners, {required fullWidth}) =>
                        _drawerPanel(side, corners, style, look, fullWidth),
                    onClose: _close,
                    onDragStart: _dragStart,
                    onDragUpdate: _dragUpdate,
                    onDragEnd: _dragEnd,
                    child: child,
                  ),
                ),
              ),
            ),
            _LoadingLayer(
              loading: widget.loading,
              builder: widget.loadingBuilder,
              label: widget.loadingLabel,
              showLabel: widget.showLoadingLabel,
              inverse: widget.loadingInverse,
              spinnerMetrics: widget.spinnerMetrics,
              wash: style.loading!,
            ),
          ],
        ),
      ),
    ),
  );

  /// Each part's style at [context]: the theme defaults, then the app-wide
  /// [PageLayoutStyle], then [PageLayout.customStyle],
  /// resolved for the window size.
  ///
  /// Resolved before any slot reads a field: a slot adds the safe-area
  /// insets to its part's padding and declares its fill to the system bars,
  /// and an override replaces the whole field.
  PageLayoutStyle _style(BuildContext context) {
    final style = _themeStyle(context.theme)
        .merge(
          StratumComponentDefaults.partsOf<PageLayoutStyle>(
            context,
            PageLayout,
          ),
        )
        .merge(widget.customStyle);
    WidgetStyle? resolved(WidgetStyle? part) => part?.resolvedIn(context);
    return style.copyWith(
      outer: resolved(style.outer),
      header: resolved(style.header),
      mainTop: resolved(style.mainTop),
      top: resolved(style.top),
      tab: resolved(style.tab),
      left: resolved(style.left),
      body: resolved(style.body),
      right: resolved(style.right),
      bottom: resolved(style.bottom),
      footer: resolved(style.footer),
      snack: resolved(style.snack),
      loading: resolved(style.loading),
    );
  }

  /// The slots' text style at [context]: the body text in the theme's
  /// primary text color.
  TextStyle _textStyle(BuildContext context) {
    final text = TextStyle(color: context.theme.color.text.defaults.primary);
    return Theme.of(context).textTheme.bodyMedium?.merge(text) ?? text;
  }

  // MARK: - Drawers

  /// Whether [PageLayout.inlinePanes] resolves yes for the window size,
  /// so `left` and `right` sit inline.
  bool get _inlinePanes => widget.inlinePanes.resolve(_windowSize);

  /// Whether [side] is `right` shown as the front overlay drawer, where
  /// the panes sit inline.
  bool _isOverlay(PageDrawerSide side) =>
      side == PageDrawerSide.right && widget.rightAsOverlay && _inlinePanes;

  /// [side]'s slot while it sits inline; null where it is a drawer.
  Widget? _inlineOf(PageDrawerSide side) =>
      _inlinePanes && !_isOverlay(side) ? _slotOf(side) : null;

  /// [PageLayout.left] while it sits inline; null where it is a drawer.
  Widget? get _inlineLeft => _inlineOf(PageDrawerSide.left);

  /// [PageLayout.right] while it sits inline; null where it is a drawer
  /// or the overlay drawer.
  Widget? get _inlineRight => _inlineOf(PageDrawerSide.right);

  Widget? _slotOf(PageDrawerSide side) => switch (side) {
    PageDrawerSide.left => widget.left,
    PageDrawerSide.right => widget.right,
  };

  PageSide _sideOf(PageDrawerSide side) => switch (side) {
    PageDrawerSide.left => widget.leftSide,
    PageDrawerSide.right => widget.rightSide,
  };

  PageDrawerType _typeOf(PageDrawerSide side) =>
      resolveDrawerType(_drawerSide(side) ?? _sideOf(side), _platform);

  /// Whether [side] opens as a drawer here: its slot is set, and the
  /// panes sit as drawers or [side] is the overlay drawer.
  bool _isDrawer(PageDrawerSide side) =>
      _slotOf(side) != null && (!_inlinePanes || _isOverlay(side));

  /// Whether a drag moves [side]'s drawer frame by frame: every type but
  /// `permanent` and `page`, which open or close only on release.
  bool _followsDrag(PageDrawerSide side) => switch (_typeOf(side)) {
    PageDrawerType.front || PageDrawerType.back || PageDrawerType.slide => true,
    PageDrawerType.permanent || PageDrawerType.page => false,
  };

  /// Opens [side]'s drawer, unless it has no drawer here or is already
  /// open.
  void _open(PageDrawerSide side) {
    if (!_isDrawer(side) || _controller._openSide == side) return;
    _show(side);
  }

  /// Asks [side] open, reports it, and shows it: a `page` drawer as a
  /// pushed page, a `permanent` one at once, and the others over the
  /// theme's `normal` level, with focus moved into the panel.
  void _show(PageDrawerSide side) {
    final type = _typeOf(side);
    final navigator = type == PageDrawerType.page
        ? Navigator.maybeOf(context)
        : null;
    if (type == PageDrawerType.page &&
        (navigator == null || _pageRoute != null)) {
      return;
    }
    _controller._openSide = side;
    if (_shown != side) {
      // Asked open first, so taking another side's panel away settles
      // nothing.
      _drawer.value = 0;
      _shown = navigator == null ? side : null;
    }
    _publish();
    _report(side);
    if (navigator != null) {
      _pushPage(navigator, side);
    } else if (type == PageDrawerType.permanent) {
      _focusDrawer(side);
      _drawer.value = 1;
    } else {
      _focusDrawer(side);
      _drawer.animateTo(1, curve: _curve);
    }
  }

  /// Moves focus into [side]'s panel once the frame that shows it lands:
  /// a focus scope node takes a request only while it is in the focus
  /// tree.
  ///
  /// A page under another route, such as an open modal, or in a hidden
  /// branch, takes no focus from it; the page's [PageAreasProbe] answers
  /// that, as in [_moveFocusForLoading].
  void _focusDrawer(PageDrawerSide side) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _shown != side || _controller._openSide != side) return;
      if (!_handle.isCurrent) return;
      _drawerFocus.requestFocus();
    });
  }

  /// Pushes [side]'s content as a page through the app's page transitions,
  /// rebuilt each time the app rebuilds this page; once it pops, the drawer
  /// reads closed.
  void _pushPage(NavigatorState navigator, PageDrawerSide side) {
    final route = MaterialPageRoute<void>(
      builder: (_) => ValueListenableBuilder<int>(
        valueListenable: _pageBuilds,
        builder: (context, _, _) => _drawerPage(context, side),
      ),
    );
    _pageRoute = route;
    unawaited(
      navigator.push(route).whenComplete(() {
        if (!mounted || _pageRoute != route) return;
        _pageRoute = null;
        _controller._openSide = null;
        _publish();
        _report(null);
      }),
    );
  }

  /// Closes the open drawer; nothing happens while none is open.
  void _close() {
    if (_controller._openSide == null) return;
    _controller._openSide = null;
    final route = _pageRoute;
    if (route == null) {
      _publish();
      _hide();
      return;
    }
    _pageRoute = null;
    if (route.isCurrent) {
      route.navigator?.pop();
    } else if (route.isActive) {
      route.navigator?.removeRoute(route);
    }
    _publish();
    _report(null);
  }

  /// Takes the shown panel away, at once for `permanent`, else over the
  /// theme's `normal` level; it settles closed once dismissed.
  void _hide() {
    final side = _shown;
    if (side == null || _drawer.isDismissed) {
      _settleClosed();
    } else if (_typeOf(side) == PageDrawerType.permanent) {
      _drawer.value = 0;
    } else {
      _drawer.animateBack(0, curve: _curve);
    }
  }

  void _onDrawerStatus(AnimationStatus status) {
    if (status.isDismissed && _dragSide == null) _settleClosed();
  }

  /// Drops the dismissed panel while no side is asked open, and reports
  /// the drawer closed.
  void _settleClosed() {
    if (_controller._openSide != null || !mounted) return;
    _shown = null;
    _publish();
    _report(null);
  }

  /// Closes the drawer of a side that no longer opens as one, since the
  /// window crossed into inline panes or the app turned `inlinePanes` or
  /// the overlay choice.
  ///
  /// It closes at once and reports once the frame ends, so an app that sets
  /// its own state from `onDrawerChanged` never does so during a build.
  void _closeDrawerGoneInline() {
    bool gone() {
      final side = _controller._openSide ?? _shown;
      return side != null && !_isDrawer(side);
    }

    if (!gone()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !gone()) return;
      if (_pageRoute != null) {
        _close();
        return;
      }
      _dragSide = null;
      _controller._openSide = null;
      // Dismissing settles the drawer closed; a drawer still at 0 settles
      // here.
      _drawer.value = 0;
      _settleClosed();
    });
  }

  void _publish() =>
      _drawerView.value = (shown: _shown, open: _controller._openSide != null);

  /// Tells `onDrawerChanged` about [side] once per change.
  void _report(PageDrawerSide? side) {
    if (_reported == side) return;
    _reported = side;
    widget.onDrawerChanged?.call(side);
  }

  /// Starts a drag of [side]'s drawer from an edge swipe or on its shown
  /// panel; a drag never starts on a side while another side shows.
  void _dragStart(PageDrawerSide side) {
    if (!_isDrawer(side) || _pageRoute != null) return;
    if (_shown != null && _shown != side) return;
    _dragSide = side;
    if (!_followsDrag(side)) {
      _dragValue = _controller._openSide == side ? 1 : 0;
      return;
    }
    _drawer.stop();
    _dragValue = _drawer.value;
    if (_shown == null) {
      _shown = side;
      _publish();
    }
  }

  /// Moves the dragged drawer by [delta], a share of its width.
  void _dragUpdate(double delta) {
    final side = _dragSide;
    if (side == null) return;
    _dragValue = (_dragValue + delta).clamp(0.0, 1.0);
    if (_followsDrag(side)) _drawer.value = _dragValue;
  }

  /// Opens the dragged drawer on a fling toward open or a release past
  /// half open, and closes it otherwise.
  void _dragEnd(double velocity) {
    final side = _dragSide;
    if (side == null) return;
    _dragSide = null;
    final open = velocity.abs() >= _flingVelocity
        ? velocity > 0
        : _dragValue >= 0.5;
    if (open && _controller._openSide != side) {
      _show(side);
    } else if (open) {
      if (_followsDrag(side)) _drawer.animateTo(1, curve: _curve);
    } else if (_controller._openSide != null) {
      _close();
    } else {
      _hide();
    }
  }

  /// [side]'s drawer, or null where it has none: the overlay drawer is a
  /// `front` drawer as wide as the theme's `layouts.overlay-drawer-width`
  /// for the window size, never wider than the box, with the side's label.
  PageSide? _drawerSide(PageDrawerSide side) {
    if (!_isDrawer(side)) return null;
    if (!_isOverlay(side)) return _sideOf(side);
    final width = context.theme.layouts.overlayDrawerWidth;
    return PageSide(
      type: PageDrawerType.front,
      minWidth: width,
      maxWidth: width,
      semanticsLabel: _sideOf(side).semanticsLabel,
    );
  }

  /// [side]'s drawer panel: its slot in the normal fill, under the side's
  /// resolved slot style and the `shadow/4` effect, with [corners] on its
  /// screen corners, padded by the insets of the top, bottom, and its own
  /// screen edge, and the close button over it as the overlay drawer or a
  /// drawer as wide as the box ([fullWidth]), which has no scrim beside it.
  Widget _drawerPanel(
    PageDrawerSide side,
    BorderRadius corners,
    PageLayoutStyle style,
    _SlotLook look,
    bool fullWidth,
  ) {
    final start = side == PageDrawerSide.left;
    final fill = WidgetStyle(
      backgroundColor: context.theme.color.background.defaults.normal,
      dropShadow: context.theme.shadow.level4,
      borderRadius: corners,
    ).merge(start ? style.left : style.right);
    final slot = _slotOf(side) ?? const SizedBox.shrink();
    final overlay = _isOverlay(side);
    final content = _withClose(
      slot,
      show: fullWidth || overlay,
      corner: fullWidth && !start
          ? AlignmentDirectional.topStart
          : AlignmentDirectional.topEnd,
      farInset: fullWidth ? (start ? look.insets.end : look.insets.start) : 0,
    );
    return _slotBox(
      start ? _Slot.left : _Slot.right,
      content,
      fill,
      look,
      edges: (top: true, bottom: true, start: start, end: !start),
    );
  }

  /// [child] filling a drawer, with a close button, while [show] holds, at
  /// its [corner], [farInset] in from the screen edge that corner touches,
  /// that Tab visits after [child], as `ModalLayout` shows its own.
  ///
  /// The wrapper keeps its shape whether [show] holds, so [child] keeps its
  /// state as the box crosses the width where the drawer fills it.
  Widget _withClose(
    Widget child, {
    required bool show,
    required AlignmentDirectional corner,
    double farInset = 0,
  }) => FocusTraversalGroup(
    policy: OrderedTraversalPolicy(),
    child: StackLayout(
      fit: StackFit.expand,
      children: [
        FocusTraversalOrder(order: const NumericFocusOrder(1), child: child),
        PositionedDirectional(
          top: 0,
          start: corner == AlignmentDirectional.topStart ? farInset : null,
          end: corner == AlignmentDirectional.topEnd ? farInset : null,
          child: FocusTraversalOrder(
            order: const NumericFocusOrder(2),
            child: show
                ? ContainerLayout(
                    interaction: Interaction(onTap: _close),
                    semantics: SemanticsProperties(
                      label: builtInLabelsOf(context).closeButtonLabel,
                    ),
                    child: const Icon(PhosphorIconsRegular.x),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    ),
  );

  /// [side]'s content as the page a `page` drawer opens, read at the
  /// route's [context]: the normal fill and the side's slot style over the
  /// whole screen and its content padded by every inset, read as a named
  /// screen that takes focus and closes by Esc.
  Widget _drawerPage(BuildContext context, PageDrawerSide side) {
    final start = side == PageDrawerSide.left;
    final style = _style(context);
    return ScrollKeyLayer(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label:
            _sideOf(side).semanticsLabel ??
            builtInLabelsOf(context).drawerLabel,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                _closePage(context),
          },
          // The route's own scope holds focus after the push, above any key
          // binding inside the page; this scope takes it, so Esc reaches the
          // binding above.
          child: FocusScope(
            autofocus: true,
            child: IconTheme.merge(
              data: IconThemeData(
                color: context.theme.color.icon.defaults.primary,
              ),
              child: _slotBox(
                start ? _Slot.left : _Slot.right,
                _slotOf(side) ?? const SizedBox.shrink(),
                WidgetStyle(
                  backgroundColor:
                      context.theme.color.background.defaults.normal,
                ).merge(start ? style.left : style.right),
                (insets: _insets(context), textStyle: _textStyle(context)),
                edges: (top: true, bottom: true, start: true, end: true),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Rebuilds the shown `page` drawer's content with the app's new slots
  /// once this frame ends: its route lives outside this subtree, so marking
  /// it during this build would assert.
  void _rebuildDrawerPage() {
    if (_pageRoute == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageRoute != null) _pageBuilds.value++;
    });
  }

  /// Closes the `page` drawer shown at the route's [context] by the
  /// controller's close path, with one report; once the page that opened it
  /// is gone, the route pops itself.
  void _closePage(BuildContext context) {
    if (mounted) {
      _close();
    } else {
      Navigator.maybePop(context);
    }
  }

  // MARK: - Layout

  Widget _reportedSlot(_Slot which, Widget child) => PageAreasReporter(
    report: (rect) {
      switch (which) {
        case _Slot.body:
          _writeAreas(
            (areas) => PageAreas(
              body: rect,
              footerTop: areas?.footerTop,
              bottomTop: areas?.bottomTop,
              left: areas?.left,
              snack: areas?.snack,
            ),
          );
        case _Slot.footer:
          _writeAreas(
            (areas) => PageAreas(
              body: areas?.body,
              footerTop: rect.top,
              bottomTop: areas?.bottomTop,
              left: areas?.left,
              snack: areas?.snack,
            ),
          );
        case _Slot.left:
          _writeAreas(
            (areas) => PageAreas(
              body: areas?.body,
              footerTop: areas?.footerTop,
              bottomTop: areas?.bottomTop,
              left: rect,
              snack: areas?.snack,
            ),
          );
        case _Slot.header:
        case _Slot.mainTop:
        case _Slot.top:
        case _Slot.tab:
        case _Slot.bottom:
        case _Slot.right:
        case _Slot.snack:
          break;
      }
    },
    child: child,
  );

  /// Whether [PageLayout.bottom] floats apart from the page's edges: a medium
  /// or larger window; a compact one spans the center column.
  bool get _bottomFloatsApart => _floatsApartOn.resolve(_windowSize);

  /// The room under the bottom slot's box in its layer: nothing on a compact
  /// window, where the box pads its content by the inset itself; else
  /// [_bottomGap], and the bottom inset too where no footer sits under it.
  double _bottomOuterPadding(_SlotLook look) {
    if (!_bottomFloatsApart) return 0;
    return _bottomGap + (widget.footer == null ? look.insets.bottom : 0);
  }

  /// [style] for a floating bottom box: [_bottomMaxWidth] wide at most, and
  /// that wide where the room allows; a Developer's narrower width stands.
  WidgetStyle _bottomBoxStyle(WidgetStyle? style) {
    final box = style ?? const WidgetStyle();
    return box.copyWith(
      width: math.min(box.width ?? _bottomMaxWidth, _bottomMaxWidth),
      maxWidth: math.min(box.maxWidth ?? _bottomMaxWidth, _bottomMaxWidth),
    );
  }

  /// [PageLayout.bottom] in its slot box: as wide as the room on a compact
  /// window, [_bottomBoxStyle] on a medium or larger one.
  Widget _bottomSlotBox(PageLayoutStyle style, _SlotLook look) {
    final fill = _bottomFloatsApart
        ? _bottomBoxStyle(style.bottom)
        : style.bottom;
    return _slotBox(_Slot.bottom, widget.bottom!, fill, look);
  }

  /// The box [_BottomFloat] last reported, in global coordinates, at its
  /// rest place; null while no bottom is held.
  Rect? _bottomRect;

  /// Whether [PageLayout.bottom] has come to rest shown: set once its show
  /// ends, cleared once its hide ends.
  bool _bottomShown = false;

  /// Whether a focus lift serves the box: it rests shown and no hide has
  /// started, since a box on its way out covers nothing worth a scroll.
  bool get _liftsAboveBottom => _bottomShown && widget.bottom != null;

  /// Keeps the box's rest rect; once the box rests shown, settles on it.
  void _onBottomReport(Rect rect) {
    final old = _bottomRect;
    _bottomRect = rect;
    // The snack measures its room beside the box at its next paint.
    if (rect.left != old?.left || rect.width != old?.width) {
      _snackPair.follower?.markNeedsPaint();
    }
    if (_bottomShown) _onBottomSettled();
  }

  /// Takes [PageLayout.bottom]'s rest: true once it is shown, false once a
  /// hide ends, which leaves no rect.
  void _onBottomRest(bool shown) {
    _bottomShown = shown;
    if (!shown) _bottomRect = null;
    _onBottomSettled();
  }

  /// The room under the box the last build asked for.
  double _bottomPad = 0;

  /// Whether this page sits in the body of a page whose `bottom` shows, whose
  /// end room its media then holds as a bottom inset.
  bool _underBottom = false;

  /// Whether the page pads its bottom by the media's bottom inset: its flag,
  /// or the end room an outer page's `bottom` keeps in the body.
  bool get _safeBottom => widget.safeArea.bottom || _underBottom;

  /// The end room the body keeps under [PageLayout.bottom]: from the body
  /// room's bottom to the box's top while the box rests shown, else 0.
  final _bottomRoom = ValueNotifier<double>(0);

  /// Settles what depends on the bottom box's place: the body's end room and
  /// the page's `bottomTop`, which a hide leaves at 0 and null, and a shown
  /// box with no reported rect leaves as they were.
  void _onBottomSettled() {
    final rect = _bottomRect;
    if (!_bottomShown) {
      _setBottomRoom(0);
      _writeBottomTop();
    } else if (rect != null) {
      _setBottomRoom(rect.height + _bottomPad);
      _writeBottomTop();
    }
  }

  /// Writes the bottom area's top into the page's areas, once the tree is
  /// unlocked, since a zero-duration motion rests during build: the rest
  /// rect's top while the box rests shown, else null.
  void _writeBottomTop() => _deferRegistry(() {
    if (!mounted) return;
    final top = _bottomShown ? _bottomRect?.top : null;
    if (_bottomShown && top == null) return;
    _writeAreas(
      (areas) => PageAreas(
        body: areas?.body,
        footerTop: areas?.footerTop,
        bottomTop: top,
        left: areas?.left,
        snack: areas?.snack,
      ),
    );
  });

  /// Links [PageLayout.snack] to the bottom box's rest place while a box is
  /// held, so the snack follows each move of the box in the same frame.
  final _snackLink = LayerLink();

  /// The snack's follower and the bottom box's leader while each is
  /// attached: the snack measures its room beside the box, and repaints once
  /// the box moves across.
  final _snackPair = _SnackPair();

  /// Marks the body room, so [_onPrimaryFocus] tells a focus inside the body.
  final GlobalKey _bodyKey = GlobalKey();

  /// The asks the next [_runLift] serves, in order; empty while none waits.
  final _lifts = <_LiftAsk>[];

  /// Lifts a newly focused body item clear of the box, since Tab's scroll to a
  /// focus never reaches [_RenderBodyRoom.showOnScreen].
  void _onPrimaryFocus() {
    if (!_liftsAboveBottom) return;
    final node = FocusManager.instance.primaryFocus;
    final focus = node?.context;
    final room = _bodyKey.currentContext;
    if (node == null || focus == null || room == null) return;
    var inBody = false;
    focus.visitAncestorElements((ancestor) {
      inBody = identical(ancestor, room);
      return !inBody;
    });
    final item = inBody ? focus.findRenderObject() : null;
    if (item != null) _requestLift(_LiftAsk(item, null, node));
  }

  /// Takes a [_RenderBodyRoom.showOnScreen] on [item], [rect] in its own
  /// coordinates.
  void _onBodyShown(RenderObject item, Rect? rect) =>
      _requestLift(_LiftAsk(item, rect, null));

  /// Queues [ask] to run after this frame.
  void _requestLift(_LiftAsk ask) {
    if (!_liftsAboveBottom) return;
    final waiting = _lifts.isNotEmpty;
    _lifts.add(ask);
    if (waiting) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _runLifts())
      ..ensureVisualUpdate();
  }

  /// Counts the drags that started on a vertical scroll view of the body, so
  /// an ask parked on a running scroll sees a finger take over meanwhile.
  int _drags = 0;

  /// Drops every waiting ask once a finger starts scrolling the body
  /// vertically, since a focus move lifts, a user scroll does not; a sideways
  /// drag of a nested list leaves them.
  bool _onBodyScrollStart(ScrollStartNotification notification) {
    if (notification.dragDetails == null) return false;
    if (notification.metrics.axis != Axis.vertical) return false;
    _drags++;
    _lifts.clear();
    return false;
  }

  /// Serves the waiting asks in order until one scrolls, then asks again for
  /// the rest, since that scroll leaves the layout they measure stale.
  void _runLifts() {
    final asks = [..._lifts];
    _lifts.clear();
    final scrolled = asks.indexWhere(_runLift);
    if (scrolled < 0) return;
    asks.skip(scrolled + 1).forEach(_requestLift);
  }

  /// Lifts [ask]'s item once its scroll view rests, since a reveal that still
  /// runs moves the item to a place this frame cannot measure; true when it
  /// scrolled the body.
  bool _runLift(_LiftAsk ask) {
    final item = ask.item;
    final room = _bodyKey.currentContext;
    if (!mounted || !item.attached || room == null) return false;
    final focus = ask.focus;
    if (focus != null && focus != FocusManager.instance.primaryFocus) {
      return false;
    }
    final position = _verticalPositionOf(item, room);
    if (position == null) return false;
    if (position.userScrollDirection != ScrollDirection.idle) return false;
    if (position.isScrollingNotifier.value) {
      _liftWhenResting(position, ask);
      return false;
    }
    return _liftAboveBottom(item, ask.rect ?? item.paintBounds, position);
  }

  /// Asks again for [ask] once [position] stops scrolling, unless a drag of
  /// the body started meanwhile.
  void _liftWhenResting(ScrollPosition position, _LiftAsk ask) {
    final scrolling = position.isScrollingNotifier;
    final drags = _drags;
    late final VoidCallback onRest;
    onRest = () {
      if (scrolling.value) return;
      scrolling.removeListener(onRest);
      if (mounted && drags == _drags) _requestLift(ask);
    };
    scrolling.addListener(onRest);
  }

  /// The position of the innermost vertical scroll view in the body room that
  /// holds [item]; null with none, or when a nested page that shows its own
  /// `bottom` holds it, since that page lifts it above its bar, which sits
  /// above this one.
  ScrollPosition? _verticalPositionOf(RenderObject item, BuildContext room) {
    final finder = _ItemScrollFinder(item);
    room.visitChildElements(finder.visit);
    return finder.nested ? null : finder.found;
  }

  /// Whether this page lifts [item] itself: it lifts above its `bottom` and
  /// a vertical scroll view in its body holds the item.
  bool _liftsItem(RenderObject item) {
    final room = _bodyKey.currentContext;
    return _liftsAboveBottom &&
        room != null &&
        _verticalPositionOf(item, room) != null;
  }

  /// Scrolls [position] by the part of [rect], in [item]'s coordinates, the
  /// box covers, so the whole item shows above it: to a smaller offset in a
  /// reversed view, where a larger one moves the content down; true when it
  /// scrolled.
  bool _liftAboveBottom(RenderObject item, Rect rect, ScrollPosition position) {
    final view = position.context.notificationContext?.findRenderObject();
    if (view is! RenderBox) return false;
    final overlap = _coveredPart(item, rect, view);
    if (overlap <= 0) return false;
    final reversed = axisDirectionIsReversed(position.axisDirection);
    final target = (position.pixels + (reversed ? -overlap : overlap)).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target == position.pixels) return false;
    _scrollTo(position, target);
    return true;
  }

  /// How far the shown box covers [rect], in [item]'s coordinates, from its
  /// bottom up, measured in [view]'s coordinates, whose unit a scroll pixel
  /// keeps under a scaled ancestor; 0 or less when it covers none.
  double _coveredPart(RenderObject item, Rect rect, RenderBox view) {
    final bar = _bottomRect;
    if (!_liftsAboveBottom || bar == null) return 0;
    final itemRect = MatrixUtils.transformRect(item.getTransformTo(view), rect);
    // The reported rect keeps the box's own size at its global origin.
    final barRect = view.globalToLocal(bar.topLeft) & bar.size;
    if (itemRect.right <= barRect.left || itemRect.left >= barRect.right) {
      return 0;
    }
    return itemRect.bottom - barRect.top;
  }

  /// Moves [position] to [target] over the theme's `fast` level; jumps under
  /// reduced motion or with no duration.
  void _scrollTo(ScrollPosition position, double target) {
    final motion = context.theme.animation.fast;
    final duration = motion.duration ?? Duration.zero;
    if (context.reducesMotion || duration == Duration.zero) {
      position.jumpTo(target);
      return;
    }
    unawaited(
      position.animateTo(
        target,
        duration: duration,
        curve: motion.curve ?? Curves.easeInOutSine,
      ),
    );
  }

  /// Sets the end room, after this frame's build and layout when called
  /// from inside them, since a zero-duration motion rests during build.
  void _setBottomRoom(double room) {
    if (_bottomRoom.value == room) return;
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      _bottomRoom.value = room;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onBottomSettled();
    });
  }

  /// The layer over the body room that holds [PageLayout.bottom]: its slot
  /// box inside a [_BottomFloat], as tall as its content, so the empty area
  /// above it passes hits to the body. On a medium or larger window the box
  /// is centered, [_bottomOuterPadding] above what sits under it.
  Widget _bottomLayer(PageLayoutStyle style, _SlotLook look) {
    final pad = _bottomOuterPadding(look);
    if (pad != _bottomPad) {
      _bottomPad = pad;
      _onBottomSettled();
    }
    return _BottomFloat(
      link: _snackLink,
      pair: _snackPair,
      report: _onBottomReport,
      onRest: _onBottomRest,
      room: _bottomPad,
      crossAxisAlignment: _bottomFloatsApart
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.stretch,
      child: widget.bottom == null ? null : _bottomSlotBox(style, look),
    );
  }

  /// The slots in the page geometry, a null slot and a drawer side left out,
  /// above a footer room at least [keyboard] tall: the page above the footer
  /// then ends at the keyboard's top while the footer stays docked at the
  /// bottom edge.
  Widget _geometry(PageLayoutStyle style, _SlotLook look, double keyboard) {
    final page = widget;
    Widget? slot(_Slot which, Widget? child, WidgetStyle? fill) =>
        child == null ? null : _slotBox(which, child, fill, look);
    final body = slot(_Slot.body, page.body, style.body);
    final center = ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?slot(_Slot.top, page.top, style.top),
        ?slot(_Slot.tab, page.tab, style.tab),
        Expanded(
          child: StackLayout(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              if (body == null)
                const SizedBox.shrink()
              else
                _reportedSlot(_Slot.body, body),
              _bottomLayer(style, look),
            ],
          ),
        ),
      ],
    );
    final left = slot(_Slot.left, _inlineLeft, style.left);
    final main = ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?slot(_Slot.mainTop, page.mainTop, style.mainTop),
        Expanded(
          child: _sideSplit(
            PageDrawerSide.right,
            look: look,
            column: center,
            pane: slot(_Slot.right, _inlineRight, style.right),
            order: _Slot.top,
          ),
        ),
      ],
    );
    final footer = slot(_Slot.footer, page.footer, style.footer);
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?slot(_Slot.header, page.header, style.header),
        Expanded(
          child: _sideSplit(
            PageDrawerSide.left,
            look: look,
            column: main,
            pane: left == null ? null : _reportedSlot(_Slot.left, left),
            order: _Slot.left,
          ),
        ),
        ColumnLayout(
          style: WidgetStyle(minHeight: keyboard),
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?((footer == null) ? null : _reportedSlot(_Slot.footer, footer)),
          ],
        ),
      ],
    );
  }

  /// [column] beside [side]'s inline [pane], or alone where [side] has
  /// none, as one [SplitLayout] at Tab [order], its divider painted by the
  /// side's divider builder, else [StratumSideDivider] padded by the [look]'s
  /// top and bottom insets where no slot covers that end of the seam.
  ///
  /// The divider's Home, End, and slider speak for [pane], the WAI-ARIA
  /// window splitter's primary pane, so `right`'s split passes its end pane
  /// as primary.
  ///
  /// The pane opens at the controller's chosen width, so a width set from
  /// code moves it, with no rebuild of any slot. The split stays in the tree
  /// with the pane inline and as a drawer alike, null where the panes sit
  /// as drawers, so `inlinePanes` flipping remounts nothing in [column].
  Widget _sideSplit(
    PageDrawerSide side, {
    required _SlotLook look,
    required Widget column,
    required Widget? pane,
    required _Slot order,
  }) {
    final start = side == PageDrawerSide.left;
    final config = _sideOf(side);
    final seamEdges = _edgesOf(start ? _Slot.left : _Slot.right);
    final seamInsets = EdgeInsets.only(
      top: seamEdges.top ? look.insets.top : 0,
      bottom: seamEdges.bottom ? look.insets.bottom : 0,
    );
    return FocusTraversalOrder(
      order: NumericFocusOrder(order.index + 1),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (start) {
            _leftExtent = constraints.maxWidth;
          } else {
            _rightExtent = constraints.maxWidth;
          }
          return ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final sidePane = pane == null
                  ? null
                  : SplitPane(
                      size: _paneWidth(side),
                      min: _minWidthOf(config),
                      max: config.maxWidth,
                      child: pane,
                    );
              final keep = start
                  ? _mainColumnKeep(constraints.maxWidth, leftPane: pane)
                  : widget.minCenterWidth;
              final columnPane = SplitPane(min: keep, child: column);
              return SplitLayout(
                endPrimary: !start,
                onReset: () => start
                    ? _controller.leftWidth = null
                    : _controller.rightWidth = null,
                dividerPaintedThickness: StratumSideDivider.thickness,
                controller: start ? _leftSplit : _rightSplit,
                dividerBuilder:
                    (start
                        ? widget.leftDividerBuilder
                        : widget.rightDividerBuilder) ??
                    (context, state) => ContainerLayout(
                      style: WidgetStyle(padding: seamInsets),
                      child: StratumSideDivider(
                        state: state,
                        handle: config.dividerHandle,
                      ),
                    ),
                dividerLabel: config.dividerLabel,
                panes: start ? [sidePane, columnPane] : [columnPane, sidePane],
              );
            },
          );
        },
      ),
    );
  }

  /// The width [side]'s inline pane opens at: the controller's chosen
  /// width, else the theme's `layouts.left-pane-width` or
  /// `layouts.right-pane-width` for the window size; the split bounds
  /// either by the side's width bounds and the window.
  ///
  /// A chosen width that is not a finite number of at least 0 reads as
  /// none here too, so a controller whose getter skips the check still
  /// lays out.
  double _paneWidth(PageDrawerSide side) {
    final chosen = switch (side) {
      PageDrawerSide.left => _controller.leftWidth,
      PageDrawerSide.right => _controller.rightWidth,
    };
    return PageLayoutController._checked(chosen) ??
        switch (side) {
          PageDrawerSide.left => context.theme.layouts.leftPaneWidth,
          PageDrawerSide.right => context.theme.layouts.rightPaneWidth,
        };
  }

  /// The least width of the main column beside `left` in a split [extent]
  /// wide: the center column's minimum plus room for `right` at its open
  /// width, capped at what [leftPane]'s minimum leaves, but never under the
  /// center's and `right`'s minimums.
  ///
  /// So a `left` drag stops with `right` at its open width while the window
  /// allows it, and a narrow window narrows `right`, in its own split, down
  /// to its minimum before `left` goes under its own.
  double _mainColumnKeep(double extent, {required Widget? leftPane}) {
    final center = widget.minCenterWidth;
    if (_inlineRight == null) return center;
    final leftTaken = leftPane == null
        ? 0.0
        : _minWidthOf(_sideOf(PageDrawerSide.left)) ?? 0.0;
    final rightMin = _minWidthOf(_sideOf(PageDrawerSide.right)) ?? 0.0;
    return math.min(
      center + _openWidth(PageDrawerSide.right),
      math.max(center + rightMin, extent - leftTaken),
    );
  }

  /// [side]'s open width, [_paneWidth] within the side's width bounds.
  double _openWidth(PageDrawerSide side) {
    final config = _sideOf(side);
    final max = config.maxWidth ?? double.infinity;
    return _paneWidth(side).clamp(math.min(_minWidthOf(config) ?? 0, max), max);
  }

  /// [config]'s least width, giving way to its greatest, as the drawer
  /// width does.
  static double? _minWidthOf(PageSide config) {
    final min = config.minWidth;
    final max = config.maxWidth;
    return min == null || max == null ? min : math.min(min, max);
  }

  /// Hands [side]'s settled move to the controller as the pane's width, and
  /// clears the split's own choice, so the pane keeps that width, not a
  /// share, as the window resizes.
  ///
  /// The split notifies only once an EndUser's move settles; the controller
  /// then notifies the app once.
  void _onSettled(PageDrawerSide side) {
    final start = side == PageDrawerSide.left;
    final split = start ? _leftSplit : _rightSplit;
    final share = split.fractions?[start ? 0 : 1];
    if (share == null) return;
    split.fractions = null;
    final width = share * (start ? _leftExtent : _rightExtent);
    if (start) {
      _controller.leftWidth = width;
    } else {
      _controller.rightWidth = width;
    }
  }

  /// Seeds the controller with [stored]'s widths without a notify, as the
  /// build phase needs; none leaves the controller as it is.
  void _restore(Map<String, Object?>? stored) {
    _controller.restore(
      leftWidth: _decodeWidth(stored?[_leftWidthName]),
      rightWidth: _decodeWidth(stored?[_rightWidthName]),
    );
    _seenLeft = _controller.leftWidth;
    _seenRight = _controller.rightWidth;
  }

  /// Saves a width that differs from the last one this page saw, left and
  /// right each on their own.
  void _onControllerChanged() {
    final left = _controller.leftWidth;
    if (left != _seenLeft) {
      _seenLeft = left;
      _binding.save(_leftWidthName, left);
    }
    final right = _controller.rightWidth;
    if (right != _seenRight) {
      _seenRight = right;
      _binding.save(_rightWidthName, right);
    }
  }

  /// Moves the panes to a store change's widths through the controller,
  /// which notifies, else back to the app default.
  void _onStored(Map<String, Object?> stored) {
    _controller
      ..leftWidth = _decodeWidth(stored[_leftWidthName]) ?? _appDefaultLeft
      ..rightWidth = _decodeWidth(stored[_rightWidthName]) ?? _appDefaultRight;
  }

  /// [PageLayout.snack] at the bottom center above the bottom inset and the
  /// keyboard the page makes room for, within the side insets; null when
  /// there is none. While `bottom` holds a box the snack follows the box's
  /// rest place instead, centered directly above it and moved across only as
  /// far as keeps it inside the side insets, through a compositing follower,
  /// so a keyboard, height, or window change moves both in the same frame
  /// with no build.
  Widget? _snack(PageLayoutStyle style, _SlotLook look, double keyboard) {
    final snack = widget.snack;
    if (snack == null) return null;
    final insets = look.insets;
    return ContainerLayout(
      style: WidgetStyle(
        alignment: Alignment.bottomCenter,
        padding: EdgeInsetsDirectional.only(
          start: insets.start,
          end: insets.end,
          bottom: math.max(insets.bottom, keyboard),
        ),
      ),
      child: _SnackFollower(
        link: _snackLink,
        pair: _snackPair,
        child: _slotBox(_Slot.snack, snack, style.snack, look),
      ),
    );
  }

  /// The theme layer of every part: the page fills the normal token and
  /// every slot has no fill of its own, so the whole page reads one fill.
  PageLayoutStyle _themeStyle(StratumTheme theme) {
    final fills = theme.color.background.defaults;
    final wash = widget.loadingInverse ? fills.normal : fills.normalInverse;
    return PageLayoutStyle(
      outer: WidgetStyle(backgroundColor: fills.normal),
      header: const WidgetStyle(),
      mainTop: const WidgetStyle(),
      top: const WidgetStyle(),
      tab: const WidgetStyle(),
      left: const WidgetStyle(),
      body: const WidgetStyle(),
      right: const WidgetStyle(),
      bottom: const WidgetStyle(),
      footer: const WidgetStyle(),
      snack: const WidgetStyle(),
      loading: WidgetStyle(
        backgroundColor: wash.withValues(
          alpha: wash.a * theme.data.opacity.scrim,
        ),
        backgroundBlur: theme.blur.level1,
      ),
    );
  }

  /// The system insets the page pads by on each side from the start, 0 on
  /// a side whose [PageLayout.safeArea] flag is false. A page in another
  /// page's body under a shown `bottom` pads its bottom whatever its flag,
  /// by the end room the body's media holds.
  EdgeInsetsDirectional _insets(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final safe = widget.safeArea;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return EdgeInsetsDirectional.only(
      top: safe.top ? padding.top : 0,
      bottom: _safeBottom ? padding.bottom : 0,
      start: safe.left ? (rtl ? padding.right : padding.left) : 0,
      end: safe.right ? (rtl ? padding.left : padding.right) : 0,
    );
  }

  /// The screen edges [slot] touches in the geometry of the slots present.
  _Edges _edgesOf(_Slot slot) {
    final page = widget;
    final noHeader = page.header == null;
    final noFooter = page.footer == null;
    final noLeft = _inlineLeft == null;
    final noRight = _inlineRight == null;
    // Nothing above the row of the center column and right.
    final openTop = noHeader && page.mainTop == null;
    return switch (slot) {
      _Slot.header => (top: true, bottom: false, start: true, end: true),
      _Slot.footer => (top: false, bottom: true, start: true, end: true),
      _Slot.left => (top: noHeader, bottom: noFooter, start: true, end: false),
      _Slot.right => (top: openTop, bottom: noFooter, start: false, end: true),
      _Slot.mainTop => (top: noHeader, bottom: false, start: noLeft, end: true),
      _Slot.top => (top: openTop, bottom: false, start: noLeft, end: noRight),
      _Slot.tab => (
        top: openTop && page.top == null,
        bottom: false,
        start: noLeft,
        end: noRight,
      ),
      _Slot.body => (
        top: openTop && page.top == null && page.tab == null,
        bottom: noFooter,
        start: noLeft,
        end: noRight,
      ),
      // Floats over the body room, so it is never built in a pane or drawer;
      // a medium or larger window floats it clear of the bottom edge, and the
      // room under it holds the bottom inset.
      _Slot.bottom => (
        top: false,
        bottom: noFooter && !_bottomFloatsApart,
        start: noLeft,
        end: noRight,
      ),
      _Slot.snack => (top: false, bottom: false, start: false, end: false),
    };
  }

  /// [child] in its slot box: the slot's [fill], padded inside by the
  /// [look]'s insets on the screen edges it touches, [edges] when given,
  /// else those of its place in the geometry, under its own Tab order,
  /// repaint boundary, and a transparent [Material] in the [look]'s text
  /// style.
  ///
  /// [PageLayout.body] pads by none of its top and bottom insets: its
  /// children read them, so a scroll view pads by them as it scrolls. A
  /// touched edge whose [PageLayout.safeArea] flag is false pads nothing
  /// either, and the slot's children read its inset too. Every other inset
  /// is removed for the slot's children, and so is the keyboard while the
  /// page makes room for it.
  Widget _slotBox(
    _Slot slot,
    Widget child,
    WidgetStyle? fill,
    _SlotLook look, {
    _Edges? edges,
  }) {
    final touched = edges ?? _edgesOf(slot);
    final isBody = slot == _Slot.body;
    final safe = widget.safeArea;
    final pad = look.insets;
    final padding = EdgeInsetsDirectional.only(
      top: touched.top && !isBody ? pad.top : 0,
      bottom: touched.bottom && !isBody ? pad.bottom : 0,
      start: touched.start ? pad.start : 0,
      end: touched.end ? pad.end : 0,
    );
    final box = fill ?? const WidgetStyle();
    final media = _SlotMedia(
      endRoom: isBody ? _bottomRoom : null,
      keep: (
        top: touched.top && (isBody || !safe.top),
        bottom: touched.bottom && (isBody || !_safeBottom),
        start: touched.start && !safe.left,
        end: touched.end && !safe.right,
      ),
      removeKeyboard: widget.resizeToAvoidKeyboard,
      child: Material(
        type: MaterialType.transparency,
        textStyle: look.textStyle,
        child: child,
      ),
    );
    final slots = ContainerLayout(
      repaintBoundary: true,
      style: box.copyWith(
        padding: (box.padding ?? EdgeInsets.zero).add(padding),
      ),
      child: isBody
          ? NotificationListener<ScrollStartNotification>(
              onNotification: _onBodyScrollStart,
              child: _BodyRoom(
                key: _bodyKey,
                onShown: _onBodyShown,
                child: media,
              ),
            )
          : media,
    );
    return FocusTraversalOrder(
      order: NumericFocusOrder(slot.index + 1),
      // Always wraps, so a style animation crossing the solid/non-solid
      // line resets no slot State; a solid
      // fill declares itself, else fully transparent, which blends as
      // nothing.
      child: SystemBarFill(color: solidFillColor(box), child: slots),
    );
  }
}

/// A body item to lift clear of the box: its [rect] in its own coordinates,
/// or null for its whole paint bounds, and the [focus] that asked, which must
/// still hold the primary focus, or null for a reveal.
class _LiftAsk {
  const new(this.item, this.rect, this.focus);

  final RenderObject item;
  final Rect? rect;
  final FocusNode? focus;
}

/// Walks the elements whose render objects hold an item, so it reads no
/// sibling subtree, and notes the innermost vertical scroll view among them
/// and whether a nested page that shows a `bottom` lifts the item itself.
class _ItemScrollFinder {
  new(this._item) {
    for (RenderObject? up = _item; up != null; up = up.parent) {
      _chain.add(up);
    }
  }

  final RenderObject _item;
  final _chain = <RenderObject>{};

  ScrollPosition? found;
  bool nested = false;

  /// Whether [element] holds the item.
  bool visit(Element element) {
    final render = element is RenderObjectElement ? element.renderObject : null;
    if (render != null && !_chain.contains(render)) return false;
    var holds = render != null;
    element.visitChildren((child) => holds = visit(child) || holds);
    final state = element is StatefulElement ? element.state : null;
    if (!holds) return false;
    nested |= state is _PageLayoutState && state._liftsItem(_item);
    if (found == null && state is ScrollableState) {
      final position = state.position;
      if (position.axis == Axis.vertical) found = position;
    }
    return true;
  }
}

/// Hears a screen reader's `showOnScreen` on a descendant of the body room,
/// which the viewport inside has already served, and reports it to [onShown].
class _BodyRoom extends SingleChildRenderObjectWidget {
  const new({super.key, required this.onShown, required super.child});

  final void Function(RenderObject descendant, Rect? rect) onShown;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBodyRoom(onShown);

  @override
  void updateRenderObject(BuildContext context, _RenderBodyRoom renderObject) =>
      renderObject.onShown = onShown;
}

class _RenderBodyRoom extends RenderProxyBox {
  new(this.onShown);

  void Function(RenderObject descendant, Rect? rect) onShown;

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.easeInOutSine,
  }) {
    super.showOnScreen(
      descendant: descendant,
      rect: rect,
      duration: duration,
      curve: curve,
    );
    if (descendant != null && descendant != this) onShown(descendant, rect);
  }
}

/// Publishes a [PageLayout]'s controller, for [PageLayout.of], and what its
/// drawer stage draws, one dependency aspect each, so a drawer change
/// rebuilds the stage and never a [PageLayout.of] reader.
class _PageLayoutScope extends InheritedModel<_PageAspect> {
  const new({
    required this.controller,
    required this.drawer,
    required super.child,
  });

  final PageLayoutController controller;
  final _DrawerView drawer;

  /// The nearest scope above [context], depending on its [aspect] only.
  static _PageLayoutScope? _of(BuildContext context, _PageAspect aspect) =>
      InheritedModel.inheritFrom<_PageLayoutScope>(context, aspect: aspect);

  @override
  bool updateShouldNotify(_PageLayoutScope oldWidget) =>
      controller != oldWidget.controller || drawer != oldWidget.drawer;

  @override
  bool updateShouldNotifyDependent(
    _PageLayoutScope oldWidget,
    Set<_PageAspect> dependencies,
  ) => dependencies.any(
    (aspect) => switch (aspect) {
      _PageAspect.controller => controller != oldWidget.controller,
      _PageAspect.drawer => drawer != oldWidget.drawer,
    },
  );
}

/// Builds the drawer stage from the scope's drawer aspect alone.
class _DrawerReader extends StatelessWidget {
  const new({required this.builder});

  final Widget Function(_DrawerView drawer) builder;

  @override
  Widget build(BuildContext context) => builder(
    _PageLayoutScope._of(context, _PageAspect.drawer)?.drawer ?? _noDrawer,
  );
}

/// Marks the body of a [PageLayout] whose `bottom` shows: a page nested in it
/// reads the body's end room from its media, as a bottom inset.
class _UnderBottom extends InheritedWidget {
  const new({required this.active, required super.child});

  final bool active;

  /// Whether the nearest page body above [context] keeps an end room.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_UnderBottom>()?.active ??
      false;

  @override
  bool updateShouldNotify(_UnderBottom oldWidget) => active != oldWidget.active;
}

/// [child] under its context's media data with the padding of every side
/// removed but the sides [keep] names, from the start, and with the keyboard's
/// bottom view inset removed under [removeKeyboard], so a nested page pads and
/// shrinks nothing twice.
///
/// With an [endRoom], the bottom padding is at least that room, which a
/// scroll view in [child] pads by, and [child]'s nested pages read it as
/// their own bottom inset; only [child] below the listener builds when it
/// changes.
class _SlotMedia extends StatelessWidget {
  const new({
    required this.keep,
    required this.removeKeyboard,
    required this.child,
    this.endRoom,
  });

  final _Edges keep;
  final bool removeKeyboard;
  final ValueListenable<double>? endRoom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final data = MediaQuery.of(context)
        .removePadding(
          removeLeft: !(rtl ? keep.end : keep.start),
          removeTop: !keep.top,
          removeRight: !(rtl ? keep.start : keep.end),
          removeBottom: !keep.bottom,
        )
        .removeViewInsets(removeBottom: removeKeyboard);
    final room = endRoom;
    if (room == null) return MediaQuery(data: data, child: child);
    return _withEndRoom(room, data);
  }

  /// [child] under [data] with its bottom padding raised to [room]'s value.
  Widget _withEndRoom(ValueListenable<double> room, MediaQueryData data) =>
      ValueListenableBuilder<double>(
        valueListenable: room,
        child: child,
        builder: (context, end, child) => _UnderBottom(
          active: end > 0,
          child: MediaQuery(
            data: data.copyWith(
              padding: data.padding.copyWith(
                bottom: math.max(data.padding.bottom, end),
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      );
}

/// [PageLayout.bottom]'s box with its show and hide motion: it slides up from
/// its own height as it fades in, and down as it fades out, then leaves the
/// tree; under reduced motion it only fades.
///
/// The slide is a paint transform inside the reporter, so the reported rect
/// and the room the page keeps never animate. A child present at the first
/// build rests at once. [onRest] gets true when a show ends, and once after
/// the first frame for a child present at first build; it gets false when a
/// hide ends. While hiding, the last child stays built but takes no focus,
/// semantics, or pointer.
class _BottomFloat extends StatefulWidget {
  const new({
    required this.child,
    required this.link,
    required this.pair,
    required this.report,
    required this.onRest,
    required this.room,
    required this.crossAxisAlignment,
  });

  /// The box to show, null to hide it.
  final Widget? child;

  /// Leads the snack to the box's rest place while a box is held.
  final LayerLink link;

  /// Holds the leader, so the snack finds the box it follows.
  final _SnackPair pair;

  /// Receives the box's rest rect, measured outside the slide.
  final ValueChanged<Rect> report;

  final ValueChanged<bool> onRest;

  /// The room under the box, which holds still while the box slides.
  final double room;

  /// How the layer places the box across.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<_BottomFloat> createState() => _BottomFloatState();
}

class _BottomFloatState extends State<_BottomFloat>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    value: widget.child == null ? 0 : 1,
  )..addStatusListener(_onStatus);
  late final _eased = CurvedAnimation(
    parent: _motion,
    curve: Curves.easeInOutSine,
  );

  late final Animation<Offset> _rise = _eased.drive(
    Tween(begin: const Offset(0, 1), end: Offset.zero),
  );

  static const Animation<Offset> _still = AlwaysStoppedAnimation(Offset.zero);

  /// The child on screen: the last one while a hide runs.
  Widget? _held;

  @override
  void initState() {
    super.initState();
    _held = widget.child;
    if (_held != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.child != null) widget.onRest(true);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.theme.animation.normal;
    final duration = motion.duration ?? Duration.zero;
    _motion
      ..duration = duration
      ..reverseDuration = motion.reverseDuration ?? duration;
    _eased.curve = motion.curve ?? Curves.easeInOutSine;
  }

  @override
  void didUpdateWidget(_BottomFloat oldWidget) {
    super.didUpdateWidget(oldWidget);
    final child = widget.child;
    if (child != null) _held = child;
    if (child != null && oldWidget.child == null) _motion.forward();
    if (child == null && oldWidget.child != null) _motion.reverse();
  }

  @override
  void dispose() {
    _eased.dispose();
    _motion.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status.isCompleted) widget.onRest(true);
    if (status.isDismissed && widget.child == null) {
      setState(() => _held = null);
      widget.onRest(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final held = _held;
    if (held == null) return const SizedBox.shrink();
    return ColumnLayout(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: widget.crossAxisAlignment,
      children: [
        PageAreasReporter(
          report: widget.report,
          child: _SnackLeader(
            pair: widget.pair,
            link: widget.link,
            child: _slid(held),
          ),
        ),
        if (widget.room > 0) SizedBox(height: widget.room),
      ],
    );
  }

  /// [held] faded and slid by the motion, and shut to focus, semantics, and
  /// pointer while it hides; under reduced motion it does not move.
  Widget _slid(Widget held) {
    final hiding = widget.child == null;
    return ExcludeFocus(
      excluding: hiding,
      child: ExcludeSemantics(
        excluding: hiding,
        child: IgnorePointer(
          ignoring: hiding,
          child: FadeTransition(
            opacity: _eased,
            child: SlideTransition(
              position: context.reducesMotion ? _still : _rise,
              child: held,
            ),
          ),
        ),
      ),
    );
  }
}

/// The render objects of a page's snack follower and bottom box leader,
/// each held only while attached, so a paint reads no element.
class _SnackPair {
  RenderBox? leader;
  RenderBox? follower;
}

/// The bottom box's [CompositedTransformTarget], held in [pair] while
/// attached.
class _SnackLeader extends CompositedTransformTarget {
  const new({required this.pair, required super.link, required super.child});

  final _SnackPair pair;

  @override
  RenderLeaderLayer createRenderObject(BuildContext context) =>
      _RenderSnackLeader(pair, link: link);
}

class _RenderSnackLeader extends RenderLeaderLayer {
  new(this.pair, {required super.link});

  final _SnackPair pair;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    pair.leader = this;
  }

  @override
  void detach() {
    if (identical(pair.leader, this)) pair.leader = null;
    super.detach();
  }
}

/// [PageLayout.snack]'s follower: while [link] has a leader, centered
/// directly above it and moved across only as far as keeps it inside its
/// parent, the page inside its side insets; unlinked, at its own place.
class _SnackFollower extends CompositedTransformFollower {
  const new({required super.link, required this.pair, required super.child})
    : super(
        targetAnchor: Alignment.topCenter,
        followerAnchor: Alignment.bottomCenter,
      );

  final _SnackPair pair;

  @override
  RenderFollowerLayer createRenderObject(BuildContext context) =>
      _RenderSnackFollower(pair, link: link);
}

class _RenderSnackFollower extends RenderFollowerLayer {
  new(this.pair, {required super.link})
    : super(
        leaderAnchor: Alignment.topCenter,
        followerAnchor: Alignment.bottomCenter,
      );

  final _SnackPair pair;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    pair.follower = this;
  }

  @override
  void detach() {
    if (identical(pair.follower, this)) pair.follower = null;
    super.detach();
  }

  /// Paints as [RenderFollowerLayer] does, its linked place moved across by
  /// [_shiftInside], read now, after this frame's layout.
  @override
  void paint(PaintingContext context, Offset offset) {
    final leaderSize = link.leaderSize;
    final linked = leaderSize == null
        ? this.offset
        : leaderAnchor.alongSize(leaderSize) -
              followerAnchor.alongSize(size) +
              this.offset +
              Offset(_shiftInside(leaderSize), 0);
    final follower = (layer ??= FollowerLayer(link: link))
      ..link = link
      ..showWhenUnlinked = showWhenUnlinked
      ..linkedOffset = linked
      ..unlinkedOffset = offset;
    context.pushLayer(
      follower,
      _paintChild,
      Offset.zero,
      // The follower ends up wherever the leader is, so it culls nothing.
      childPaintBounds: Rect.largest,
    );
  }

  /// Paints the child alone, as [RenderProxyBox] does; the inherited paint
  /// would push a second follower layer.
  void _paintChild(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) context.paintChild(child, offset);
  }

  /// How far across the linked child moves to stay inside the parent; 0
  /// when it fits, or while no leader is attached.
  double _shiftInside(Size leaderSize) {
    final box = pair.leader;
    final room = parent;
    if (box == null || !box.hasSize || room is! RenderBox) return 0;
    final origin = MatrixUtils.transformPoint(
      box.getTransformTo(room),
      Offset.zero,
    );
    final left =
        origin.dx +
        leaderAnchor.alongSize(leaderSize).dx -
        followerAnchor.alongSize(size).dx;
    final last = math.max(0.0, room.size.width - size.width);
    return left.clamp(0.0, last) - left;
  }
}

/// The layer that blocks a [PageLayout] while [loading]:
/// built only while [loading] holds or its fade-out runs, so its spinner
/// schedules no frame once hidden. It paints [wash] under its content and
/// declares the wash's color at this frame to the system bars, and announces
/// [label] in place of the built-in loading label; its default content draws
/// [label], else the built-in loading label, under itself when [showLabel].
class _LoadingLayer extends StatefulWidget {
  const new({
    required this.loading,
    required this.builder,
    required this.label,
    required this.showLabel,
    required this.inverse,
    required this.spinnerMetrics,
    required this.wash,
  });

  final bool loading;
  final WidgetBuilder? builder;
  final String? label;
  final bool showLabel;

  /// Whether the wash is the light one, which reads a secondary label.
  final bool inverse;

  /// The values of the default spinner, null for its own.
  final StratumSpinnerMetrics? spinnerMetrics;

  final WidgetStyle wash;

  @override
  State<_LoadingLayer> createState() => _LoadingLayerState();
}

class _LoadingLayerState extends State<_LoadingLayer>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this)
    ..addStatusListener(_onStatus);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.theme.animation.fast;
    final duration = motion.duration ?? Duration.zero;
    _fade
      ..duration = duration
      ..reverseDuration = motion.reverseDuration ?? duration;
    if (widget.loading && _fade.status == AnimationStatus.dismissed) {
      _fade.forward();
    }
  }

  @override
  void didUpdateWidget(_LoadingLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loading == oldWidget.loading) return;
    if (widget.loading) {
      _fade.forward();
    } else {
      _fade.reverse();
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  /// Rebuilds once the fade-out ends, to drop the layer.
  void _onStatus(AnimationStatus status) {
    if (status.isDismissed && mounted) setState(() {});
  }

  /// The theme's loading asset, scaled to fit a box the spinner's extra-huge
  /// side, else a large [StratumSpinnerIndeterminate]; the spinner also
  /// stands in for an asset that fails to load, at its own size in the middle
  /// of the box. The box keeps that side whatever `spinnerMetrics`
  /// names, so a larger forwarded spinner is scaled down inside it. The
  /// spinner's ring is in the inverse icon color, or the tertiary one over the
  /// light wash; it adds no node and no announcement, since the layer's own
  /// live region reads the label.
  Widget _themeContent(StratumTheme theme) {
    final icon = theme.color.icon.defaults;
    final spinner = StratumSpinnerIndeterminate(
      size: WidgetSize.large,
      metrics: widget.spinnerMetrics,
      customStyle: WidgetStyle(
        foregroundColor: widget.inverse ? icon.tertiary : icon.primaryInverse,
      ),
    );
    if (theme.assets.loading == null) return spinner;
    return SizedBox.square(
      dimension: StratumSpinnerMetrics.of(WidgetSize.extraHuge).side,
      child: StratumThemeAssetView.loading(
        fit: BoxFit.contain,
        placeholder: Center(child: spinner),
      ),
    );
  }

  StratumTextStyle get _labelStyle {
    final label = StratumTextStyle.paragraph.s18.regular;
    return widget.inverse ? label.colorSecondary : label.colorPrimaryInverse;
  }

  String _spokenLabel(BuildContext context) =>
      widget.label ?? builtInLabelsOf(context).loadingLabel;

  /// [_themeContent] with the label under it, when [_LoadingLayer.showLabel].
  /// The text stays out of the semantics tree, since the layer's own node
  /// reads it.
  Widget _defaultContent(StratumTheme theme) {
    final content = _themeContent(theme);
    if (!widget.showLabel) return content;
    final label = _spokenLabel(context);
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: theme.space.md,
      children: [
        content,
        ExcludeSemantics(
          child: ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: theme.space.md,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: _labelStyle.build(context),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.loading;
    if (!loading && _fade.isDismissed) return const SizedBox.shrink();
    final theme = context.theme;
    final curve = theme.animation.normal.curve ?? Curves.easeInOutSine;
    final opacity = _fade.drive(CurveTween(curve: curve));
    return IgnorePointer(
      ignoring: !loading,
      child: ExcludeSemantics(
        excluding: !loading,
        child: FadeTransition(
          opacity: opacity,
          alwaysIncludeSemantics: true,
          child: AbsorbPointer(
            child: BlockSemantics(
              child: Semantics(
                container: true,
                liveRegion: true,
                label: _spokenLabel(context),
                child: StackLayout(
                  fit: StackFit.expand,
                  children: [
                    _washBox(opacity),
                    Center(
                      child:
                          widget.builder?.call(context) ??
                          _defaultContent(theme),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The wash under the content, declaring its color scaled by [opacity] at
  /// every frame, so the bar icons follow the page as it is seen during the
  /// fade. The box behind the boundary paints the same pixels each frame;
  /// the boundary stops the changing declaration from repainting the blur.
  Widget _washBox(Animation<double> opacity) {
    final base = solidFillColor(widget.wash);
    return AnimatedBuilder(
      animation: opacity,
      builder: (context, child) => SystemBarFill(
        color: base.withValues(alpha: base.a * opacity.value),
        child: child!,
      ),
      child: RepaintBoundary(child: ContainerLayout(style: widget.wash)),
    );
  }
}

/// [stored] as a kept width: any `num` through [PageLayoutController._checked]
/// (a stored whole number reads back as an `int` on the web); anything else
/// reads as none.
double? _decodeWidth(Object? stored) =>
    stored is num ? PageLayoutController._checked(stored.toDouble()) : null;
