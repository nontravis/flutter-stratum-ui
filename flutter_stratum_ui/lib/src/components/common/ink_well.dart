import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show
        ContainerRenderObjectMixin,
        PipelineOwner,
        RenderObject,
        RenderObjectVisitor,
        RenderObjectWithChildMixin,
        RenderProxyBox,
        RenderSemanticsAnnotations;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/ink_well/stratum_ink_well_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_host_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/style/bent_radius.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/text_entry_guard.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_surface.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/media_plate_ink.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';

/// Whether a [StratumInkWell] with these settings takes focus: not
/// [disabled], [canRequestFocus] true, a [focusType] other than
/// [FocusType.none], and an activation callback ([onTap], [onDoubleTap],
/// [onLongPress], [onSecondaryTap]) or a non-empty [shortcuts] map.
///
/// The one tap-surface focus rule: [StratumInkWell] follows it, and a
/// scrolling `BoxLayout` gives up its own Tab stop exactly when it holds.
/// Not exported: `common/common.dart` hides it, and `box_layout.dart`
/// imports this file by path.
bool tapSurfaceTakesFocus({
  required bool disabled,
  required bool canRequestFocus,
  required FocusType focusType,
  required GestureTapCallback? onTap,
  required GestureTapCallback? onDoubleTap,
  required GestureLongPressCallback? onLongPress,
  required GestureTapCallback? onSecondaryTap,
  required Map<ShortcutActivator, VoidCallback> shortcuts,
}) {
  return !disabled &&
      canRequestFocus &&
      focusType != FocusType.none &&
      (onTap != null ||
          onDoubleTap != null ||
          onLongPress != null ||
          onSecondaryTap != null ||
          shortcuts.isNotEmpty);
}

/// Whether a box layout builds the tap surface for [interaction]: an
/// activation callback, `onHover`, `onHighlightChanged`, `onFocusChange`,
/// or a non-empty `shortcuts` map.
///
/// The one tap-surface build rule: `BoxLayout` builds a [StratumInkWell]
/// exactly when it holds, and `ContainerLayout.builder` reads the surface's
/// [InteractionState] only then. Not exported: `common/common.dart` hides
/// it, and the layouts import this file by path.
bool interactionNeedsTapSurface(Interaction interaction) =>
    interaction.onTap != null ||
    interaction.onDoubleTap != null ||
    interaction.onLongPress != null ||
    interaction.onSecondaryTap != null ||
    interaction.onHover != null ||
    interaction.onHighlightChanged != null ||
    interaction.onFocusChange != null ||
    interaction.shortcuts.isNotEmpty;

/// The [InteractionState] of the [StratumInkWell] nearest above [context],
/// or null when none is above; [context] rebuilds when it changes.
///
/// Not exported: `common/common.dart` hides it, and `container_layout.dart`
/// imports this file by path.
InteractionState? tapSurfaceStateOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_InteractionStateScope>()?.state;

/// The heading level of the node that holds a [StratumInkWell]'s button
/// node, or null when the surface builds no heading node.
///
/// On web the engine renders a header node with a label, or any node with
/// a heading level, as a heading with no tap behaviour, so the surface
/// splits: a heading node at this level holds the button node. That
/// happens exactly when [isWeb] holds, the surface builds its node
/// ([excludeFromSemantics] false), the node reads as a button ([semantics]
/// sets `button: true`, or [hasActivation] holds and [semantics] sets no
/// role-bearing field), and [semantics] sets `header: true` or a
/// `headingLevel`. The level is that `headingLevel`, else 2, the level the
/// engine gives a header.
///
/// Takes [isWeb] as a parameter, as `defaultScrollFocusable` does, so a
/// Dart VM test covers both sides. Not exported: `common/common.dart`
/// hides it.
int? tapSurfaceHeadingLevel({
  required bool isWeb,
  required bool hasActivation,
  required bool excludeFromSemantics,
  required SemanticsProperties? semantics,
}) {
  if (!isWeb || excludeFromSemantics || semantics == null) return null;
  final readsAsButton =
      semantics.button ?? (hasActivation && !_setsRole(semantics));
  if (!readsAsButton) return null;
  final level = semantics.headingLevel;
  if (level != null) return level;
  return semantics.header == true ? 2 : null;
}

/// The one way [StratumInkWell] builds the caller's semantics node, exposed as
/// a seam a VM test drives.
///
/// The node carries every field of [properties], but `header` and
/// `headingLevel` when [withoutHeading] is set (on web, so the button node
/// under the heading node renders as a button). With [underSurface] it merges
/// into the surface node above it, identifier included; without, it stays a
/// boundary where it carries an identifier. With [dropsLabel] it carries no
/// label, and with [dropsTooltip] no tooltip, for a tooltip trigger's name and
/// description that stand in for them. Not exported: `common/common.dart`
/// hides it.
Widget tapSurfaceCallerSemantics({
  required SemanticsProperties properties,
  required bool withoutHeading,
  required bool underSurface,
  bool dropsLabel = false,
  bool dropsTooltip = false,
  required Widget child,
}) => _CallerSemantics(
  properties: properties,
  withoutHeading: withoutHeading,
  underSurface: underSurface,
  dropsLabel: dropsLabel,
  dropsTooltip: dropsTooltip,
  child: child,
);

/// How far [StratumInkWell] pads its layout and hit area toward the
/// platform's minimum tap target.
enum TapTargetSize {
  /// Pads to [minimumFor] when [StratumInkWell.child] is smaller.
  platform,

  /// Keeps [StratumInkWell.child]'s own size, opting a dense UI out of the
  /// padding.
  shrinkWrap,

  /// Keeps [StratumInkWell.child]'s own footprint and grows only the hit
  /// area and the semantics node to [minimumFor], evenly on every side. A
  /// `HitOnlyRegion` must sit above the surface; `StratumApplication` places
  /// one at its root.
  hitOnly;

  /// The minimum tap target of the running platform, the one
  /// [StratumInkWell] pads to.
  static Size get currentMinimum =>
      minimumFor(defaultTargetPlatform, web: kIsWeb);

  /// The minimum tap target on [platform]: 44 x 44 on iOS, 48 x 48 on
  /// Android and Fuchsia, 24 x 24 on macOS, Windows, Linux, and [web].
  static Size minimumFor(TargetPlatform platform, {bool web = kIsWeb}) {
    if (web) return const Size(24, 24);
    return switch (platform) {
      TargetPlatform.iOS => const Size(44, 44),
      TargetPlatform.android || TargetPlatform.fuchsia => const Size(48, 48),
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => const Size(24, 24),
    };
  }
}

/// The tap surface of the design system.
///
/// Builds on [InkWell] for gestures, keyboard activation, focus, and hover,
/// and adds what [InkWell] leaves out:
///
/// * a flat overlay over [child]: the theme's `state.hover` color while
///   hovered and `state.press` while pressed;
/// * a [StratumFocusBorder] ring in its outside placement, shown per
///   [focusType] and styled by [customStyle]'s `focus`, white and black for
///   a button on a media ground;
/// * a semantics node with a button role and a disabled flag;
/// * the context-menu key and Shift+F10 for [onSecondaryTap], and a custom
///   semantics action for it, so keyboard and screen-reader users reach
///   the secondary tap;
/// * focus-scoped [shortcuts]; adding or clearing them, or
///   [onSecondaryTap], keeps [child]'s State and focus;
/// * a keep-alive while it has focus, so a lazy list never disposes the
///   focused item.
///
/// Primitives name callbacks after the gesture ([onTap]); components built
/// on this widget name theirs after the intent (`onPressed`).
class StratumInkWell extends StatefulWidget {
  const new({
    super.key,
    required this.child,
    this.statesController,
    this.borderRadius,
    this.tapTargetSize = TapTargetSize.platform,
    this.disabledPressAnimation = false,
    this.mouseCursor,
    this.focusNode,
    this.focusType = FocusType.focusedVisible,
    this.showFocusOnPrimary = true,
    this.canRequestFocus = true,
    this.autofocus = false,
    this.semantics,
    this.excludeFromSemantics = false,
    this.enableFeedback = true,
    this.secondaryTapSemanticsLabel,
    this.shortcuts = const {},
    this.disabled = false,
    this.themeMode,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.onHover,
    this.onHighlightChanged,
    this.onFocusChange,
    this.customStyle,
  }) : assert(
         secondaryTapSemanticsLabel != '',
         'StratumInkWell.secondaryTapSemanticsLabel must not be empty; pass '
         'null for the built-in show menu label.',
       );

  final Widget child;
  final GestureTapCallback? onTap;

  /// Has no keyboard or screen-reader path; never make a function
  /// reachable only by double tap (WCAG 2.1.1). Bind a key in [shortcuts]
  /// as its keyboard alternative.
  final GestureTapCallback? onDoubleTap;
  final GestureLongPressCallback? onLongPress;

  /// Also called by the context-menu key and Shift+F10 while this widget
  /// has focus, and by a custom semantics action labeled
  /// [secondaryTapSemanticsLabel].
  final GestureTapCallback? onSecondaryTap;

  /// Called with true when a pointer enters and false when it leaves, also
  /// when no activation callback is set, and never while the surface is
  /// disabled. Turning disabled under the pointer calls it once with false,
  /// and turning enabled again under it calls it once with true, after the
  /// frame that applies the change.
  final ValueChanged<bool>? onHover;
  final ValueChanged<bool>? onHighlightChanged;

  /// Turns off every callback, the overlay, the ring, and focus; semantics
  /// then report a disabled button unless [semantics] sets `enabled`.
  ///
  /// Inside a disabled component the surface acts as if this were true, and
  /// a press already down on it is cancelled at the flip.
  final bool disabled;

  /// Receives the surface's `pressed`, `hovered`, `focused`, and `disabled`
  /// states and drives the overlay. The surface writes only changes of
  /// these, so a state set here, such as a starting `{WidgetState.hovered}`,
  /// shows until the surface's own value of it changes, while an activation
  /// callback is set and [disabled] is false.
  final WidgetStatesController? statesController;

  /// Shape of the overlay and the focus ring.
  final BorderRadiusGeometry? borderRadius;

  /// Grows the layout footprint to [TapTargetSize.minimumFor] when
  /// [child] is smaller than the platform minimum; the painted child does
  /// not grow. [TapTargetSize.shrinkWrap] opts a dense UI out, keeping
  /// [child]'s own size; [TapTargetSize.hitOnly] keeps it too and grows the
  /// hit area and the semantics node.
  final TapTargetSize tapTargetSize;

  /// Turns off the hover and press overlay.
  final bool disabledPressAnimation;

  /// The cursor over the surface; null shows the enabled tap cursor (hand on
  /// the web, arrow on desktop) with an activation callback, else the arrow.
  /// Disabled with a callback it shows the forbidden cursor; with none it keeps
  /// this value; under a disabled ancestor, the default pointer.
  final MouseCursor? mouseCursor;
  final FocusNode? focusNode;

  /// Whether this widget takes focus, when it shows the ring, and whether
  /// a tap requests focus ([FocusType.focused] only).
  final FocusType focusType;

  /// Shows the ring only while this widget holds primary focus.
  final bool showFocusOnPrimary;
  final bool canRequestFocus;
  final bool autofocus;
  final ValueChanged<bool>? onFocusChange;

  /// The caller's semantics. A set `button`, true or false, decides the
  /// role; a set `link`, `textField`, `slider`, `keyboardKey`, `checked`,
  /// `mixed`, `toggled`, or a `role` other than [SemanticsRole.none]
  /// removes the default button role; any other field, such as a label,
  /// `header`, or `image`, keeps it. A set `enabled` decides the enabled
  /// flag; otherwise, with an activation callback, [disabled] does.
  /// `container` is still set. Applies also when [excludeFromSemantics] is
  /// true.
  ///
  /// On web, a node that reads as a button with `header` or `headingLevel`
  /// becomes a heading node at that level, default 2, holding the button
  /// node; native keeps one node.
  final SemanticsProperties? semantics;
  final bool excludeFromSemantics;

  /// Plays the platform click and long-press feedback.
  final bool enableFeedback;

  /// Label of the semantics action for [onSecondaryTap]; null uses
  /// `MaterialLocalizations.showMenuTooltip` when material localizations
  /// are present, else Stratum's built-in show menu label in the locale's
  /// language when the built-in labels hold it (English and Thai), else in
  /// English. An empty string asserts in debug builds; a release build reads
  /// it as given.
  final String? secondaryTapSemanticsLabel;

  /// Key bindings that fire while this widget or a descendant has focus,
  /// never while [disabled]. A binding without a control, meta, or alt
  /// modifier is skipped while focus is inside a text field, so typing
  /// still reaches the field (WCAG 2.1.4). With no activation callback the
  /// node reports focusable and no button role. An empty map builds nothing.
  final Map<ShortcutActivator, VoidCallback> shortcuts;

  /// This surface's own style: its `focus` field restyles this surface's
  /// focus ring, level 3, over the app-wide `StratumInkWellStyle` under
  /// `StratumInkWell` in `componentPartDefaults`, level 2; every field of
  /// it takes effect.
  final StratumInkWellStyle? customStyle;

  /// The theme mode of the hover and press overlay; null takes the nearest
  /// given mode above, else the app's.
  final ThemeMode? themeMode;

  @override
  State<StratumInkWell> createState() => _StratumInkWellState();
}

class _StratumInkWellState extends State<StratumInkWell>
    with AutomaticKeepAliveClientMixin<StratumInkWell> {
  /// The tooltip trigger above that names this surface's node, if any.
  TriggerSemanticsScope? _trigger;

  /// The kind of the pointer that last pressed the surface.
  PointerDeviceKind _lastPointerKind = PointerDeviceKind.touch;

  /// The claim this surface holds, or waits on, at that trigger.
  TriggerClaim? _heldClaim;

  /// The trigger scope this surface asked to be named by.
  TriggerSemanticsScope? _askedScope;

  /// The keys that open a context menu.
  static const _contextMenuKeys = [
    SingleActivator(LogicalKeyboardKey.contextMenu),
    SingleActivator(LogicalKeyboardKey.f10, shift: true),
  ];

  /// The keys that press the surface.
  static final Set<LogicalKeyboardKey> _activationKeys = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.gameButtonA,
  };

  // Shadows InkWell's activate actions for the child, so a key a focused
  // descendant passes on goes up instead of tapping the surface. One
  // instance, so its Actions scope never notifies on a rebuild.
  static final Map<Type, Action<Intent>> _inertActivation = {
    ActivateIntent: _NeverEnabledAction<ActivateIntent>(),
    ButtonActivateIntent: _NeverEnabledAction<ButtonActivateIntent>(),
  };

  // The physical key of the key down that started the press now held, null
  // with no press. Only that key's release runs the action.
  PhysicalKeyboardKey? _pressedKey;

  // InkWell's own states, which only InkWell writes after the seed at mount:
  // created once and never swapped, so every end of its pointer press
  // reaches the surface as a drop of `pressed`, a drop InkWell's highlight
  // report can miss.
  final WidgetStatesController _inkStates = WidgetStatesController();

  // The touch sessions InkWell may still resolve, in open order. Every finger
  // from the first down to the last up is one session, one press, since
  // InkWell's callbacks carry no pointer. A session opens at a raw down:
  // InkWell's `pressed` waits out the tap-down delay, the raw down does not.
  final List<_TouchSession> _sessions = [];

  // The session whose pointer event is dispatching now, null between
  // dispatches. The Listener's handler runs before the gesture route of the
  // same event, so a gesture callback inside that dispatch belongs to it.
  _TouchSession? _dispatchSession;

  // Whether `_inkStates` held `pressed` at its last change, and the session
  // that `pressed` belongs to.
  bool _inkPressed = false;
  _TouchSession? _inkPressOwner;

  // The states this surface last wrote to the states controller in use. It
  // writes only their changes, so a state the caller sets stays until the
  // surface's own value of that state changes.
  Set<WidgetState> _shownStates = const {};

  // The value `onHighlightChanged` last reported. The key and pointer
  // presses share one highlight, so each report is an edge of it.
  bool _highlightReported = false;

  // Created on first use and kept until dispose, as TextField does, so a
  // node that InkWell's Focus still holds is never disposed mid-update.
  FocusNode? _internalFocusNode;
  WidgetStatesController? _internalStatesController;

  // InkWell's own node: the outer Focus holds the surface's node in every
  // mode, so InkWell never gets it. Owned here and kept until dispose like
  // _internalFocusNode; passing InkWell null instead would let its Focus
  // keep a listener on its own node across each null-to-node swap.
  FocusNode? _inkFocusNode;

  // The CallbackShortcuts above Material comes and goes with the shortcuts
  // and secondary tap. The GlobalKey makes Flutter move Material's element
  // instead of rebuilding it, so InkWell and the child keep their State.
  final GlobalKey _surfaceKey = GlobalKey(debugLabel: 'StratumInkWell.surface');

  // Keeps the child's State when a plate's color starts or ends around it.
  final GlobalKey _childKey = GlobalKey(debugLabel: 'StratumInkWell.child');

  // Whether a mouse pointer is over the surface, disabled or not: the
  // region in `build` reports it in every state, so a disabled flip under
  // a still pointer knows the pointer is there.
  final ValueNotifier<bool> _pointerInside = ValueNotifier(false);

  // The value `onHover` last reported: a pointer over the surface while it
  // is not disabled.
  bool _hoverReported = false;

  // [_disabled] at the last dependency change or widget update, null
  // before the first. The pointer handlers and the post-frame report read
  // it, since they run outside a build.
  bool? _trackedDisabled;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  WidgetStatesController get _statesController =>
      widget.statesController ??
      (_internalStatesController ??= WidgetStatesController());

  /// [StratumInkWell.disabled], or inside a disabled component. A flip of
  /// the scope rebuilds the surface, and [InkWell] then disposes the
  /// recognizers of a press already down.
  bool get _disabled => widget.disabled || StratumDisabledScope.of(context);

  bool get _hasActivation => _activates(widget);

  static bool _activates(StratumInkWell surface) =>
      surface.onTap != null ||
      surface.onDoubleTap != null ||
      surface.onLongPress != null ||
      surface.onSecondaryTap != null;

  /// Keeps a focused item alive in a lazy list, whether or not its ring
  /// shows, and for a shortcut-only surface.
  @override
  bool get wantKeepAlive => _focusNode.hasFocus;

  bool get _canFocus => tapSurfaceTakesFocus(
    disabled: _disabled,
    canRequestFocus: widget.canRequestFocus,
    focusType: widget.focusType,
    onTap: widget.onTap,
    onDoubleTap: widget.onDoubleTap,
    onLongPress: widget.onLongPress,
    onSecondaryTap: widget.onSecondaryTap,
    shortcuts: widget.shortcuts,
  );

  bool get _hasRing =>
      widget.focusType == FocusType.focused ||
      widget.focusType == FocusType.focusedVisible;

  bool get _ringVisible {
    if (_disabled) return false;
    final node = _focusNode;
    final focused = widget.showFocusOnPrimary
        ? node.hasPrimaryFocus
        : node.hasFocus;
    if (!focused) return false;
    return FocusVisibility.instance.showsRing(widget.focusType);
  }

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
    FocusVisibility.instance.addListener(_handleFocusVisibility);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_trackedDisabled == null) _attachAtMount();
    _trackDisabled();
    _trackTrigger();
  }

  /// Follows the tooltip trigger above, which names one surface below it:
  /// the first to ask, in tree order, takes the name and the trigger names no
  /// node of its own; a sibling surface keeps its own label, and a surface
  /// that excludes its semantics asks for nothing.
  void _trackTrigger() {
    final scope = TriggerSemanticsScope.maybeOf(context);
    final claim = widget.excludeFromSemantics ? null : scope?.claim;
    if (claim != _heldClaim) {
      _leaveClaim();
      _heldClaim = claim;
      claim?.addListener(_handleClaimChange);
    }
    _askedScope = scope;
    _trigger = claim != null && claim.take(this) ? scope : null;
  }

  /// Hands the claim back and stops waiting on it.
  void _leaveClaim() {
    _heldClaim
      ?..removeListener(_handleClaimChange)
      ..release(this);
    _heldClaim = null;
  }

  /// Asks again once the holder has left, after the frame, since the
  /// holder's release runs while its siblings may already have built.
  void _handleClaimChange() {
    final claim = _heldClaim;
    if (_trigger != null || claim == null || claim.isHeld) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _trigger != null || _heldClaim != claim) return;
      if (!claim.take(this)) return;
      setState(() => _trigger = _askedScope);
    });
  }

  @override
  void deactivate() {
    // Before the semantics flush, so the trigger names a child that took this
    // surface's place in the same frame; the next activation asks again.
    _leaveClaim();
    _trigger = null;
    super.deactivate();
  }

  /// Seeds `disabled` by InkWell's own rule, which it writes at its mount
  /// right after, so a caller's controller sees no flip during the build.
  /// Here, not in `initState`, since the rule reads the disabled scope.
  void _attachAtMount() {
    if (_disabled || !_hasActivation) {
      _inkStates.update(WidgetState.disabled, true);
    }
    _inkStates.addListener(_handleInkStates);
    _attachStates(swapped: false);
  }

  @override
  void didUpdateWidget(StratumInkWell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Before the focus sync below, which writes to the new controller.
    if (oldWidget.statesController != widget.statesController) {
      _detachStates(oldWidget.statesController ?? _internalStatesController);
      _attachStates(swapped: true);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _handleFocusChange,
      );
      _focusNode.addListener(_handleFocusChange);
      // The old node's focus loss lands after its listener is gone.
      _syncStates();
      updateKeepAlive();
      // A swapped node is not the node the press started on.
      _cancelKeyPress();
    }
    _trackDisabled();
    if (oldWidget.excludeFromSemantics != widget.excludeFromSemantics) {
      _trackTrigger();
    }
  }

  @override
  void dispose() {
    FocusVisibility.instance.removeListener(_handleFocusVisibility);
    _focusNode.removeListener(_handleFocusChange);
    _inkStates.removeListener(_handleInkStates);
    _inkStates.dispose();
    for (final session in _sessions) {
      session.closeTimer?.cancel();
    }
    _internalFocusNode?.dispose();
    _inkFocusNode?.dispose();
    _internalStatesController?.dispose();
    _pointerInside.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    _syncStates();
    updateKeepAlive();
    if (!_acceptsKeyPress) _cancelKeyPress();
    if (_hasRing) setState(() {});
  }

  void _handleFocusVisibility() {
    // A `focused` ring stays, but the keyboard focus it publishes follows.
    if (_hasRing && _focusNode.hasFocus) {
      setState(() {});
    }
  }

  /// Tracks [_disabled]; when it flipped, reports hover after the frame,
  /// since a listener that calls an ancestor's `setState` during a build
  /// fails.
  void _trackDisabled() {
    final disabled = _disabled;
    final flipped = _trackedDisabled != null && _trackedDisabled != disabled;
    _trackedDisabled = disabled;
    if (!_acceptsKeyPress) _cancelKeyPress();
    if (!flipped) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reportHover();
    });
  }

  /// Calls `onHover` when "a pointer over the surface while it is not
  /// disabled" changed since the last call: on enter and exit, and on a
  /// disabled flip under the pointer.
  void _reportHover() {
    final hovered = _pointerInside.value && !(_trackedDisabled ?? false);
    if (hovered == _hoverReported) return;
    _hoverReported = hovered;
    widget.onHover?.call(hovered);
  }

  void _handlePointer({required bool inside}) {
    _pointerInside.value = inside;
    _reportHover();
  }

  void _handleTap() {
    if (widget.focusType == FocusType.focused) _focusNode.requestFocus();
    widget.onTap?.call();
  }

  /// A tap by pointer: the action, then the one a trigger above that takes
  /// its tap in the gesture arena asks for when this surface holds its name,
  /// since this surface wins the press there.
  void _handlePointerTap() {
    final didRun = _runPointerGesture(
      _handleTap,
      sessions: [?_gestureSession],
      isPrimary: true,
      feedback: Feedback.forTap,
    );
    if (didRun) _trigger?.onPointerTap?.call(_lastPointerKind);
  }

  void _handlePointerDoubleTap() => _runPointerGesture(
    widget.onDoubleTap,
    sessions: _doubleTapSessions,
    isPrimary: widget.onTap == null,
  );

  void _handlePointerLongPress() => _runPointerGesture(
    widget.onLongPress,
    sessions: [?_gestureSession],
    isPrimary: widget.onTap == null && widget.onDoubleTap == null,
    feedback: Feedback.forLongPress,
  );

  void _handlePointerSecondaryTap() => _runPointerGesture(
    widget.onSecondaryTap,
    sessions: [?_gestureSession],
    isPrimary:
        widget.onTap == null &&
        widget.onDoubleTap == null &&
        widget.onLongPress == null,
  );

  /// Resolves [sessions], the ones InkWell's gesture ends, runs [action] with
  /// its [feedback], and spends them. An overlapping pointer and key press run
  /// once: a primary [action] skips a spent session, and a run ends the held
  /// key press it overlaps. Returns whether [action] ran.
  bool _runPointerGesture(
    VoidCallback? action, {
    required List<_TouchSession> sessions,
    required bool isPrimary,
    Future<void> Function(BuildContext context)? feedback,
  }) {
    sessions.forEach(_resolveSession);
    if (action == null) return false;
    if (isPrimary && sessions.any((session) => session.isSpent)) return false;
    if (sessions.any((session) => session.overlapsKey)) _cancelKeyPress();
    for (final session in sessions) {
      session.isSpent = true;
    }
    if (widget.enableFeedback) unawaited(feedback?.call(context));
    action();
    return true;
  }

  /// The session with a pointer down, the newest, since a down while one is
  /// down joins it.
  _TouchSession? get _openSession {
    final newest = _sessions.lastOrNull;
    return newest != null && newest.isDown ? newest : null;
  }

  /// The session a one-session gesture or InkWell's `pressed` belongs to: the
  /// one in dispatch, else the open one, else the oldest pending one. A new
  /// session's down resets the tap's pending one, so a late tap comes only
  /// with no session open.
  _TouchSession? get _gestureSession =>
      _dispatchSession ??
      _openSession ??
      _sessions.where((session) => !session.isDown).firstOrNull;

  /// The sessions a double tap resolves: its own, in dispatch, and its first
  /// tap, the newest pending session before it within [kDoubleTapSlop], as
  /// Flutter's double tap ignores a second down out of that reach.
  List<_TouchSession> get _doubleTapSessions {
    final second = _gestureSession;
    if (second == null) return const [];
    final first = _sessions
        .take(_sessions.indexOf(second))
        .where(
          (session) =>
              !session.isDown &&
              (session.firstDown - second.firstDown).distance <= kDoubleTapSlop,
        )
        .lastOrNull;
    return [?first, second];
  }

  void _handlePointerDown(PointerDownEvent event) {
    _lastPointerKind = event.kind;
    if (!_gesturesTrack(event)) return;
    final session =
        _openSession ??
        (_TouchSession(event.position)..overlapsKey = _pressedKey != null);
    if (!_sessions.contains(session)) _sessions.add(session);
    session.pointers.add(event.pointer);
    _dispatch(session);
  }

  /// Whether InkWell's gestures track [event], by its tap recognizer's own
  /// button rule: the primary button while the tap, double tap, or long press
  /// is set, the secondary one while the secondary tap is. A down they skip
  /// resets no pending tap, so it opens no session.
  bool _gesturesTrack(PointerDownEvent event) {
    if (_trackedDisabled ?? false) return false;
    return switch (event.buttons) {
      kPrimaryButton =>
        widget.onTap != null ||
            widget.onDoubleTap != null ||
            widget.onLongPress != null,
      kSecondaryButton => widget.onSecondaryTap != null,
      _ => false,
    };
  }

  void _handlePointerEnd(PointerEvent event) {
    final session = _sessions
        .where((session) => session.pointers.contains(event.pointer))
        .firstOrNull;
    if (session == null) return;
    session.pointers.remove(event.pointer);
    _dispatch(session);
    if (session.isDown) return;
    if (session.isResolved) {
      _sessions.remove(session);
      return;
    }
    // An arena hold on a released pointer, a double tap's own or an
    // ancestor's, ends by kDoubleTapTimeout. This timer starts after the
    // dispatch, after the double tap's timer of equal length, so it fires
    // second.
    scheduleMicrotask(() {
      if (!_sessions.contains(session)) return;
      session.closeTimer = Timer(
        kDoubleTapTimeout,
        () => _resolveSession(session),
      );
    });
  }

  /// Marks [session] in dispatch until the event's gesture route is done.
  void _dispatch(_TouchSession session) {
    _dispatchSession = session;
    scheduleMicrotask(() => _dispatchSession = null);
  }

  /// Ends [session]: no gesture resolves it again, and it leaves the list
  /// once its last pointer is up.
  void _resolveSession(_TouchSession session) {
    session
      ..isResolved = true
      ..closeTimer?.cancel();
    if (!session.isDown) _sessions.remove(session);
  }

  /// Tracks which session InkWell's `pressed` belongs to, then shows it.
  void _handleInkStates() {
    final pressed = _inkStates.value.contains(WidgetState.pressed);
    if (pressed != _inkPressed) {
      _inkPressed = pressed;
      _inkPressOwner = pressed ? _gestureSession : null;
    }
    _syncStates();
  }

  /// Runs a semantic long press, as `_activate` runs a semantic tap.
  void _longPressBySemantics() {
    if (widget.enableFeedback) unawaited(Feedback.forLongPress(context));
    widget.onLongPress?.call();
  }

  /// What a key release or a semantic tap runs while the surface is not
  /// disabled: the tap, else the first set of the double tap, long press, and
  /// secondary tap.
  VoidCallback? get _primaryAction {
    if (_trackedDisabled ?? false) return null;
    if (widget.onTap != null) return _handleTap;
    return widget.onDoubleTap ?? widget.onLongPress ?? widget.onSecondaryTap;
  }

  /// Whether a key press may start or complete: the own node holds primary
  /// focus, the surface is not disabled, and an activation callback exists.
  /// Reads [_trackedDisabled], since key events run outside a build.
  bool get _acceptsKeyPress =>
      _focusNode.hasPrimaryFocus &&
      !(_trackedDisabled ?? false) &&
      _hasActivation;

  /// Presses the surface on an activation key down and runs its action on
  /// the release of the same key. A key the surface does not own passes on.
  KeyEventResult _handleActivationKey(FocusNode node, KeyEvent event) {
    if (event.physicalKey == _pressedKey) return _handlePressedKey(event);
    if (!_activationKeys.contains(event.logicalKey) ||
        _isModifierHeld ||
        !_acceptsKeyPress) {
      return KeyEventResult.ignored;
    }
    if (_pressedKey == null && event is KeyDownEvent && !event.synthesized) {
      _startKeyPress(event.physicalKey);
    }
    return KeyEventResult.handled;
  }

  /// An event of the key that holds the press: repeats change nothing, and
  /// its release completes the press, unless the engine synthesized it.
  KeyEventResult _handlePressedKey(KeyEvent event) {
    if (event is KeyUpEvent) {
      if (event.synthesized || !_acceptsKeyPress) {
        _cancelKeyPress();
      } else {
        _completeKeyPress();
      }
    }
    return KeyEventResult.handled;
  }

  /// Whether Shift, Control, Alt, or Meta is down: a chord, not an
  /// activation key.
  bool get _isModifierHeld {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed;
  }

  /// Starts the key press, which overlaps the open session. Over a session
  /// whose action already ran it starts none: the two are one press.
  void _startKeyPress(PhysicalKeyboardKey key) {
    if (_openSession?.isSpent ?? false) return;
    _pressedKey = key;
    _openSession?.overlapsKey = true;
    _syncStates();
  }

  /// Ends a press that runs nothing, dropping its overlaps. A no-op with no
  /// press.
  void _cancelKeyPress() {
    if (_pressedKey == null) return;
    _pressedKey = null;
    _endKeyOverlaps(spend: false);
    _syncStates();
  }

  /// Ends the press at its key's release and runs the action, spending the
  /// sessions it overlaps.
  void _completeKeyPress() {
    _pressedKey = null;
    _endKeyOverlaps(spend: true);
    _syncStates();
    _activate();
  }

  void _endKeyOverlaps({required bool spend}) {
    for (final session in _sessions) {
      if (spend && session.overlapsKey) session.isSpent = true;
      session.overlapsKey = false;
    }
  }

  /// Runs a semantic tap: the primary action, then the one the trigger above
  /// asks for when this surface holds its name.
  void _activateBySemantics() {
    _activate();
    _trigger?.onTap?.call();
  }

  /// Gives the tap's feedback, then runs the primary action.
  void _activate() {
    final action = _primaryAction;
    if (action == null) return;
    if (widget.enableFeedback) unawaited(Feedback.forTap(context));
    action();
  }

  /// The states the surface shows: InkWell's `disabled` and `hovered`,
  /// `focused` from the surface's own node, and `pressed` while a key press
  /// is down or InkWell presses for a press no key release has spent.
  Set<WidgetState> get _surfaceStates {
    final ink = _inkStates.value;
    final inkPressSpent = _inkPressOwner?.isSpent ?? false;
    return {
      if (ink.contains(WidgetState.disabled)) WidgetState.disabled,
      if (ink.contains(WidgetState.hovered)) WidgetState.hovered,
      if (_focusNode.hasFocus) WidgetState.focused,
      if ((_inkPressed && !inkPressSpent) || _pressedKey != null)
        WidgetState.pressed,
    };
  }

  /// Writes each change of [_surfaceStates] to the states controller and
  /// reports a change of `pressed` as the highlight, after the frame inside
  /// a build, since a listener may call an ancestor's `setState`.
  void _syncStates() {
    final next = _surfaceStates;
    final shown = _shownStates;
    _shownStates = next;
    for (final state in next.difference(shown)) {
      _statesController.update(state, true);
    }
    for (final state in shown.difference(next)) {
      _statesController.update(state, false);
    }
    final pressed = next.contains(WidgetState.pressed);
    if (pressed == shown.contains(WidgetState.pressed)) return;
    _reportHighlight(
      pressed,
      deferred:
          SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks,
    );
  }

  /// Writes [_surfaceStates] to a states controller the surface starts on,
  /// and `disabled` also when absent, as InkWell writes `disabled` to a
  /// controller it is given. A controller [swapped] in also gets `focused`
  /// when absent, since the one it replaces held the surface's focus; at
  /// mount a caller's `focused` stays.
  void _attachStates({required bool swapped}) {
    final next = _surfaceStates;
    _shownStates = next;
    for (final state in {
      ...next,
      WidgetState.disabled,
      if (swapped) WidgetState.focused,
    }) {
      _statesController.update(state, next.contains(state));
    }
  }

  /// Takes the hover, focus, and press the surface shows off [old], a states
  /// controller the caller swapped out.
  void _detachStates(WidgetStatesController? old) {
    for (final state in _shownStates.difference({WidgetState.disabled})) {
      old?.update(state, false);
    }
  }

  /// Calls `onHighlightChanged` with [value] when it differs from the last
  /// report, after the frame when [deferred]. It skips a surface removed by
  /// then. Not gated by `disabled`: the press already ended when the surface
  /// turned disabled.
  void _reportHighlight(bool value, {bool deferred = false}) {
    if (deferred) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reportHighlight(value);
      });
      return;
    }
    if (value == _highlightReported) return;
    _highlightReported = value;
    widget.onHighlightChanged?.call(value);
  }

  /// The key bindings while this widget or a descendant has focus; none
  /// while disabled.
  Map<ShortcutActivator, VoidCallback> get _bindings {
    if (_disabled) return const {};
    final secondary = widget.onSecondaryTap;
    return {
      if (secondary != null)
        for (final key in _contextMenuKeys) key: secondary,
      for (final MapEntry(key: activator, value: callback)
          in widget.shortcuts.entries)
        _guarded(activator): callback,
    };
  }

  /// [activator], skipped inside a text field unless it holds a control,
  /// meta, or alt modifier (text-entry guard).
  static ShortcutActivator _guarded(ShortcutActivator activator) {
    if (_hasCommandModifier(activator)) return activator;
    return _TextEntryGuard(activator);
  }

  static final _commandKeys = <LogicalKeyboardKey>{
    LogicalKeyboardKey.control,
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.meta,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
    LogicalKeyboardKey.alt,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
  };

  static bool _hasCommandModifier(ShortcutActivator activator) {
    return switch (activator) {
      SingleActivator(:final control, :final meta, :final alt) =>
        control || meta || alt,
      CharacterActivator(:final control, :final meta, :final alt) =>
        control || meta || alt,
      LogicalKeySet(:final keys) => keys.any(_commandKeys.contains),
      _ => false,
    };
  }

  String _secondaryTapLabel(BuildContext context) {
    return widget.secondaryTapSemanticsLabel ??
        Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        )?.showMenuTooltip ??
        builtInLabelsOf(context).showMenuLabel;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = StratumTheme.of(context, themeMode: widget.themeMode).color;
    final disabled = _disabled;
    final canFocus = _canFocus;
    final ringVisible = _ringVisible;

    final Widget content = TriggerSemanticsScope.none(
      key: _childKey,
      child: widget.child,
    );
    Widget result = InkWell(
      onTap: disabled || widget.onTap == null ? null : _handlePointerTap,
      onDoubleTap: disabled || widget.onDoubleTap == null
          ? null
          : _handlePointerDoubleTap,
      onLongPress: disabled || widget.onLongPress == null
          ? null
          : _handlePointerLongPress,
      onSecondaryTap: disabled || widget.onSecondaryTap == null
          ? null
          : _handlePointerSecondaryTap,
      mouseCursor: disabled && _hasActivation
          ? SystemMouseCursors.forbidden
          : widget.mouseCursor ?? WidgetStateMouseCursor.adaptiveClickable,
      focusNode: _inkFocusNode ??= _InkFocusNode(() => _focusNode),
      canRequestFocus: false,
      statesController: _inkStates,
      // InkWell plays it before its callback, which an overlap's gate may
      // skip; the surface plays it only when an action runs.
      enableFeedback: false,
      // The Semantics below owns the semantic tap and long press.
      excludeFromSemantics: true,
      splashFactory: NoSplash.splashFactory,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      child: _StateOverlay(
        states: _statesController,
        hoverColor: colors.state.hover,
        pressedColor: colors.state.press,
        enabled: !disabled && !widget.disabledPressAnimation,
        borderRadius: widget.borderRadius,
        child: _InteractionStateReport(
          states: _statesController,
          pointerInside: _pointerInside,
          disabled: disabled,
          focused: ringVisible,
          // Where InkWell's own semantic tap and long press sat; owned here,
          // since InkWell's long press leaves `pressed` set for good.
          child: Semantics(
            onTap:
                widget.excludeFromSemantics || disabled || widget.onTap == null
                ? null
                : _activateBySemantics,
            onLongPress:
                widget.excludeFromSemantics ||
                    disabled ||
                    widget.onLongPress == null
                ? null
                : _longPressBySemantics,
            child: Actions(
              actions: _inertActivation,
              // A `focused` ring shows after a click too, so the last input
              // must be a key: a cut label inside opens on a Tab stop and
              // never on a click.
              child: TooltipHostFocus(
                hasKeyboardFocus: canFocus
                    ? ringVisible && FocusVisibility.instance.value
                    : null,
                // The Material around it sets a default text style anew.
                child: BarSlotScope.resume(
                  context,
                  child: MediaPlateInk.resume(
                    context,
                    child: PressSurface(
                      isPressable: _hasActivation || widget.disabled,
                      child: content,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    result = Material(
      key: _surfaceKey,
      type: MaterialType.transparency,
      child: result,
    );
    // Wraps the ring around the real visual child, ahead of the padding
    // below, so the ring hugs it and not the grown hit box.
    if (_hasRing) {
      result = StratumFocusBorder(
        state: ringVisible ? FullWidgetState.focused : FullWidgetState.normal,
        borderRadius: widget.borderRadius,
        customStyle: focusStyleOver(
          focusStyleOver(
            StratumComponentDefaults.partsOf<StratumInkWellStyle>(
              context,
              StratumInkWell,
            )?.focus,
            MediaRingScope.isOn(context) ? mediaRingStyle : null,
          ),
          widget.customStyle?.focus,
        ),
        child: result,
      );
    }
    if (widget.tapTargetSize != TapTargetSize.shrinkWrap) {
      result = TapTargetPadding(
        minSize: TapTargetSize.currentMinimum,
        hitOnly: widget.tapTargetSize == TapTargetSize.hitOnly,
        child: result,
      );
    }
    // The surface's node sits above InkWell, so a key aimed at it never
    // meets InkWell's activate action. Every NavigationMode follows the
    // one focus rule.
    result = Focus(
      focusNode: _focusNode,
      canRequestFocus: canFocus,
      autofocus: widget.autofocus && canFocus,
      onFocusChange: widget.onFocusChange,
      child: result,
    );
    // Built from onSecondaryTap and shortcuts, not from disabled, so
    // toggling disabled never changes the structure below.
    if (widget.onSecondaryTap != null || widget.shortcuts.isNotEmpty) {
      result = CallbackShortcuts(bindings: _bindings, child: result);
    }
    // Built in every mode, so no callback or disabled toggle changes the
    // structure. It sits above the caller's shortcuts, which see a key first.
    // It adds no semantics, so the surface keeps its one node.
    result = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _handleActivationKey,
      child: result,
    );
    // Built in every mode, so no toggle changes the structure: it tracks the
    // touch sessions for the overlap of a pointer and a key press.
    result = Listener(
      onPointerDown: _handlePointerDown,
      onPointerUp: _handlePointerEnd,
      onPointerCancel: _handlePointerEnd,
      child: result,
    );
    // Always built with its handlers, so toggling onHover or disabled never
    // changes the structure below and the pointer stays tracked while disabled.
    // InkWell's region inside draws the cursor. This one holds it unresolved,
    // so a surface that hides its semantics still tells that it takes a click
    // on a native app, which draws the arrow.
    result = MouseRegion(
      cursor: disabled || widget.onTap == null
          ? MouseCursor.defer
          : widget.mouseCursor ?? WidgetStateMouseCursor.adaptiveClickable,
      onEnter: (_) => _handlePointer(inside: true),
      onExit: (_) => _handlePointer(inside: false),
      child: result,
    );
    // A caller's semantics apply even with excludeFromSemantics, the usual
    // way to replace the gesture semantics with a custom label and actions.
    // Under the surface they merge into its one node; with
    // excludeFromSemantics there is no surface, so they keep their own.
    final properties = widget.semantics;
    final headingLevel = tapSurfaceHeadingLevel(
      isWeb: kIsWeb,
      hasActivation: _hasActivation,
      excludeFromSemantics: widget.excludeFromSemantics,
      semantics: properties,
    );
    // The surface owns every custom action of its one node (the caller's
    // beside its secondary tap, a caller action of an equal key winning),
    // since two configs with custom actions do not merge; with
    // excludeFromSemantics the caller node is the only one.
    final callerActions = properties?.customSemanticsActions;
    final surfaceOwnsActions =
        !widget.excludeFromSemantics && callerActions != null;
    // The surface node carries the trigger's name, in place of the labels
    // that merge up into it; a descendant that forms its own node keeps its
    // label. A surface that excludes its semantics takes no name, so the
    // trigger names it. The caller's own label yields at its source, so the
    // descendant nodes under it stay in the tree; the key names that end it
    // stay after the trigger's name.
    final trigger = _trigger;
    final keyPhrase = ShownShortcutReporter.keyPhraseOf(context);
    final triggerLabel = trigger == null
        ? null
        : keyPhrase == null
        ? trigger.label
        : '${trigger.label}, $keyPhrase';
    if (properties != null) {
      result = tapSurfaceCallerSemantics(
        properties: surfaceOwnsActions
            ? _withoutCustomActions(properties)
            : properties,
        withoutHeading: headingLevel != null,
        underSurface: !widget.excludeFromSemantics,
        dropsLabel: trigger != null,
        dropsTooltip: trigger?.description != null,
        child: result,
      );
    }
    if (!widget.excludeFromSemantics) {
      final hasActivation = _hasActivation;
      final secondary = widget.onSecondaryTap;
      result = _SurfaceSemantics(
        container: true,
        enabled: hasActivation && properties?.enabled == null
            ? !disabled
            : null,
        button: hasActivation && !_setsRole(properties) ? true : null,
        // With `onTap` set, the node below InkWell already carries the tap; a
        // caller's semantic tap wins, since two taps split the node.
        onTap:
            widget.onTap == null &&
                properties?.onTap == null &&
                hasActivation &&
                !disabled
            ? _activateBySemantics
            : null,
        customActions: callerActions == null && (secondary == null || disabled)
            ? null
            : {
                if (secondary != null && !disabled)
                  CustomSemanticsAction(label: _secondaryTapLabel(context)):
                      secondary,
                ...?callerActions,
              },
        // Whether this surface's own node (or a caller's own `enabled` it
        // merges) ever sets the enabled tristate; a pass node above it
        // flags `hidden` only then, else `join`.
        setsEnabledTristate: hasActivation || properties?.enabled != null,
        triggerLabel: triggerLabel,
        triggerDescription: trigger?.description,
        triggerIsExpanded: trigger?.isExpanded,
        child: result,
      );
    }
    // On web the engine checks a heading role before the button role, so a
    // heading node holds the button node.
    if (headingLevel != null) {
      result = Semantics(
        container: true,
        headingLevel: headingLevel,
        child: result,
      );
    }
    return result;
  }
}

/// InkWell's own node, which never holds focus: a directional
/// [NavigationMode] makes InkWell's [Focus] write `canRequestFocus: true`
/// onto it, which would split the surface's one semantics node and let a
/// key reach InkWell's activate action. A request to focus it, as a
/// child's `Focus.of(context).requestFocus()` makes, focuses [surface].
class _InkFocusNode extends FocusNode {
  new(this.surface)
    : super(debugLabel: 'StratumInkWell.ink', canRequestFocus: false);

  /// The surface's own node.
  final FocusNode Function() surface;

  @override
  set canRequestFocus(bool value) => super.canRequestFocus = false;

  @override
  void requestFocus([FocusNode? node]) {
    if (node != null) return super.requestFocus(node);
    surface().requestFocus();
  }
}

/// A touch session on a [StratumInkWell]: every finger from the first down to
/// the last up, one press, until InkWell resolves its gesture.
class _TouchSession {
  new(this.firstDown);

  /// The global position of its first down.
  final Offset firstDown;

  /// The session's pointers now down.
  final Set<int> pointers = {};

  /// Whether a pointer of it was down at the key down or it opened while the
  /// key was held, until that key press ends.
  bool overlapsKey = false;

  /// Whether an action ran for it, by its gesture or by a key press that
  /// overlapped it, so its primary gesture and that key press run nothing.
  bool isSpent = false;

  /// Whether a gesture or the close timer ended it.
  bool isResolved = false;

  /// Resolves it once an arena hold on its last pointer has ended.
  Timer? closeTimer;

  bool get isDown => pointers.isNotEmpty;
}

/// An action that is never enabled, so a shortcut bound to [T] is ignored
/// and its key goes on.
class _NeverEnabledAction<T extends Intent> extends Action<T> {
  @override
  bool isEnabled(T intent, [BuildContext? context]) => false;

  @override
  Object? invoke(T intent) => null;
}

/// [activator], skipped while primary focus is inside an [EditableText],
/// so the key reaches the text field's own shortcuts.
class _TextEntryGuard extends ShortcutActivator {
  const new(this.activator);

  final ShortcutActivator activator;

  @override
  Iterable<LogicalKeyboardKey>? get triggers => activator.triggers;

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) {
    return !primaryFocusInEditableText() && activator.accepts(event, state);
  }

  @override
  String debugDescribeKeys() => activator.debugDescribeKeys();
}

/// [style]'s duration, else [Duration.zero] for a hand-built [AnimationStyle]
/// that sets none (for example [AnimationStyle.noAnimation]).
Duration _durationOf(AnimationStyle style) => style.duration ?? Duration.zero;

/// [style]'s curve, else [Curves.easeInOutSine] for a hand-built
/// [AnimationStyle] that sets none.
Curve _curveOf(AnimationStyle style) => style.curve ?? Curves.easeInOutSine;

/// Whether [properties] sets a field that decides the role by itself: a
/// `button` value, true or false, a field naming another control, or a
/// `role` other than [SemanticsRole.none]. Any other field, such as a
/// label, `header`, `image`, `selected`, or `enabled`, combines with the
/// default button role.
bool _setsRole(SemanticsProperties? properties) =>
    properties != null &&
    (properties.button != null ||
        properties.link != null ||
        properties.textField != null ||
        properties.slider != null ||
        properties.keyboardKey != null ||
        properties.checked != null ||
        properties.mixed != null ||
        properties.toggled != null ||
        (properties.role != null && properties.role != SemanticsRole.none));

/// A copy of [p] that carries every field but `customSemanticsActions`.
///
/// Lets the surface own every custom action of its one node: two configs that
/// both carry custom actions cannot merge into one node
/// (`semantics.dart:6755@3.47.7`), and [SemanticsProperties] has no `copyWith`
/// to clear the field. A field a later Flutter adds is lost unless it is
/// copied here; the guard test in `ink_well_test.dart` counts the
/// constructor's parameters and fails then.
SemanticsProperties _withoutCustomActions(SemanticsProperties p) =>
    SemanticsProperties(
      enabled: p.enabled,
      checked: p.checked,
      mixed: p.mixed,
      expanded: p.expanded,
      selected: p.selected,
      toggled: p.toggled,
      button: p.button,
      link: p.link,
      linkUrl: p.linkUrl,
      header: p.header,
      headingLevel: p.headingLevel,
      textField: p.textField,
      slider: p.slider,
      keyboardKey: p.keyboardKey,
      readOnly: p.readOnly,
      // ignore: deprecated_member_use, the field still exists and must copy
      focusable: p.focusable,
      focused: p.focused,
      accessibilityFocusBlockType: p.accessibilityFocusBlockType,
      inMutuallyExclusiveGroup: p.inMutuallyExclusiveGroup,
      hidden: p.hidden,
      obscured: p.obscured,
      multiline: p.multiline,
      scopesRoute: p.scopesRoute,
      namesRoute: p.namesRoute,
      image: p.image,
      liveRegion: p.liveRegion,
      isRequired: p.isRequired,
      maxValueLength: p.maxValueLength,
      currentValueLength: p.currentValueLength,
      identifier: p.identifier,
      traversalParentIdentifier: p.traversalParentIdentifier,
      traversalChildIdentifier: p.traversalChildIdentifier,
      label: p.label,
      attributedLabel: p.attributedLabel,
      value: p.value,
      attributedValue: p.attributedValue,
      increasedValue: p.increasedValue,
      attributedIncreasedValue: p.attributedIncreasedValue,
      decreasedValue: p.decreasedValue,
      attributedDecreasedValue: p.attributedDecreasedValue,
      hint: p.hint,
      tooltip: p.tooltip,
      attributedHint: p.attributedHint,
      hintOverrides: p.hintOverrides,
      textDirection: p.textDirection,
      sortKey: p.sortKey,
      tagForChildren: p.tagForChildren,
      role: p.role,
      controlsNodes: p.controlsNodes,
      inputType: p.inputType,
      validationResult: p.validationResult,
      hitTestBehavior: p.hitTestBehavior,
      onTap: p.onTap,
      onLongPress: p.onLongPress,
      onScrollLeft: p.onScrollLeft,
      onScrollRight: p.onScrollRight,
      onScrollUp: p.onScrollUp,
      onScrollDown: p.onScrollDown,
      onIncrease: p.onIncrease,
      onDecrease: p.onDecrease,
      onCopy: p.onCopy,
      onCut: p.onCut,
      onPaste: p.onPaste,
      onMoveCursorForwardByCharacter: p.onMoveCursorForwardByCharacter,
      onMoveCursorBackwardByCharacter: p.onMoveCursorBackwardByCharacter,
      onMoveCursorForwardByWord: p.onMoveCursorForwardByWord,
      onMoveCursorBackwardByWord: p.onMoveCursorBackwardByWord,
      onSetSelection: p.onSetSelection,
      onSetText: p.onSetText,
      onDidGainAccessibilityFocus: p.onDidGainAccessibilityFocus,
      onDidLoseAccessibilityFocus: p.onDidLoseAccessibilityFocus,
      onFocus: p.onFocus,
      onDismiss: p.onDismiss,
      onExpand: p.onExpand,
      onCollapse: p.onCollapse,
      minValue: p.minValue,
      maxValue: p.maxValue,
    );

/// A [Semantics.fromProperties] for a caller's node that can drop `header`
/// and `headingLevel` ([withoutHeading]), its label ([dropsLabel]) and
/// tooltip ([dropsTooltip]), and merge into the surface node above it
/// ([underSurface]).
///
/// [SemanticsProperties] has no `copyWith`, so the render object adjusts the
/// configuration after the inherited one copies the fields in; any field a
/// later Flutter adds passes through unchanged.
class _CallerSemantics extends Semantics {
  const new({
    required super.properties,
    required this.withoutHeading,
    required this.underSurface,
    required this.dropsLabel,
    required this.dropsTooltip,
    super.child,
  }) : super.fromProperties();

  /// Whether the node carries neither `header` nor `headingLevel`.
  final bool withoutHeading;

  /// Whether the node merges into the surface node above it, identifier
  /// included, instead of splitting off as its own.
  final bool underSurface;

  /// Whether the node carries no label, since a tooltip trigger names it.
  final bool dropsLabel;

  /// Whether the node carries no tooltip, since a tooltip trigger describes
  /// it.
  final bool dropsTooltip;

  @override
  RenderSemanticsAnnotations createRenderObject(BuildContext context) {
    final renderObject = _RenderCallerSemantics(
      withoutHeading: withoutHeading,
      underSurface: underSurface,
      dropsLabel: dropsLabel,
      dropsTooltip: dropsTooltip,
      container: container,
      explicitChildNodes: explicitChildNodes,
      excludeSemantics: excludeSemantics,
      blockUserActions: blockUserActions,
      properties: properties,
      localeForSubtree: localeForSubtree,
    );
    // Sets the direction by the SDK's own rule, which is private to
    // `Semantics` in `widgets/basic.dart` and so unreachable from here.
    updateRenderObject(context, renderObject);
    return renderObject;
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSemanticsAnnotations renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderCallerSemantics)
      ..withoutHeading = withoutHeading
      ..underSurface = underSurface
      ..dropsLabel = dropsLabel
      ..dropsTooltip = dropsTooltip;
  }
}

/// Adjusts the inherited configuration for [_CallerSemantics]: clears
/// `header` and `headingLevel` only when it set them, so a config that
/// would contribute no node still contributes none.
class _RenderCallerSemantics extends RenderSemanticsAnnotations {
  new({
    required bool withoutHeading,
    required bool underSurface,
    required bool dropsLabel,
    required bool dropsTooltip,
    required super.properties,
    super.container,
    super.explicitChildNodes,
    super.excludeSemantics,
    super.blockUserActions,
    super.localeForSubtree,
  }) : _withoutHeading = withoutHeading,
       _underSurface = underSurface,
       _dropsLabel = dropsLabel,
       _dropsTooltip = dropsTooltip;

  bool _withoutHeading;
  bool _underSurface;
  bool _dropsLabel;
  bool _dropsTooltip;

  set withoutHeading(bool value) {
    if (_withoutHeading == value) return;
    _withoutHeading = value;
    markNeedsSemanticsUpdate();
  }

  set underSurface(bool value) {
    if (_underSurface == value) return;
    _underSurface = value;
    markNeedsSemanticsUpdate();
  }

  set dropsLabel(bool value) {
    if (_dropsLabel == value) return;
    _dropsLabel = value;
    markNeedsSemanticsUpdate();
  }

  set dropsTooltip(bool value) {
    if (_dropsTooltip == value) return;
    _dropsTooltip = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_withoutHeading) {
      if (config.isHeader) config.isHeader = false;
      // Skips the write when the level is already 0, so a config with no
      // level stays unannotated; otherwise it clears the copied level.
      config.headingLevel = 0;
    }
    // `rendering/object.dart:4941@3.47.7` makes a non-null `identifier` a
    // semantic boundary, which would split this node off the surface's
    // container; resetting it to `container` lets the caller's fields,
    // identifier included, merge into the surface's one node.
    if (_underSurface) config.isSemanticBoundary = container;
    // Cleared here, at the source: a config the trigger's merge must copy to
    // clear would leave behind the nodes that form below it.
    if (_dropsLabel && config.label.isNotEmpty) config.label = '';
    if (_dropsTooltip && config.tooltip.isNotEmpty) config.tooltip = '';
  }
}

/// Marks a reorder item's root, so a flagged node below, such as the pass
/// node `StratumDisabled` builds, can seed its [_ItemRootFlag.role] from
/// this marker.
///
/// `_wrapItem` wraps every item in this first, [active] false for a
/// leaving item, which keeps the marker, inactive, so the item keeps its
/// widgets and its `State` across the leave.
class ReorderItemRoot extends StatelessWidget {
  const new({super.key, required this.active, required this.child});

  /// False for a leaving item.
  final bool active;

  /// The item this marks the root of.
  final Widget child;

  /// The node `_wrapWithSemantics` builds around a reorder item, above its
  /// marker: a [Semantics] with [container] and the item's move
  /// [customSemanticsActions] that, while the item's root surface joins
  /// it, also describes that surface's custom actions, the caller's and its
  /// secondary tap, so the two share the one config Flutter merges into.
  /// A leaving item builds it too, with no container and no actions, so
  /// its element stays across the leave.
  static Widget itemNode({
    required bool container,
    Map<CustomSemanticsAction, VoidCallback>? customSemanticsActions,
    required Widget child,
  }) => _ItemNodeSemantics(
    container: container,
    customSemanticsActions: customSemanticsActions,
    child: child,
  );

  @override
  Widget build(BuildContext context) => _ItemRootScope(
    child: _ItemRootMarker(active: active, child: child),
  );
}

/// Tells a flagged widget below, at build, that a [ReorderItemRoot] sits
/// above it, so a widget outside any reorder item never seeds.
class _ItemRootScope extends InheritedWidget {
  const new({required super.child});

  @override
  bool updateShouldNotify(_ItemRootScope oldWidget) => false;
}

/// Whether [context] sits inside a [ReorderItemRoot]; the one inherited
/// lookup a flagged widget pays per build, refreshed by a reparent through
/// `didChangeDependencies`.
bool _insideItemRoot(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_ItemRootScope>() != null;

/// How a flagged node describes its semantics config at a reorder item root.
enum _ItemRootRole {
  /// Outside any reorder item root: describes as [Semantics] does.
  none,

  /// Merges into the item's node: the config is never a semantics
  /// boundary.
  join,

  /// Describes nothing, a pass node above a root surface.
  hidden,
}

/// The role a reorder item root's marker sets on a flagged render object,
/// and the seed-and-mark and describe-bookkeeping sequences every flagged
/// render object shares.
mixin _ItemRootFlag on RenderObject {
  /// The role the last seed set; [describeSemanticsConfiguration] reads
  /// this to decide what it describes.
  _ItemRootRole role = _ItemRootRole.none;

  /// The role the last [describeSemanticsConfiguration] call used; null
  /// before the first.
  _ItemRootRole? describedRole;

  /// Whether a [_ItemRootScope] sat above this object's widget at build.
  bool inItem = false;

  /// Seeds [role] by walking this object's parents to an active marker
  /// through [_RenderItemRoot._seedFrom], and tells the marker found to
  /// flag every node in [passes], which starts as `this` alone for a pass
  /// node, or empty for [surface], so the walk's ancestors land in front
  /// of it, top first. Sets [role] to [_ItemRootRole.none] when the walk
  /// finds no marker.
  void _seedAndMark(
    List<_RenderPassSemantics> passes, {
    _RenderSurfaceSemantics? surface,
  }) {
    final marker = _RenderItemRoot._seedFrom(this, passes);
    if (marker == null) {
      role = _ItemRootRole.none;
      return;
    }
    for (final node in marker._flag(surface: surface, passes: passes)) {
      node.markNeedsSemanticsUpdate();
    }
  }

  /// Records [role] as the answer this description used.
  void _recordDescribedRole() => describedRole = role;

  /// Whether this object described before and its last description no
  /// longer matches what the marker set on it since.
  bool get describedStale => describedRole != null && describedRole != role;
}

/// The widget [ReorderItemRoot] builds: [SingleChildRenderObjectWidget]
/// over [_RenderItemRoot].
class _ItemRootMarker extends SingleChildRenderObjectWidget {
  const new({required this.active, super.child});

  /// [ReorderItemRoot.active] passed through.
  final bool active;

  @override
  _RenderItemRoot createRenderObject(BuildContext context) =>
      _RenderItemRoot(active);

  @override
  void updateRenderObject(BuildContext context, _RenderItemRoot renderObject) {
    renderObject.active = active;
  }
}

/// The render object [ReorderItemRoot] builds: opens no semantics node of
/// its own, and flags every pass node a seed finds below it `join`.
class _RenderItemRoot extends RenderProxyBox {
  new(this._active);

  /// Backs [active].
  bool _active;

  /// Whether the item this marks the root of is live; false lets
  /// [_seedFrom] skip a leaving item.
  bool get active => _active;

  set active(bool value) {
    if (_active == value) return;
    _active = value;
    markNeedsSemanticsUpdate();
    // Runs in build, outside the flush, so a leaving item's node drops the
    // root's actions in its first exit frame, before the item node's
    // own walk could see the inactive marker. Unlinks only from this
    // marker's own item node: [_surface] goes stale while the sliver keeps
    // this item alive off screen and skips its walk, and a [GlobalKey] may
    // have moved that surface into another item's node by then.
    if (!value) {
      final surface = _surface;
      final node = _ownItemNode();
      if (surface != null &&
          node != null &&
          identical(surface._linkedCarrier, node)) {
        surface._unlink();
      }
    }
  }

  /// This marker's own item node: the nearest [_RenderItemNode] above it,
  /// or null when another marker comes first. Reads parents only, so it
  /// is safe in build.
  _RenderItemNode? _ownItemNode() {
    for (var node = parent; node != null; node = node.parent) {
      if (node is _RenderItemNode) return node;
      if (node is _RenderItemRoot) return null;
    }
    return null;
  }

  /// The pass nodes this marker last flagged, top first; `const []`
  /// before any seed registers.
  List<_RenderPassSemantics> _passes = const [];

  /// The surface this marker last flagged `join`; null before any seed
  /// registers one.
  _RenderSurfaceSemantics? _surface;

  /// Flags [surface] `join` and every node in [passes] `hidden` when
  /// [surface] is given and sets the enabled tristate
  /// ([_RenderSurfaceSemantics.setsEnabledTristate]), or `join` otherwise,
  /// so a surface with no activation callback never hides the disabled
  /// state a pass node above it describes; flags every previously
  /// registered pass node or surface that [passes] or [surface] drops
  /// back to `none`, registers both, and returns every attached touched
  /// node whose last description no longer matches.
  Set<_ItemRootFlag> _flag({
    _RenderSurfaceSemantics? surface,
    required List<_RenderPassSemantics> passes,
  }) {
    final kept = passes.toSet();
    final dropped = _passes.where((node) => !kept.contains(node));
    for (final node in dropped) {
      node.role = _ItemRootRole.none;
    }
    final passRole = surface != null && surface.setsEnabledTristate
        ? _ItemRootRole.hidden
        : _ItemRootRole.join;
    for (final node in passes) {
      node.role = passRole;
    }
    final droppedSurface = _surface != surface ? _surface : null;
    droppedSurface?.role = _ItemRootRole.none;
    surface?.role = _ItemRootRole.join;
    _passes = passes;
    _surface = surface;
    return {
      for (final node in <_ItemRootFlag>[
        ...dropped,
        ...passes,
        ?droppedSurface,
        ?surface,
      ])
        if (node.attached && node.describedStale) node,
    };
  }

  /// Walks up from [from]'s parent, keeping `below` as the one child a
  /// chain holds: at a [_RenderItemRoot], returns it when [active], else
  /// null; at a [_RenderSurfaceSemantics], returns null, because the walk
  /// stops at the first surface above [from]; when
  /// [_onlyLinkedChild] is false, returns null; at a [_RenderPassSemantics],
  /// inserts it at the front of [passes], top first; at any other node
  /// that [_opensNode], returns null.
  static _RenderItemRoot? _seedFrom(
    RenderObject from,
    List<_RenderPassSemantics> passes,
  ) {
    var below = from;
    for (var node = from.parent; node != null; node = node.parent) {
      if (node is _RenderItemRoot) return node.active ? node : null;
      if (node is _RenderSurfaceSemantics) return null;
      if (!_onlyLinkedChild(node, below)) return null;
      if (node is _RenderPassSemantics) {
        passes.insert(0, node);
      } else if (_opensNode(node)) {
        return null;
      }
      below = node;
    }
    return null;
  }

  /// Whether a fresh [SemanticsConfiguration] [node] describes is a
  /// semantics boundary or has `explicitChildNodes`.
  static bool _opensNode(RenderObject node) {
    final config = SemanticsConfiguration();
    node.describeSemanticsConfiguration(config);
    return config.isSemanticBoundary || config.explicitChildNodes;
  }

  /// Whether [below] is [parent]'s one linked child; a container links a
  /// child only after attaching it, so mid-insert this is false
  /// (`rendering/object.dart:4515`, `:4522@3.47.7`).
  static bool _onlyLinkedChild(RenderObject parent, RenderObject below) =>
      switch (parent) {
        RenderObjectWithChildMixin(:final child) => identical(child, below),
        ContainerRenderObjectMixin(:final childCount, :final firstChild) =>
          childCount == 1 && identical(firstChild, below),
        _ => false,
      };

  /// Walks down from [child]: at a [_RenderSurfaceSemantics], returns it
  /// with the pass nodes collected on the way down; at a nested
  /// [_RenderItemRoot], stops, so a reorder item's own marker never walks
  /// into a different list's item sitting below it (mirrors
  /// [_seedFrom]'s own stop at any marker); at a [_RenderPassSemantics],
  /// appends it and goes on; at any other object that [_opensNode], stops.
  /// The next object is [_onlySemanticsChild]; null stops the walk too. A
  /// stop short of a surface returns the pass nodes the chain reached, so
  /// they join on their own. Gives nothing while inactive. Runs
  /// only inside the flush.
  ({_RenderSurfaceSemantics? surface, List<_RenderPassSemantics> passes})
  _findRoot() {
    if (!active) return (surface: null, passes: const []);
    final passes = <_RenderPassSemantics>[];
    RenderObject? node = child;
    while (node != null) {
      if (node is _RenderSurfaceSemantics) {
        return (surface: node, passes: passes);
      }
      if (node is _RenderItemRoot) break;
      if (node is _RenderPassSemantics) {
        passes.add(node);
      } else if (_opensNode(node)) {
        break;
      }
      node = _onlySemanticsChild(node);
    }
    return (surface: null, passes: passes);
  }

  /// The only object [node]'s own [RenderObject.visitChildrenForSemantics]
  /// visits, or null when it visits none or more than one. Runs only
  /// inside the flush, [_findRoot]'s one caller.
  static RenderObject? _onlySemanticsChild(RenderObject node) {
    RenderObject? only;
    var count = 0;
    node.visitChildrenForSemantics((child) {
      count += 1;
      only = child;
    });
    return count == 1 ? only : null;
  }

  /// Whether [passes] holds the same nodes, in the same order, as
  /// [_passes]; identity, not `==`, since a pass node carries no value
  /// equality.
  bool _samePasses(List<_RenderPassSemantics> passes) {
    if (passes.length != _passes.length) return false;
    for (var i = 0; i < passes.length; i += 1) {
      if (!identical(passes[i], _passes[i])) return false;
    }
    return true;
  }

  // Re-walks this marker's subtree on every semantics flush: a
  // reparent, a sibling add or remove, or any other change that moves the
  // surface or a pass node without re-running its own attach-time seed.
  // Also re-flags when the found surface or a found pass node's own `role`
  // field no longer matches what `_flag` would newly give it, which, with
  // [_surface] and [_passes] both still matching, means something other
  // than this marker moved it: a run-time flip of the found surface's
  // `setsEnabledTristate` (for example `Interaction.onTap` going from
  // null to set, never moves [_surface] or [_passes]), or a losing item's
  // own re-walk clobbering a role this marker's attach-time seed already
  // set on a surface a [GlobalKey] just moved in. When the answer
  // differs, `_flag` moves the flags and this defers
  // `markNeedsSemanticsUpdate` on each touched, still-attached node to one
  // post-frame callback (`rendering/object.dart:3923@3.47.7`: that call
  // asserts outside the flush).
  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    final found = _findRoot();
    final surface = found.surface;
    final passRole = surface != null && surface.setsEnabledTristate
        ? _ItemRootRole.hidden
        : _ItemRootRole.join;
    final stale =
        (surface != null && surface.role != _ItemRootRole.join) ||
        found.passes.any((node) => node.role != passRole);
    if (surface != _surface || !_samePasses(found.passes) || stale) {
      final flipped = _flag(surface: surface, passes: found.passes);
      if (flipped.isNotEmpty) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          for (final node in flipped) {
            if (node.attached) node.markNeedsSemanticsUpdate();
          }
        });
      }
    }
    super.visitChildrenForSemantics(visitor);
  }
}

/// The `Semantics` layer `StratumDisabled` builds in place of [Semantics]:
/// joins the item's node while a reorder item root's marker flags it
/// `join`, and describes nothing while flagged `hidden`, a pass node
/// above a root surface. Kept out of the barrel.
class ItemRootPassSemantics extends Semantics {
  new({super.key, super.container, super.enabled, super.child});

  @override
  RenderSemanticsAnnotations createRenderObject(BuildContext context) {
    final renderObject = _RenderPassSemantics(
      container: container,
      explicitChildNodes: explicitChildNodes,
      excludeSemantics: excludeSemantics,
      blockUserActions: blockUserActions,
      properties: properties,
      localeForSubtree: localeForSubtree,
    );
    updateRenderObject(context, renderObject);
    return renderObject;
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSemanticsAnnotations renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderPassSemantics).inItem = _insideItemRoot(context);
  }
}

/// The render object [ItemRootPassSemantics] builds: seeds [_ItemRootFlag]
/// at attach, and merges into or hides from the item's node by [role].
class _RenderPassSemantics extends RenderSemanticsAnnotations
    with _ItemRootFlag {
  new({
    required super.properties,
    super.container,
    super.explicitChildNodes,
    super.excludeSemantics,
    super.blockUserActions,
    super.localeForSubtree,
  });

  // Attach describes the config at once
  // (`rendering/object.dart:2507-2509@3.47.7`), before any marker visit
  // exists (the flush re-walk comes later), so seed from the parents
  // already in place.
  @override
  void attach(PipelineOwner owner) {
    if (inItem) _seedAndMark(<_RenderPassSemantics>[this]);
    super.attach(owner);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    _recordDescribedRole();
    if (role == _ItemRootRole.hidden) return;
    super.describeSemanticsConfiguration(config);
    if (role == _ItemRootRole.join) config.isSemanticBoundary = false;
  }
}

/// The `Semantics` layer `_StratumInkWellState.build` builds in place of
/// [Semantics] for its outer node: joins the whole reorder item's node
/// while a marker flags it `join`, so the surface's label, button role,
/// enabled state, tap, and custom actions sit beside the item's move
/// actions on one node.
/// `ContainerLayout(interaction:)` reaches this too, since it builds a
/// [StratumInkWell] (`box_layout.dart:219`).
class _SurfaceSemantics extends Semantics {
  new({
    super.container,
    super.enabled,
    super.button,
    super.onTap,
    this.customActions,
    required this.setsEnabledTristate,
    this.triggerLabel,
    this.triggerDescription,
    this.triggerIsExpanded,
    super.child,
  });

  /// The name a tooltip trigger gives the node: it replaces every label
  /// merged from below, the caller's and the descendants'; null leaves them.
  final String? triggerLabel;

  /// What the tooltip adds to the name: it replaces every tooltip merged from
  /// below; null leaves them.
  final String? triggerDescription;

  /// Whether the tooltip's bubble is open, for a tooltip whose bubble holds
  /// actions; null gives the node no expanded state.
  final bool? triggerIsExpanded;

  /// Every custom action of the surface's node: the caller's own and its
  /// secondary tap. Kept out of [properties], since the item node describes
  /// them in its place while this surface joins it.
  final Map<CustomSemanticsAction, VoidCallback>? customActions;

  /// Whether this surface's own node, or a caller's own `enabled` it
  /// merges, ever sets the enabled tristate.
  final bool setsEnabledTristate;

  @override
  RenderSemanticsAnnotations createRenderObject(BuildContext context) {
    final renderObject = _RenderSurfaceSemantics(
      container: container,
      explicitChildNodes: explicitChildNodes,
      excludeSemantics: excludeSemantics,
      blockUserActions: blockUserActions,
      properties: properties,
      localeForSubtree: localeForSubtree,
      setsEnabledTristate: setsEnabledTristate,
      triggerLabel: triggerLabel,
      triggerDescription: triggerDescription,
      triggerIsExpanded: triggerIsExpanded,
    );
    updateRenderObject(context, renderObject);
    return renderObject;
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSemanticsAnnotations renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderSurfaceSemantics)
      ..inItem = _insideItemRoot(context)
      ..setsEnabledTristate = setsEnabledTristate
      ..customActions = customActions
      ..triggerLabel = triggerLabel
      ..triggerDescription = triggerDescription
      ..triggerIsExpanded = triggerIsExpanded
      ..triggerDirection = triggerLabel == null
          ? null
          : Directionality.maybeOf(context);
  }
}

/// The render object [_SurfaceSemantics] builds: seeds [_ItemRootFlag] at
/// attach as the item's own surface, merges into the item's node while
/// flagged `join`, and leaves its custom actions to that node while
/// linked with it ([carrier]).
class _RenderSurfaceSemantics extends RenderSemanticsAnnotations
    with _ItemRootFlag {
  new({
    required super.properties,
    required this.setsEnabledTristate,
    required String? triggerLabel,
    required String? triggerDescription,
    required bool? triggerIsExpanded,
    super.container,
    super.explicitChildNodes,
    super.excludeSemantics,
    super.blockUserActions,
    super.localeForSubtree,
  }) : _triggerLabel = triggerLabel,
       _triggerDescription = triggerDescription,
       _triggerIsExpanded = triggerIsExpanded;

  String? _triggerLabel;
  String? _triggerDescription;
  bool? _triggerIsExpanded;
  TextDirection? _triggerDirection;

  set triggerLabel(String? value) {
    if (_triggerLabel == value) return;
    _triggerLabel = value;
    markNeedsSemanticsUpdate();
  }

  set triggerDescription(String? value) {
    if (_triggerDescription == value) return;
    _triggerDescription = value;
    markNeedsSemanticsUpdate();
  }

  set triggerIsExpanded(bool? value) {
    if (_triggerIsExpanded == value) return;
    _triggerIsExpanded = value;
    markNeedsSemanticsUpdate();
  }

  set triggerDirection(TextDirection? value) {
    if (_triggerDirection == value) return;
    _triggerDirection = value;
    markNeedsSemanticsUpdate();
  }

  /// [_SurfaceSemantics.setsEnabledTristate], passed through; `_flag`
  /// reads this to decide a pass node's role.
  bool setsEnabledTristate;

  /// [_SurfaceSemantics.customActions], passed through.
  Map<CustomSemanticsAction, VoidCallback>? get customActions => _customActions;
  Map<CustomSemanticsAction, VoidCallback>? _customActions;

  set customActions(Map<CustomSemanticsAction, VoidCallback>? value) {
    if (mapEquals(_customActions, value)) return;
    _customActions = value;
    markNeedsSemanticsUpdate();
    // Outside the flush, so the item node describing them takes the new
    // actions in the same frame.
    _linkedCarrier?.markNeedsSemanticsUpdate();
  }

  /// The item node that last linked this surface; while that node links
  /// this surface back ([_linkedCarrier]), it describes [customActions]
  /// in place of this surface.
  _RenderItemNode? carrier;

  /// [carrier] while it links this surface back, so it describes
  /// [customActions] in place of this surface; else null.
  _RenderItemNode? get _linkedCarrier {
    final node = carrier;
    return node != null && identical(node.joined, this) ? node : null;
  }

  /// Whether [_linkedCarrier] was set at the last
  /// [describeSemanticsConfiguration] call; null before the first.
  bool? _describedCarried;

  @override
  bool get describedStale =>
      super.describedStale ||
      (_describedCarried != null &&
          _describedCarried != (_linkedCarrier != null));

  // Attach describes the config at once
  // (`rendering/object.dart:2507-2509@3.47.7`), before any marker visit
  // exists (the flush re-walk comes later), so seed from the parents
  // already in place; the walk starts with no pass node of its own, since
  // the surface flags itself through `surface:`, not through `passes`.
  @override
  void attach(PipelineOwner owner) {
    if (inItem) _seedAndMark(<_RenderPassSemantics>[], surface: this);
    super.attach(owner);
  }

  // Hands its actions back from the item node at once, so a node that
  // stays never describes a removed surface's actions; a surface a
  // [GlobalKey] moves relinks at its new item node's next flush walk.
  @override
  void detach() {
    super.detach();
    _unlink();
  }

  /// Hands [customActions] back from [_linkedCarrier] and marks both
  /// still-attached sides, so each re-describes in this frame; runs only
  /// outside the flush, from a detach or a marker turning inactive.
  void _unlink() {
    final node = _linkedCarrier;
    carrier = null;
    if (node == null) return;
    node.joined = null;
    if (node.attached) node.markNeedsSemanticsUpdate();
    if (attached) markNeedsSemanticsUpdate();
  }

  /// The hit area a hit-only tap target grows, so the node grows with it.
  @override
  Rect get semanticBounds => hasSize ? grownRectOf(this) : super.semanticBounds;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    _recordDescribedRole();
    final carried = _describedCarried = _linkedCarrier != null;
    if (role == _ItemRootRole.join) config.isSemanticBoundary = false;
    final actions = customActions;
    if (actions != null && !carried) config.customSemanticsActions = actions;
    _describeTrigger(config);
  }

  /// Names the node by the trigger's label, and describes it by the tooltip,
  /// in place of what merges up from below.
  void _describeTrigger(SemanticsConfiguration config) {
    final label = _triggerLabel;
    if (label == null) return;
    describeTriggerName(
      config,
      label: label,
      description: _triggerDescription,
      direction: _triggerDirection,
      isExpanded: _triggerIsExpanded,
    );
  }
}

/// The `Semantics` layer [ReorderItemRoot.itemNode] builds, over
/// [_RenderItemNode].
class _ItemNodeSemantics extends Semantics {
  new({super.container, super.customSemanticsActions, super.child});

  @override
  RenderSemanticsAnnotations createRenderObject(BuildContext context) {
    final renderObject = _RenderItemNode(
      container: container,
      explicitChildNodes: explicitChildNodes,
      excludeSemantics: excludeSemantics,
      blockUserActions: blockUserActions,
      properties: properties,
      localeForSubtree: localeForSubtree,
    );
    updateRenderObject(context, renderObject);
    return renderObject;
  }
}

/// The render object of a reorder item's node: describes the item's
/// moves from its properties and, while it links a root surface
/// ([joined]), that surface's custom actions in the same config, since
/// two configs that both carry custom actions never merge
/// (`semantics/semantics.dart:6755@3.47.7`).
/// It links the surface its own semantics walk exposes ([_exposedRoot]),
/// so the actions sit here exactly when Flutter would expose them on the
/// surface's own config.
class _RenderItemNode extends RenderSemanticsAnnotations {
  new({
    required super.properties,
    super.container,
    super.explicitChildNodes,
    super.excludeSemantics,
    super.blockUserActions,
    super.localeForSubtree,
  });

  /// The root surface whose custom actions this node describes, while
  /// that surface links this node back as its
  /// [_RenderSurfaceSemantics.carrier]; set by [_relink].
  _RenderSurfaceSemantics? joined;

  // Re-decides the link on every semantics flush that rebuilds this node,
  // which any change on the way down to the root surface triggers, since
  // nothing on that way is a node of its own; the walk never runs while no
  // semantics owner exists. A change here lands one frame later, the
  // flags' own window, through one post-frame callback
  // (`rendering/object.dart:3923@3.47.7`: that call asserts outside the
  // flush).
  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    _relink(_exposedRoot());
    super.visitChildrenForSemantics(visitor);
  }

  /// The root surface Flutter's own semantics walk exposes from this node:
  /// reached through exactly one active marker, where each object on the
  /// way visits only that next object for semantics and describes no node
  /// of its own, no `explicitChildNodes`, and no block on user actions;
  /// null when none is. Asks each object through its own
  /// `visitChildrenForSemantics` and a fresh config, so it runs only
  /// inside the flush or once a frame is laid out, never at attach.
  _RenderSurfaceSemantics? _exposedRoot() {
    if (excludeSemantics) return null;
    var marked = false;
    RenderObject? node = child;
    while (node != null) {
      switch (node) {
        case _RenderSurfaceSemantics():
          return marked ? node : null;
        case _RenderItemNode():
          return null;
        case _RenderItemRoot(:final active, :final child):
          if (marked || !active) return null;
          marked = true;
          // Steps past the marker, whose own visit runs its role walk.
          node = child;
          continue;
        case _RenderPassSemantics():
          break;
        default:
          if (_hidesActions(node)) return null;
      }
      node = _RenderItemRoot._onlySemanticsChild(node);
    }
    return null;
  }

  /// Whether a fresh [SemanticsConfiguration] [node] describes would keep
  /// a root's actions off this node: a node of its own, `explicitChildNodes`,
  /// or a block on user actions, whose actions
  /// [SemanticsConfiguration.absorb] drops
  /// (`semantics/semantics.dart:6810@3.47.7`).
  static bool _hidesActions(RenderObject node) {
    final config = SemanticsConfiguration();
    node.describeSemanticsConfiguration(config);
    return config.isSemanticBoundary ||
        config.explicitChildNodes ||
        config.isBlockingUserActions;
  }

  /// Links [surface] in place of [joined], taking it from any other item
  /// node that still links it, and defers `markNeedsSemanticsUpdate` on
  /// every side whose link changed to one post-frame callback.
  void _relink(_RenderSurfaceSemantics? surface) {
    final previous = joined;
    if (identical(previous, surface) &&
        (surface == null || identical(surface.carrier, this))) {
      return;
    }
    final touched = <RenderObject>{this};
    if (previous != null && identical(previous.carrier, this)) {
      previous.carrier = null;
      touched.add(previous);
    }
    joined = surface;
    if (surface != null) {
      final other = surface.carrier;
      if (other != null && identical(other.joined, surface)) {
        other.joined = null;
        touched.add(other);
      }
      surface.carrier = this;
      touched.add(surface);
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      for (final node in touched) {
        if (node.attached) node.markNeedsSemanticsUpdate();
      }
    });
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final surface = joined;
    if (surface == null || !identical(surface.carrier, this)) return;
    final actions = surface.customActions;
    if (actions == null) return;
    config.customSemanticsActions = {
      ...config.customSemanticsActions,
      // A change that hides the root lands here a frame late; the action
      // asks the walk again when it runs, so it never runs then.
      for (final MapEntry(:key, :value) in actions.entries)
        key: () {
          if (identical(_exposedRoot(), surface)) value();
        },
    };
  }
}

/// Paints the hover and press overlay over [child] from [states].
///
/// It listens to [states] itself, below [InkWell]: [InkWell] updates the
/// controller inside its own update, and a listener above it would call
/// `setState` while a descendant builds.
class _StateOverlay extends StatelessWidget {
  const new({
    required this.states,
    required this.hoverColor,
    required this.pressedColor,
    required this.enabled,
    required this.borderRadius,
    required this.child,
  });

  final WidgetStatesController states;
  final Color hoverColor;
  final Color pressedColor;
  final bool enabled;
  final BorderRadiusGeometry? borderRadius;
  final Widget child;

  /// The color to animate to. The idle color is [hoverColor] at alpha 0,
  /// because a tween needs a non-null end and fading the alpha keeps the
  /// hue steady.
  Color _target(Set<WidgetState> value) {
    final idle = hoverColor.withValues(alpha: 0);
    if (!enabled || value.contains(WidgetState.disabled)) return idle;
    if (value.contains(WidgetState.pressed)) return pressedColor;
    if (value.contains(WidgetState.hovered)) return hoverColor;
    return idle;
  }

  @override
  Widget build(BuildContext context) {
    // The theme's fast level, else the package default's.
    final fast =
        (StratumThemeApplication.maybeOf(context)?.animation ??
                StratumAnimation.packageDefault)
            .fast;
    // No duration is exempt from reduced motion; the curve stays, since a
    // zero-duration tween never samples it.
    final duration = context.reducesMotion ? Duration.zero : _durationOf(fast);
    final modalShape = ModalShapeScope.maybeOf(context);
    final Widget overlay = ListenableBuilder(
      listenable: states,
      builder: (context, child) => TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: _target(states.value)),
        duration: duration,
        curve: _curveOf(fast),
        builder: (context, color, child) {
          // Alpha 0 becomes no color, so an idle surface paints nothing.
          final decoration = BoxDecoration(
            color: color == null || color.a == 0 ? null : color,
            borderRadius: borderRadius,
          );
          return modalShape == null
              ? DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: decoration,
                  child: child,
                )
              : BentDecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: decoration,
                  child: child,
                );
        },
        child: child,
      ),
      child: child,
    );
    // Inside a modal layout the overlay measures its own box, so it bends
    // as the fill under it does, even with no box layout around it.
    if (modalShape == null) return overlay;
    return BentRadius(scope: modalShape, child: overlay);
  }
}

/// Reports the surface's [InteractionState] to the content below
/// [InkWell].
///
/// It listens to [states] below [InkWell], as [_StateOverlay] does, since
/// [InkWell] updates the controller inside its own update.
class _InteractionStateReport extends StatelessWidget {
  const new({
    required this.states,
    required this.pointerInside,
    required this.disabled,
    required this.focused,
    required this.child,
  });

  final WidgetStatesController states;
  final ValueListenable<bool> pointerInside;
  final bool disabled;
  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: pointerInside,
    builder: (context, child) => ListenableBuilder(
      listenable: states,
      builder: (context, child) {
        final value = states.value;
        return _InteractionStateScope(
          state: InteractionState(
            hovered:
                !disabled &&
                (pointerInside.value || value.contains(WidgetState.hovered)),
            pressed: !disabled && value.contains(WidgetState.pressed),
            focused: focused,
            disabled: disabled,
          ),
          child: child!,
        );
      },
      child: child,
    ),
    child: child,
  );
}

/// Holds the [InteractionState] [tapSurfaceStateOf] reads; notifies its
/// readers only when a value changes.
class _InteractionStateScope extends InheritedWidget {
  const new({required this.state, required super.child});

  final InteractionState state;

  @override
  bool updateShouldNotify(_InteractionStateScope oldWidget) =>
      state != oldWidget.state;
}
