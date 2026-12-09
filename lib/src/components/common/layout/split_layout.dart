import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show BoxHitTestResult, RenderPointerListener;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/side_divider.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_step_buttons.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/side_divider/stratum_side_divider_handle.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_pane.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_setting/widget_setting_key.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/setting_binding.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:multi_split_view/multi_split_view.dart'
    show
        Area,
        MultiSplitView,
        MultiSplitViewController,
        MultiSplitViewTheme,
        MultiSplitViewThemeData;

/// Two sizes closer than this, in logical pixels, count as equal.
const double _tolerance = 1e-6;

/// The settings namespace and the value name a split remembers its
/// fractions under.
const String _settingNamespace = 'stratum.split_layout';
const String _fractionsName = 'fractions';

/// One arrow-key or slider step of a divider, in logical pixels.
const double _step = 16;

/// One arrow-key step of a divider with Shift held, in logical pixels.
const double _largeStep = 64;

/// One shown pane as the layout engine holds it: its index in
/// [SplitLayout.panes], its size along the axis, and its limits, all in
/// logical pixels.
typedef _PaneArea = ({int pane, double size, double? min, double? max});

/// The start pane's new size after a step of [delta] logical pixels toward
/// the end side, clamped so both panes stay inside their limits.
///
/// The two panes keep their sum, so the end pane's new size is
/// `start + end` minus the result. A null limit does not bind; when the
/// limits leave no room, the start pane takes the lower bound.
///
/// Not exported: `layout.dart` hides it, and its test imports this file by
/// path.
double splitStep({
  required double start,
  required double end,
  required double delta,
  double? startMin,
  double? startMax,
  double? endMin,
  double? endMax,
}) {
  final total = start + end;
  final lower = math.max(startMin ?? 0, total - (endMax ?? total));
  final upper = math.min(startMax ?? total, total - (endMin ?? 0));
  return (start + delta).clamp(lower, math.max(lower, upper));
}

/// Paints a [SplitLayout] divider over its seam for [state].
///
/// The widget fills the divider's hit area, the platform's minimum target size
/// across it (the painted width when that is wider) and the
/// split's full length along it, centered on the seam, the middle of the strip
/// [SplitLayout.dividerThickness] leaves between the panes; it takes no
/// pointer and adds no semantics, since the split owns the drag, the keys, the
/// focus ring, and the slider node. The focus ring hugs the divider's width,
/// [SplitLayout.dividerPaintedThickness] else [SplitLayout.dividerThickness],
/// when it has one, else the whole hit area.
typedef SplitDividerBuilder = Widget Function(
  BuildContext context,
  SplitDividerState state,
);

/// The panes' chosen fractions of a [SplitLayout], the EndUser's last
/// settled move or the app's own value, which the app keeps and passes
/// back to restore them.
///
/// [fractions] holds one entry per pane of [SplitLayout.panes], a null
/// pane's entry included; a null entry means the pane has no chosen
/// fraction yet, and the whole list is null until the EndUser or the app
/// picks one. The shown panes without an entry open at their own size or
/// flex, and the shown panes with one share the rest in proportion to
/// their entries, each within its limits; an entry of 0 keeps its pane
/// collapsed. A move stores only the two panes beside the moved divider,
/// so every other entry, a hidden pane's or one a narrow window clamps,
/// stays as chosen. A list whose length differs from the panes' applies to
/// none. A kept value is data, not misuse: an entry that is not a finite
/// number of at least 0, such as NaN or infinity read back from storage,
/// reads as null in every build.
///
/// It notifies only when a resize settles: a drag's end, one arrow-key, Home,
/// or End step, a slider action, a double tap on a divider, or a set from
/// code that changes [fractions];
/// never per drag frame and never when a narrower window clamps only the drawn
/// sizes. A [SplitLayout] given none makes its own, as a
/// [ScrollController], and disposes only that one.
class SplitLayoutController extends ChangeNotifier {
  /// Starts with [fractions], such as ones the app kept, to restore them.
  new({List<double?>? fractions}) : _fractions = _held(fractions);

  List<double?>? _fractions;

  /// Each pane's chosen fraction of the split, by its index in
  /// [SplitLayout.panes]; null when none is chosen.
  List<double?>? get fractions => _fractions;

  set fractions(List<double?>? value) {
    final held = _held(value);
    if (listEquals(held, _fractions)) return;
    _fractions = held;
    notifyListeners();
  }

  /// Sets [fractions] as the setter does, without a notify, so a split can
  /// seed it inside the build phase.
  @internal
  void restore(List<double?>? fractions) => _fractions = _held(fractions);

  /// An unmodifiable copy of [value], each entry that is not a finite
  /// number of at least 0 read as null.
  static List<double?>? _held(List<double?>? value) =>
      value == null ? null : List.unmodifiable(value.map(_usableFraction));
}

/// Lays out its [panes] side by side along [axis], with a divider the
/// EndUser drags between each two neighbors.
///
/// A null pane does not show, and the shown panes fill the split. Under
/// [TextDirection.rtl] a horizontal split mirrors, so the first pane sits
/// on the right. The divider takes [dividerThickness] of layout space, none
/// by default so neighbors stay flush. A horizontal split with no
/// [dividerBuilder] paints [StratumSideDivider] with its divider handle,
/// centered on the seam; a vertical one paints nothing, and an empty builder
/// paints nothing on either. Whether or
/// not one paints, the divider's hit area spans the platform's minimum target
/// size ([TapTargetSize.minimumFor]: 24 logical pixels on macOS, Windows, and
/// Linux, 44 on iOS, 48 on Android, and 24 on the web), or the painted width
/// ([dividerThickness] or [dividerPaintedThickness]) when that is wider,
/// centered on the seam, shows a
/// resize cursor on hover, and takes a drag along the axis, while a tap, a
/// scroll, or a drag across the axis that starts there still reaches the
/// pane under it; a tap on it that no pane control takes shows two step
/// buttons across the seam, pointing by screen direction, that hide when the
/// divider loses focus, on a tap outside them, when a drag starts, and when
/// [resizable] turns off, and a double tap on it or on a step button returns
/// its primary pane to its own size. A tap handler above the split does not
/// get a divider tap, but a double-tap or long-press handler above it still
/// takes those gestures, so under one a divider double tap does not reset.
/// The divider is a Tab stop after every Tab stop of the pane before it,
/// shows the focus ring, steps 16 px by
/// the arrow keys along the axis by screen direction, 64 px with Shift held,
/// and goes to the start pane's minimum and maximum by Home and End; and it
/// reads as a slider valued by the start pane's share of the split, with
/// increase and decrease actions that step it. The step buttons add no Tab
/// stop and no slider node. With [resizable] false no divider takes a drag, a
/// tap, or focus or adds a slider node, while [dividerBuilder] still paints.
///
/// The split needs a bounded extent along [axis]. It builds on
/// `MultiSplitView` of `multi_split_view` for its layout and its pane
/// limits, and draws its own translucent hit layer over the seams.
class SplitLayout extends StatefulWidget {
  const new({
    super.key,
    required this.panes,
    this.axis = Axis.horizontal,
    this.resizable = true,
    this.controller,
    this.dividerLabel,
    this.dividerBuilder,
    this.dividerThickness = 0,
    this.dividerPaintedThickness,
    this.setting,
    @internal this.endPrimary = false,
    @internal this.onReset,
    this.customStyle,
  }) : assert(
         dividerThickness >= 0 && dividerThickness < double.infinity,
         'SplitLayout.dividerThickness must be finite and at least 0.',
       ),
       assert(
         dividerPaintedThickness == null ||
             (dividerPaintedThickness >= 0 &&
                 dividerPaintedThickness < double.infinity),
         'SplitLayout.dividerPaintedThickness must be finite and at least 0.',
       ),
       assert(
         dividerLabel != '',
         'SplitLayout.dividerLabel must not be empty; pass null for the '
         'built-in divider label.',
       );

  /// The panes from the start side; a null pane does not show.
  final List<SplitPane?> panes;

  /// The axis the panes line up along.
  final Axis axis;

  /// Whether the dividers take a drag.
  final bool resizable;

  /// Holds the panes' chosen fractions; null makes one of the split's own.
  final SplitLayoutController? controller;

  /// The screen-reader label of every divider; null reads Stratum's
  /// built-in divider label in the locale's language. An empty label
  /// asserts in debug builds.
  final String? dividerLabel;

  /// Paints each divider over its seam; null paints the side divider on a
  /// horizontal split and nothing on a vertical one.
  final SplitDividerBuilder? dividerBuilder;

  /// The layout space, in logical pixels, each divider takes between its
  /// two panes; finite, at least 0. With a builder of your own, the keyboard
  /// focus ring hugs this strip when it is above 0, while the hit area spans
  /// the platform's minimum target size, unless [dividerPaintedThickness]
  /// says otherwise. The default side divider's ring is
  /// [StratumSideDivider.thickness] wide, or this strip when that is wider.
  final double dividerThickness;

  /// The width, in logical pixels, of the divider the builder paints, centered
  /// on the seam, taking no layout space of its own; null takes
  /// [dividerThickness], or the side divider's width for the default painter
  /// when that is wider. Above 0, the hit area spans the platform's minimum
  /// target size, or this width when that is wider, and the focus ring hugs
  /// this width.
  final double? dividerPaintedThickness;

  /// This split's own style: its `focus` field restyles the focus ring of
  /// every divider of this split, level 3, over the app-wide
  /// `SplitLayoutStyle` under `SplitLayout` in `componentPartDefaults`,
  /// level 2; every field of it takes effect.
  final SplitLayoutStyle? customStyle;

  /// The settings key the split remembers its fractions under, in the
  /// `StratumWidgetSettings` above; null remembers nothing.
  ///
  /// - A stored list wins over [controller]'s, and each settled move saves.
  /// - The restore at the first build notifies no listener of [controller]:
  ///   read the controller after the first frame.
  /// - A later store change moves the panes through [controller], which
  ///   notifies.
  final WidgetSettingKey? setting;

  /// Whether each divider speaks for the pane after it, the WAI-ARIA window
  /// splitter's primary pane, as `PageLayout`'s `right` divider does for its
  /// side pane: End then takes that pane to its maximum
  /// and Home to its minimum, and the slider reads its share and widens it by
  /// increase. False keeps all of this on the pane before the divider. The
  /// arrow keys move by screen direction either way. Kept
  /// inside the package.
  @internal
  final bool endPrimary;

  /// Hears a double tap that returns a divider's primary pane to its default
  /// size, for a host that keeps that pane's size itself, as `PageLayout`'s
  /// side panes do. Kept inside the package.
  @internal
  final VoidCallback? onReset;

  @override
  State<SplitLayout> createState() => _SplitLayoutState();
}

class _SplitLayoutState extends State<SplitLayout> {
  /// The layout engine, holding one area per shown pane in screen order.
  final _engine = MultiSplitViewController();

  /// The areas last handed to [_engine], in screen order: a rebuild that
  /// resolves the same areas leaves the engine, and a drag in progress on
  /// it, alone.
  List<_PaneArea>? _pushed;

  /// The split's extent along its axis at the last layout, less the
  /// dividers' own: the room the panes share.
  double _space = 0;

  /// Whether the engine holds the panes in reverse, as of the last build:
  /// a horizontal split under [TextDirection.rtl].
  bool _mirrored = false;

  /// One focus node per divider, from the start side.
  final _dividerNodes = <FocusNode>[];

  /// The divider whose step buttons show, from the start side; null when
  /// none do.
  int? _stepsFor;

  /// The dividers whose step buttons showed since the shown panes last
  /// changed. Only these hold step callbacks, so a button that fades out
  /// keeps its look and no other divider pays for them.
  final _stepsShown = <int>{};

  /// The seam tap a second press may close into a double tap; null when no
  /// tap waits.
  _SeamTap? _lastTap;

  /// The press on a seam's hit area that may still lift as a tap; null when
  /// none does.
  _SeamPress? _seamPress;

  /// The seam nearest the down that the hit path delivers, as the seams
  /// under it report it, and how far across from that seam it came down.
  int? _hitDivider;
  double _hitDistance = double.infinity;

  /// The divider pressed by a press that only the seam can take, with no
  /// pane gesture handler under it, while it may still be a tap or a drag;
  /// its seam shows the dragging look.
  final _pressedSeam = ValueNotifier<int?>(null);

  /// The pane layer, which a press is hit-tested against alone.
  final GlobalKey _panesKey = GlobalKey();

  /// Whether the press under way on a step button went down in time to
  /// close the double tap [_lastTap] opened.
  bool _pressCloses = false;

  /// Where the press on a step button went down, null unless a primary press
  /// rests on one.
  Offset? _buttonDown;

  /// Whether the last button tap closed a double tap, so the button's own
  /// tap, which fires right after, takes no step.
  bool _resetTapped = false;

  /// The controller the split made, while the app passes none.
  SplitLayoutController? _ownController;

  /// Counts the area sets the split hands the engine from its own layout:
  /// a new pane set, window size, or chosen fraction. A running drag
  /// started under an older count restarts from the new sizes.
  int _generation = 0;

  /// The traversal policy above the split, and the ordered one built over
  /// it that puts each pane before its divider and the next pane.
  FocusTraversalPolicy? _outerPolicy;
  OrderedTraversalPolicy? _orderPolicy;

  /// Each pane's own traversal policy when none sits above the split.
  final _readingOrder = ReadingOrderTraversalPolicy();

  /// Remembers the fractions under [SplitLayout.setting].
  late final _binding = WidgetSettingBinding(
    namespace: _settingNamespace,
    names: const [_fractionsName],
    onStored: _onStored,
  );

  /// The controller's fractions when the split first met it, before any
  /// restore; null for the split's own controller.
  List<double?>? _appDefault;

  /// The controller's fractions as the split last saw them; a settled
  /// change saves only a list that differs.
  List<double?>? _seen;

  SplitLayoutController get _controller =>
      widget.controller ?? (_ownController ??= SplitLayoutController());

  bool get _horizontal => widget.axis == Axis.horizontal;

  /// The sign of a move toward the end side that widens each divider's
  /// primary pane: 1 for the pane before it, -1 under
  /// [SplitLayout.endPrimary].
  double get _widen => widget.endPrimary ? -1 : 1;

  /// The builder that paints each divider: the app's, else the side divider
  /// on a horizontal split, else none.
  SplitDividerBuilder? get _builder =>
      widget.dividerBuilder ?? (_horizontal ? _sideDivider : null);

  /// The width of the painted divider, which the focus ring hugs: for the
  /// default painter, the side divider's width unless
  /// [SplitLayout.dividerThickness] is wider.
  double get _paintedThickness =>
      widget.dividerPaintedThickness ??
      (widget.dividerBuilder == null && _horizontal
          ? math.max(widget.dividerThickness, StratumSideDivider.thickness)
          : widget.dividerThickness);

  /// The size of the hit area across the seam: the platform's minimum target
  /// size, or the painted width when that is wider.
  double get _hitExtent {
    // Touch platforms need 44 (iOS) or 48 (Android); pointer ones need 24.
    final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
    return math.max(
      _horizontal ? minimum.width : minimum.height,
      _paintedThickness,
    );
  }

  @override
  void initState() {
    super.initState();
    _appDefault = widget.controller?.fractions;
    _controller.addListener(_onChosen);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restore(_binding.attach(context, widget.setting));
  }

  @override
  void didUpdateWidget(SplitLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    final swapped = widget.controller != oldWidget.controller;
    if (swapped) _swapController(oldWidget);
    // A swapped-in controller takes the stored list as at a first build.
    final stored = _binding.rekey(widget.setting);
    _restore(stored ?? (swapped ? _binding.stored() : null));
    // Resizing off hides the buttons, and a changed set of shown panes
    // renumbers the dividers, so a kept index would name another seam.
    if (!widget.resizable ||
        !listEquals(_shownPanes(widget.panes), _shownPanes(oldWidget.panes))) {
      _stepsFor = null;
      _stepsShown.clear();
      _forgetTap();
      _dropSeamPress();
      _buttonDown = null;
      _pressCloses = false;
    }
  }

  @override
  void dispose() {
    _lastTap?.cancel();
    _dropSeamPress();
    _pressedSeam.dispose();
    _buttonDown = null;
    _pressCloses = false;
    _binding.dispose();
    _controller.removeListener(_onChosen);
    _ownController?.dispose();
    _engine.dispose();
    for (final node in _dividerNodes) {
      node
        ..removeListener(_onDividerFocus)
        ..dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final panes = widget.panes;
    final mirrored = _mirrored =
        _horizontal && Directionality.of(context) == TextDirection.rtl;
    final hit = _hitExtent;
    final label = widget.dividerLabel ?? builtInLabelsOf(context).dividerLabel;
    final outer = FocusTraversalGroup.maybeOf(context);
    if (_orderPolicy == null || outer != _outerPolicy) {
      _outerPolicy = outer;
      _orderPolicy = OrderedTraversalPolicy(secondary: outer);
    }
    final panePolicy = outer ?? _readingOrder;
    return FocusTraversalGroup(
      policy: _orderPolicy,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final space = _horizontal
              ? constraints.maxWidth
              : constraints.maxHeight;
          assert(
            space.isFinite,
            'SplitLayout needs a bounded extent along its axis.',
          );
          final paneSpace = math.max(0.0, space - _dividerSpace(panes));
          _space = paneSpace;
          final target = _resolve(panes, _controller.fractions, paneSpace);
          _sync(mirrored ? target.reversed.toList() : target);
          // Translucent: a seam's hit area takes no hit of its own, so a
          // press on it would not reach a listener that defers to its child.
          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _onSplitDown,
            onPointerMove: _onSplitMove,
            onPointerUp: _onSplitUp,
            onPointerCancel: _onSplitCancel,
            child: _layers(panes, panePolicy, hit: hit, label: label),
          );
        },
      ),
    );
  }

  /// The panes under the hit layer of seams and step buttons.
  Widget _layers(
    List<SplitPane?> panes,
    FocusTraversalPolicy panePolicy, {
    required double hit,
    required String label,
  }) {
    return StackLayout(
      clipBehavior: Clip.none,
      children: [
        MultiSplitViewTheme(
          data: MultiSplitViewThemeData(
            dividerThickness: widget.dividerThickness,
          ),
          child: MultiSplitView(
            key: _panesKey,
            axis: widget.axis,
            controller: _engine,
            resizable: false,
            areaClipBehavior: Clip.none,
            builder: (context, area) {
              final pane = area.id as int;
              // Each pane is one Tab unit: Tab finishes it before the
              // divider and the next pane.
              return FocusTraversalOrder(
                order: NumericFocusOrder(pane.toDouble()),
                child: FocusTraversalGroup(
                  policy: panePolicy,
                  child: panes[pane]?.child ?? const SizedBox.shrink(),
                ),
              );
            },
            dividerBuilder: (axis, index, resizable, dragging, _, _) =>
                const SizedBox.shrink(),
          ),
        ),
        Positioned.fill(
          child: ListenableBuilder(
            listenable: _engine,
            builder: (context, _) => _seams(hit: hit, label: label),
          ),
        ),
      ],
    );
  }

  /// The layout space the dividers between [panes]' shown ones take.
  double _dividerSpace(List<SplitPane?> panes) {
    final shown = panes.where((pane) => pane != null).length;
    return widget.dividerThickness * math.max(0, shown - 1);
  }

  /// Moves the listener from [oldWidget]'s controller to the current one
  /// and keeps the new one's fractions as the app default.
  void _swapController(SplitLayout oldWidget) {
    final old = oldWidget.controller ?? _ownController;
    old?.removeListener(_onChosen);
    if (widget.controller != null) {
      _ownController?.dispose();
      _ownController = null;
    } else {
      // The split's own controller starts where the app's left the panes.
      _ownController = SplitLayoutController(fractions: old?.fractions);
    }
    _appDefault = widget.controller?.fractions;
    _controller.addListener(_onChosen);
  }

  /// Seeds the controller with [stored]'s fractions without a notify, as
  /// the build phase needs; none leaves the controller as it is.
  void _restore(Map<String, Object?>? stored) {
    final fractions = _decodeFractions(
      stored?[_fractionsName],
      widget.panes.length,
    );
    if (fractions != null) _controller.restore(fractions);
    _seen = _controller.fractions;
  }

  /// Lays the panes out again for the controller's new fractions, and
  /// saves them when they differ from the last list the split saw.
  void _onChosen() {
    setState(() {});
    final fractions = _controller.fractions;
    if (listEquals(fractions, _seen)) return;
    _seen = fractions;
    _binding.save(_fractionsName, _encodeFractions(fractions));
  }

  /// Moves the panes to a store change's fractions through the controller,
  /// which notifies, else back to the app default.
  void _onStored(Map<String, Object?> stored) {
    _controller.fractions =
        _decodeFractions(stored[_fractionsName], widget.panes.length) ??
        _appDefault;
  }

  /// Hands the two panes beside divider [divider] to the controller once a
  /// move settles: their entries split the sum they held in the ratio of
  /// their drawn sizes, and every other entry stays as chosen.
  ///
  /// A pair with no prior sum takes the drawn sizes at the scale of the
  /// other chosen panes, so those keep their place.
  void _settle(int divider) {
    final areas = _startAreas();
    final drawn = _drawn();
    final total = drawn.fold(0.0, (sum, size) => sum + size);
    final pair = drawn[divider] + drawn[divider + 1];
    if (total <= 0 || pair <= 0) return;
    final panes = widget.panes;
    final kept = _usableFractions(_controller.fractions, panes.length);
    final next = <double?>[for (var i = 0; i < panes.length; i++) kept?[i]];
    final start = areas[divider].pane;
    final end = areas[divider + 1].pane;
    final held = (next[start] ?? 0) + (next[end] ?? 0);
    if (next[start] != null && next[end] != null && held > 0) {
      next[start] = held * drawn[divider] / pair;
      next[end] = held * drawn[divider + 1] / pair;
    } else {
      var weights = 0.0;
      var shares = 0.0;
      for (var k = 0; k < areas.length; k++) {
        final entry = next[areas[k].pane];
        if (k == divider || k == divider + 1 || entry == null) continue;
        weights += entry;
        shares += drawn[k] / total;
      }
      final scale = shares > 0 ? weights / shares : 1.0;
      next[start] = scale * drawn[divider] / total;
      next[end] = scale * drawn[divider + 1] / total;
    }
    _controller.fractions = next;
  }

  /// Divider [index]'s focus node, made on first use.
  FocusNode _dividerNode(int index) {
    while (_dividerNodes.length <= index) {
      _dividerNodes.add(
        FocusNode(debugLabel: 'SplitLayout divider ${_dividerNodes.length}')
          ..addListener(_onDividerFocus),
      );
    }
    return _dividerNodes[index];
  }

  /// The tap-region group of divider [divider]'s hit area and step buttons,
  /// so a tap on either counts as inside the other.
  Object _stepGroup(int divider) => _dividerNode(divider);

  /// Shows divider [divider]'s step buttons, and none other's.
  void _showSteps(int divider) {
    if (_stepsFor == divider) return;
    setState(() {
      _stepsShown.add(divider);
      _stepsFor = divider;
    });
  }

  /// Hides the step buttons that show; they fade out.
  void _hideSteps() {
    if (_stepsFor == null) return;
    setState(() => _stepsFor = null);
  }

  /// Hides the step buttons once the divider they belong to lost focus.
  void _onDividerFocus() {
    final shown = _stepsFor;
    if (shown != null && !_dividerNode(shown).hasFocus) _hideSteps();
  }

  /// Hides divider [divider]'s step buttons after a tap outside it and them.
  void _onTapOutside(int divider) {
    if (_stepsFor == divider) _hideSteps();
  }

  /// Notes that a primary press came down on divider [divider]'s hit area,
  /// [distance] across from its seam; where two hit areas overlap, the
  /// nearer seam takes the press.
  void _onSeamHit(int divider, double distance) {
    if (distance >= _hitDistance) return;
    _hitDivider = divider;
    _hitDistance = distance;
  }

  /// Follows a press that came down on a seam's hit area as a possible tap,
  /// one per press for the whole split.
  ///
  /// The split joins the press's gesture arena with a member that wants no
  /// gesture. Flutter delivers the down here after every recognizer under
  /// the split joined and before any ancestor's does, so a pane control
  /// that takes the tap wins ahead of the member, and the member wins the
  /// lift's sweep over a tap handler above the split, as a control under
  /// that handler does.
  void _onSplitDown(PointerDownEvent event) {
    final divider = _hitDivider;
    _hitDivider = null;
    _hitDistance = double.infinity;
    if (divider == null) return;
    final press = _seamPress = _SeamPress(
      pointer: event.pointer,
      divider: divider,
      origin: event.position,
      closes: _lastTap?.isClosedBy(divider, event.position) ?? false,
      focus: FocusManager.instance.primaryFocus,
    );
    press.entry = GestureBinding.instance.gestureArena.add(
      event.pointer,
      _ArenaWitness((claimed) => _onSettled(press, claimed: claimed)),
    );
    if (!_paneHandlesPress(event.position)) _pressedSeam.value = divider;
  }

  /// Whether a pane puts a gesture handler under [position]: a pointer
  /// listener that hears the down, as every gesture detector builds. A
  /// press there may be the pane's, so it shows no dragging look until a
  /// drag takes it.
  bool _paneHandlesPress(Offset position) {
    final panes = _panesKey.currentContext?.findRenderObject();
    if (panes is! RenderBox) return false;
    final result = BoxHitTestResult();
    panes.hitTest(result, position: panes.globalToLocal(position));
    return result.path.any(
      (entry) => switch (entry.target) {
        RenderPointerListener(:final onPointerDown) => onPointerDown != null,
        _ => false,
      },
    );
  }

  /// Drops the tap once the pointer strays, even if it comes back.
  void _onSplitMove(PointerMoveEvent event) {
    final press = _seamPress;
    if (press == null || press.pointer != event.pointer) return;
    if (_strays(press, event)) _dropSeamPress();
  }

  /// Reports a tap when the press lifts without having strayed.
  void _onSplitUp(PointerUpEvent event) {
    final press = _seamPress;
    if (press == null || press.pointer != event.pointer) return;
    if (_strays(press, event)) return _dropSeamPress();
    _pressedSeam.value = null;
    press.lifted = true;
    _report(press);
  }

  void _onSplitCancel(PointerCancelEvent event) {
    if (_seamPress?.pointer == event.pointer) _dropSeamPress();
  }

  /// Whether [event] lies farther from [press]'s down than the slop at which
  /// the seam's drag recognizer starts a drag, so a smaller move, along the
  /// axis too, leaves the press a tap.
  bool _strays(_SeamPress press, PointerEvent event) =>
      (event.position - press.origin).distance > _slopOf(context, event.kind);

  /// Takes the arena's outcome for [press]: [claimed] when a recognizer
  /// under the split took the pointer.
  void _onSettled(_SeamPress press, {required bool claimed}) {
    if (press != _seamPress) return;
    press.claimed = claimed;
    if (claimed) _pressedSeam.value = null;
    _report(press);
  }

  /// Reports [press] as a tap once it lifted and the arena settled, in
  /// either order.
  void _report(_SeamPress press) {
    final claimed = press.claimed;
    if (!press.lifted || claimed == null) return;
    _seamPress = null;
    _onSeamTap(press, claimed: claimed);
  }

  /// Ends the press under way as a tap, so a drag may take the pointer.
  void _dropSeamPress() {
    final press = _seamPress;
    if (press == null) return;
    _seamPress = null;
    _pressedSeam.value = null;
    press.entry.resolve(GestureDisposition.rejected);
  }

  /// Shows the step buttons of [press]'s divider after a tap on its hit
  /// area.
  ///
  /// A tap that a pane control [claimed] counts toward no double tap and
  /// leaves the focus where it is; the buttons show unless the control
  /// moved the focus. An unclaimed tap focuses the divider, and one whose
  /// press came down in time to close a double tap returns the primary pane
  /// to its default size instead.
  void _onSeamTap(_SeamPress press, {required bool claimed}) {
    final divider = press.divider;
    _forgetTap();
    if (claimed) {
      // The control may ask for focus after this report, in a callback the
      // lift fires once the gesture route reaches it, such as a long
      // press's end; by the next frame its request has applied.
      WidgetsBinding.instance.scheduleFrameCallback(
        (_) => _showStepsUnlessFocusMoved(divider, press.focus),
      );
      return;
    }
    _dividerNode(divider).requestFocus();
    if (press.closes) {
      _reset(divider);
    } else {
      _showSteps(divider);
      _lastTap = _SeamTap(divider, press.origin, onExpired: _forgetTap);
    }
  }

  /// Shows divider [divider]'s step buttons while the primary focus is still
  /// [before], else hides the buttons that show, as a tap on a text field
  /// moves it, so they never show beside keys a control just took.
  void _showStepsUnlessFocusMoved(int divider, FocusNode? before) {
    if (!mounted || !widget.resizable) return;
    if (FocusManager.instance.primaryFocus == before) {
      _showSteps(divider);
    } else {
      _hideSteps();
    }
  }

  void _forgetTap() {
    _lastTap?.cancel();
    _lastTap = null;
  }

  /// Notes a press on divider [divider]'s step buttons.
  void _onButtonDown(int divider, PointerDownEvent event) {
    final primary = event.buttons == kPrimaryButton;
    _buttonDown = primary ? event.position : null;
    _resetTapped = false;
    _pressCloses =
        primary && (_lastTap?.isClosedBy(divider, event.position) ?? false);
  }

  /// The distance a press may stray and still count as a tap on a step
  /// button: the platform's touch slop, as the button's tap recognizer reads
  /// it.
  double get _tapSlop => _slopOf(context, PointerDeviceKind.touch);

  /// Returns the primary pane to its default size when a press on divider
  /// [divider]'s step buttons lifts as a tap that closes a double tap.
  void _onButtonUp(int divider, PointerUpEvent event) {
    final down = _buttonDown;
    final closes = _pressCloses;
    _buttonDown = null;
    _pressCloses = false;
    // The hidden or detached buttons still hear the lift of a press that
    // came down while they showed.
    if (!mounted || !widget.resizable) return;
    if (down == null ||
        !closes ||
        (event.position - down).distance > _tapSlop) {
      return;
    }
    _forgetTap();
    _resetTapped = true;
    _reset(divider);
  }

  /// Returns the primary pane beside divider [divider] to its own size, by
  /// dropping its chosen fraction; the other panes keep theirs.
  void _reset(int divider) {
    final areas = _startAreas();
    final primary = areas[widget.endPrimary ? divider + 1 : divider].pane;
    final kept = _usableFractions(_controller.fractions, widget.panes.length);
    if (kept != null) {
      final next = [...kept]..[primary] = null;
      _controller.fractions = next.every((entry) => entry == null)
          ? null
          : next;
    }
    widget.onReset?.call();
  }

  /// Hands [target], in screen order, to the engine when it differs from
  /// the areas last handed over and from the areas the engine holds.
  void _sync(List<_PaneArea> target) {
    final pushed = _pushed;
    if (pushed != null && _sameAreas(pushed, target)) return;
    _pushed = target;
    if (_sameAreas(_engineAreas(), target)) return;
    _generation++;
    _engine.areas = [
      for (final area in target)
        Area(id: area.pane, flex: area.size, min: area.min, max: area.max),
    ];
  }

  /// The engine's areas, in screen order. Each area's flex is its size in
  /// logical pixels, since the flexes sum to the split's extent.
  List<_PaneArea> _engineAreas() => [
    for (final area in _engine.areas)
      (
        pane: area.id as int,
        size: area.flex ?? 0,
        min: area.min,
        max: area.max,
      ),
  ];

  /// The engine's areas from the start side.
  List<_PaneArea> _startAreas() {
    final areas = _engineAreas();
    return _mirrored ? areas.reversed.toList() : areas;
  }

  /// Each shown pane's drawn size from the start side, in logical pixels.
  List<double> _drawn() {
    final areas = _startAreas();
    final sum = areas.fold(0.0, (total, area) => total + area.size);
    return [
      for (final area in areas)
        if (sum > 0) area.size * _space / sum else 0.0,
    ];
  }

  /// The start pane's size once divider [divider], between panes drawn
  /// [start] and [end], moves [delta] toward the end side, within the
  /// limits the engine holds for both neighbors in [areas].
  double _stepped(
    List<_PaneArea> areas,
    int divider,
    double start,
    double end,
    double delta,
  ) {
    return splitStep(
      start: start,
      end: end,
      delta: delta,
      startMin: areas[divider].min,
      startMax: areas[divider].max,
      endMin: areas[divider + 1].min,
      endMax: areas[divider + 1].max,
    );
  }

  /// Draws the panes beside divider [divider] at [start] and [end]; false
  /// when they already sit there.
  bool _place(int divider, double start, double end) {
    final areas = _startAreas();
    final sizes = _drawn();
    if ((start - sizes[divider]).abs() < _tolerance) return false;
    sizes[divider] = start;
    sizes[divider + 1] = end;
    final placed = [
      for (var k = 0; k < areas.length; k++)
        Area(
          id: areas[k].pane,
          flex: sizes[k],
          min: areas[k].min,
          max: areas[k].max,
        ),
    ];
    _engine.areas = _mirrored ? placed.reversed.toList() : placed;
    return true;
  }

  /// Moves divider [divider] [delta] toward the end side, within both
  /// neighbors' limits, by an arrow key, Home, End, or a slider action,
  /// and settles the move.
  void _move(int divider, double delta) {
    final sizes = _drawn();
    final start = _stepped(
      _startAreas(),
      divider,
      sizes[divider],
      sizes[divider + 1],
      delta,
    );
    final end = sizes[divider] + sizes[divider + 1] - start;
    if (_place(divider, start, end)) _settle(divider);
  }

  /// The drawn sizes of the panes beside divider [divider].
  ({double start, double end}) _pair(int divider) {
    final sizes = _drawn();
    return (start: sizes[divider], end: sizes[divider + 1]);
  }

  /// Draws divider [divider] [offset] along the axis on screen from where a
  /// drag found its panes at [start] and [end], within both neighbors'
  /// limits.
  void _dragTo(int divider, double start, double end, double offset) {
    final moved = _stepped(
      _startAreas(),
      divider,
      start,
      end,
      _mirrored ? -offset : offset,
    );
    _place(divider, moved, start + end - moved);
  }

  /// Settles a drag of divider [divider] that found its start pane at
  /// [start], when the pane moved.
  void _dragEnd(int divider, double start) {
    if ((_drawn()[divider] - start).abs() >= _tolerance) _settle(divider);
  }

  /// Drops a drag whose seam left the tree before the pointer lifted: the
  /// panes go back to their chosen sizes on the next frame, and the
  /// controller hears nothing.
  void _dragDiscard() {
    _pushed = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  /// The tap of divider [divider]'s step button that points [forward], right
  /// or down, or left or up when not, by screen direction; null when the
  /// divider already sits at the limit that way, resizing is off, or its
  /// buttons neither show nor fade out.
  VoidCallback? _stepCallback(int divider, {required bool forward}) {
    if (!widget.resizable) return null;
    if (!_stepsShown.contains(divider)) return null;
    final toEnd = forward != (_horizontal && _mirrored);
    final delta = toEnd ? _step : -_step;
    final sizes = _drawn();
    final moved = _stepped(
      _startAreas(),
      divider,
      sizes[divider],
      sizes[divider + 1],
      delta,
    );
    if ((moved - sizes[divider]).abs() < _tolerance) return null;
    return () {
      if (_resetTapped) {
        _resetTapped = false;
        return;
      }
      _move(divider, delta);
    };
  }

  /// Moves divider [divider] by a key along the axis: an arrow steps by
  /// screen direction, [_largeStep] with Shift held, and Home and End take
  /// the primary pane to its minimum and maximum. Every other key passes on.
  KeyEventResult _onKey(int divider, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final step = HardwareKeyboard.instance.isShiftPressed ? _largeStep : _step;
    final key = event.logicalKey;
    final delta = switch (key) {
      LogicalKeyboardKey.arrowRight when _horizontal =>
        _mirrored ? -step : step,
      LogicalKeyboardKey.arrowLeft when _horizontal => _mirrored ? step : -step,
      LogicalKeyboardKey.arrowDown when !_horizontal => step,
      LogicalKeyboardKey.arrowUp when !_horizontal => -step,
      LogicalKeyboardKey.home => -_widen * double.infinity,
      LogicalKeyboardKey.end => _widen * double.infinity,
      _ => null,
    };
    if (delta == null) return KeyEventResult.ignored;
    _move(divider, delta);
    return KeyEventResult.handled;
  }

  /// The hit layer: one seam per divider, [hit] across and centered on it,
  /// over the panes, then one layer of step buttons per divider, centered on
  /// its seam, over the seams. With resizing off the buttons stay in the tree,
  /// hidden and disabled, so shown ones fade out.
  ///
  /// A seam's key is its pair of panes and the axis, so a seam whose pair
  /// changes or that resizing turns off leaves the tree, and its drag with
  /// it.
  Widget _seams({required double hit, required String label}) {
    final areas = _engineAreas();
    final count = areas.length;
    final sum = areas.fold(0.0, (total, area) => total + area.size);
    final cursor = _horizontal
        ? SystemMouseCursors.resizeColumn
        : SystemMouseCursors.resizeRow;
    final children = <Widget>[];
    final steps = <Widget>[];
    final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
    final stepsExtent = 2 * (_horizontal ? minimum.width : minimum.height);
    final thickness = widget.dividerThickness;
    final extent = _space + thickness * (count - 1);
    var seam = thickness / 2;
    for (var index = 0; index < count - 1; index++) {
      seam += sum > 0 ? areas[index].size * _space / sum : 0;
      final divider = _mirrored ? count - 2 - index : index;
      final offset = seam - hit / 2;
      // Kept inside the split, which takes no tap outside its own size.
      final stepsOffset = (seam - stepsExtent / 2)
          .clamp(0.0, math.max(0.0, extent - stepsExtent))
          .toDouble();
      seam += thickness;
      steps.add(
        Positioned.fill(
          key: ValueKey((
            areas[index].pane,
            areas[index + 1].pane,
            widget.axis,
            'steps',
          )),
          child: _strip(
            axis: widget.axis,
            offset: stepsOffset,
            extent: stepsExtent,
            child: Center(
              child: TapRegion(
                groupId: _stepGroup(divider),
                onTapOutside: (_) => _onTapOutside(divider),
                child: Listener(
                  onPointerDown: (event) => _onButtonDown(divider, event),
                  onPointerUp: (event) => _onButtonUp(divider, event),
                  child: SplitStepButtons(
                    axis: widget.axis,
                    shown: widget.resizable && _stepsFor == divider,
                    onBackward: _stepCallback(divider, forward: false),
                    onForward: _stepCallback(divider, forward: true),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      children.add(
        Positioned.fill(
          key: ValueKey((
            areas[index].pane,
            areas[index + 1].pane,
            widget.axis,
          )),
          child: widget.resizable
              ? _seam(
                  divider,
                  offset: offset,
                  extent: hit,
                  label: label,
                  cursor: cursor,
                )
              : _strip(
                  axis: widget.axis,
                  offset: offset,
                  extent: hit,
                  child: Builder(
                    builder: (context) =>
                        _painted(context, _builder, const SplitDividerState()),
                  ),
                ),
        ),
      );
    }
    return StackLayout(
      clipBehavior: Clip.none,
      children: [...children, ...steps],
    );
  }

  /// The seam between the shown panes [divider] and `divider + 1`, its hit
  /// area [extent] across from [offset].
  Widget _seam(
    int divider, {
    required double offset,
    required double extent,
    required String label,
    required MouseCursor cursor,
  }) {
    final areas = _startAreas();
    final sizes = _drawn();
    final total = sizes.fold(0.0, (sum, size) => sum + size);
    final pair = sizes[divider] + sizes[divider + 1];
    // The primary pane's share once the start pane is drawn [start] wide.
    String percent(double start) {
      final primary = widget.endPrimary ? pair - start : start;
      return '${(total > 0 ? primary / total * 100 : 0).round()}%';
    }

    double stepped(double delta) =>
        _stepped(areas, divider, sizes[divider], sizes[divider + 1], delta);
    final step = _widen * _step;
    return _Seam(
      axis: widget.axis,
      offset: offset,
      extent: extent,
      ringExtent: _paintedThickness,
      builder: _builder,
      ringStyle: focusStyleOver(
        StratumComponentDefaults.partsOf<SplitLayoutStyle>(
          context,
          SplitLayout,
        )?.focus,
        widget.customStyle?.focus,
      ),
      cursor: cursor,
      order: areas[divider].pane + 0.5,
      label: label,
      value: percent(sizes[divider]),
      increasedValue: percent(stepped(step)),
      decreasedValue: percent(stepped(-step)),
      onIncrease: () => _move(divider, step),
      onDecrease: () => _move(divider, -step),
      focusNode: _dividerNode(divider),
      onKey: (event) => _onKey(divider, event),
      generation: _generation,
      pair: () => _pair(divider),
      onDragTo: (start, end, offset) => _dragTo(divider, start, end, offset),
      onDragEnd: (start) => _dragEnd(divider, start),
      onDragDiscard: _dragDiscard,
      onDragStart: _hideSteps,
      tapGroup: _stepGroup(divider),
      onPress: (distance) => _onSeamHit(divider, distance),
      divider: divider,
      pressedSeam: _pressedSeam,
    );
  }
}

/// A gesture arena member that wants no gesture: added behind the members of
/// a press under it, it is accepted only when none of them took the pointer.
///
/// [onSettled] hears whether another member claimed the pointer.
class _ArenaWitness implements GestureArenaMember {
  const new(this.onSettled);

  final ValueChanged<bool> onSettled;

  @override
  void acceptGesture(int pointer) => onSettled(false);

  @override
  void rejectGesture(int pointer) => onSettled(true);
}

/// How far a pointer of [kind] may travel before the recognizers around
/// [context] take it for a drag, by the platform's gesture settings.
double _slopOf(BuildContext context, PointerDeviceKind kind) =>
    computeHitSlop(kind, MediaQuery.maybeGestureSettingsOf(context));

/// A primary press on divider [divider]'s hit area, followed from its down
/// at [origin] until it lifts as a tap or stops being one.
class _SeamPress {
  new({
    required this.pointer,
    required this.divider,
    required this.origin,
    required this.closes,
    required this.focus,
  });

  final int pointer;
  final int divider;
  final Offset origin;

  /// Whether the press came down in time to close the double tap that the
  /// last seam tap opened.
  final bool closes;

  /// The primary focus when the press came down.
  final FocusNode? focus;

  /// The press's place in its gesture arena.
  late final GestureArenaEntry entry;

  /// Whether a recognizer under the split took the pointer; null until the
  /// arena settles.
  bool? claimed;

  /// Whether the press lifted as a tap.
  bool lifted = false;
}

/// A tap on divider [divider]'s hit area at [at] that a second press may close
/// into a double tap: one that comes down once [kDoubleTapMinTime] has passed,
/// before [kDoubleTapTimeout] does, within [kDoubleTapSlop] of [at]. The
/// `onExpired` callback runs when the timeout passes.
class _SeamTap {
  new(this.divider, this.at, {required VoidCallback onExpired}) {
    _floor = Timer(kDoubleTapMinTime, () => _isSettled = true);
    _expiry = Timer(kDoubleTapTimeout, onExpired);
  }

  final int divider;
  final Offset at;

  late final Timer _floor;
  late final Timer _expiry;

  /// Whether the double-tap minimum time has passed, so a press is a second
  /// tap and not a bounce of the first.
  bool _isSettled = false;

  /// Whether a press that comes down on divider [other] at [position] closes
  /// the double tap.
  bool isClosedBy(int other, Offset position) =>
      _isSettled &&
      other == divider &&
      (position - at).distance <= kDoubleTapSlop;

  void cancel() {
    _floor.cancel();
    _expiry.cancel();
  }
}

/// [stored] as a [count]-pane fraction list: one text per pane, each `''`
/// read as null and each other parsed; anything else reads as none.
List<double?>? _decodeFractions(Object? stored, int count) {
  if (stored is! List || stored.length != count) return null;
  final fractions = <double?>[];
  for (final entry in stored) {
    if (entry is! String) return null;
    fractions.add(entry.isEmpty ? null : double.tryParse(entry));
  }
  return fractions;
}

/// [fractions] as the store keeps them: one text per entry, `''` for a
/// null one, else the number's round-tripping text.
List<String>? _encodeFractions(List<double?>? fractions) => fractions == null
    ? null
    : [for (final entry in fractions) entry?.toString() ?? ''];

/// [entry] when it is a finite number of at least 0, else null.
double? _usableFraction(double? entry) =>
    entry != null && entry.isFinite && entry >= 0 ? entry : null;

/// The indexes of [panes] that show, in order.
List<int> _shownPanes(List<SplitPane?> panes) => [
  for (var i = 0; i < panes.length; i++)
    if (panes[i] != null) i,
];

/// [fractions] as a [count]-pane split reads them: null unless it holds one
/// entry per pane, and each entry [_usableFraction] allows, so a controller
/// that hands over a value it never checked still lays out finite sizes.
List<double?>? _usableFractions(List<double?>? fractions, int count) =>
    fractions == null || fractions.length != count
    ? null
    : [for (final entry in fractions) _usableFraction(entry)];

/// Whether [a] and [b] hold the same panes in the same order, at sizes
/// within [_tolerance] and with the same limits.
bool _sameAreas(List<_PaneArea> a, List<_PaneArea> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i].pane != b[i].pane ||
        (a[i].size - b[i].size).abs() >= _tolerance ||
        a[i].min != b[i].min ||
        a[i].max != b[i].max) {
      return false;
    }
  }
  return true;
}

/// Each shown pane of [panes] as an area of a [space] wide split, in
/// [panes] order: a pane with no chosen entry in [fractions] at its own
/// size or flex, and the panes with one sharing the rest in proportion to
/// their entries.
///
/// A pane's limits loosen to its size where the window leaves no room for
/// them, so the engine draws the size as given.
List<_PaneArea> _resolve(
  List<SplitPane?> panes,
  List<double?>? fractions,
  double space,
) {
  final shown = [
    for (var i = 0; i < panes.length; i++)
      if (panes[i] case final pane?) (index: i, pane: pane),
  ];
  final entries = _usableFractions(fractions, panes.length);
  final sized = shown.fold(0.0, (sum, s) => sum + (s.pane.size ?? 0));
  final flexSum = shown.fold(
    0.0,
    (sum, s) => sum + (s.pane.size == null ? s.pane.flex ?? 1 : 0),
  );
  final flexSpace = math.max(0.0, space - sized);
  final own = [
    for (final s in shown)
      s.pane.size ??
          (flexSum > 0 ? flexSpace * (s.pane.flex ?? 1) / flexSum : 0.0),
  ];
  var unchosen = 0.0;
  var weights = 0.0;
  for (var k = 0; k < shown.length; k++) {
    final entry = entries?[shown[k].index];
    if (entry == null) {
      unchosen += own[k];
    } else {
      weights += entry;
    }
  }
  final room = math.max(0.0, space - unchosen);
  final base = [
    for (var k = 0; k < shown.length; k++)
      if (entries?[shown[k].index] case final entry?)
        if (weights > 0) entry / weights * room else 0.0
      else
        own[k],
  ];
  final sizes = _fit(
    base,
    [for (final s in shown) s.pane.min],
    [for (final s in shown) s.pane.max],
    space,
  );
  return [
    for (var k = 0; k < shown.length; k++)
      (
        pane: shown[k].index,
        size: sizes[k],
        min: shown[k].pane.min == null
            ? null
            : math.min(shown[k].pane.min!, sizes[k]),
        max: shown[k].pane.max == null
            ? null
            : math.max(shown[k].pane.max!, sizes[k]),
      ),
  ];
}

/// [base] resized to sum to [space], each size inside its [min] and [max]
/// while the limits leave room: the gap goes to the sizes not at a limit,
/// in proportion to each size. Limits that cannot all hold give way, and
/// every size scales to fill [space].
List<double> _fit(
  List<double> base,
  List<double?> min,
  List<double?> max,
  double space,
) {
  final count = base.length;
  final lower = [for (final value in min) value ?? 0.0];
  final upper = [for (final value in max) value ?? double.infinity];
  final sizes = <double>[
    for (var i = 0; i < count; i++)
      base[i].clamp(lower[i], math.max(lower[i], upper[i])),
  ];
  for (var round = 0; round <= count; round++) {
    final gap = space - sizes.fold(0.0, (sum, size) => sum + size);
    if (gap.abs() < _tolerance) break;
    final free = [
      for (var i = 0; i < count; i++)
        if (gap > 0 ? sizes[i] < upper[i] : sizes[i] > lower[i]) i,
    ];
    if (free.isEmpty) break;
    final weight = free.fold(0.0, (sum, i) => sum + sizes[i]);
    for (final i in free) {
      final share = weight > 0 ? sizes[i] / weight : 1 / free.length;
      sizes[i] = (sizes[i] + gap * share).clamp(lower[i], upper[i]);
    }
  }
  final total = sizes.fold(0.0, (sum, size) => sum + size);
  if ((space - total).abs() < _tolerance || total <= 0) return sizes;
  return [for (final size in sizes) size * space / total];
}

/// [child] as a seam's hit area: [extent] across the seam from [offset]
/// and the split's full length along it, in a layer the split's size,
/// over [behind], which fills that layer.
Widget _strip({
  required Axis axis,
  required double offset,
  required double extent,
  required Widget child,
  Widget? behind,
}) {
  final horizontal = axis == Axis.horizontal;
  return StackLayout(
    clipBehavior: Clip.none,
    children: [
      if (behind != null) Positioned.fill(child: behind),
      Positioned(
        left: horizontal ? offset : 0,
        top: horizontal ? 0 : offset,
        right: horizontal ? null : 0,
        bottom: horizontal ? 0 : null,
        width: horizontal ? extent : null,
        height: horizontal ? null : extent,
        child: child,
      ),
    ],
  );
}

/// The side divider with the handle a page's side pane draws by default.
Widget _sideDivider(BuildContext context, SplitDividerState state) =>
    StratumSideDivider(state: state, handle: StratumSideDividerHandle.divider);

/// [builder]'s widget for [state], filling a seam; it takes no pointer and
/// adds no semantics.
Widget _painted(
  BuildContext context,
  SplitDividerBuilder? builder,
  SplitDividerState state,
) {
  final painted = builder?.call(context, state);
  return SizedBox.expand(
    child: painted == null
        ? null
        : IgnorePointer(child: ExcludeSemantics(child: painted)),
  );
}

/// One resizable seam of the hit layer, painted by [builder].
///
/// It takes a drag along [axis] through a translucent hit area, so a pane
/// under it still takes a tap, a scroll, or a drag across the axis that
/// the gesture arena gives it; it tells the split of a primary press, which
/// the split follows as a possible tap; it shows [cursor] on hover, is a Tab
/// stop at [order] with the focus ring, and is a slider node.
///
/// The seam owns its drag: it holds where the drag started, draws a cover
/// over the split that keeps [cursor] and holds the panes' hover while the
/// drag runs, and drops the drag when it leaves the tree before the
/// pointer lifts.
class _Seam extends StatefulWidget {
  const new({
    required this.axis,
    required this.offset,
    required this.extent,
    required this.ringExtent,
    required this.builder,
    required this.ringStyle,
    required this.cursor,
    required this.order,
    required this.label,
    required this.value,
    required this.increasedValue,
    required this.decreasedValue,
    required this.onIncrease,
    required this.onDecrease,
    required this.focusNode,
    required this.onKey,
    required this.generation,
    required this.pair,
    required this.onDragTo,
    required this.onDragEnd,
    required this.onDragDiscard,
    required this.onDragStart,
    required this.tapGroup,
    required this.onPress,
    required this.divider,
    required this.pressedSeam,
  });

  /// The split's axis; the seam runs across it.
  final Axis axis;

  /// Where the hit area starts across the seam, and its size there.
  final double offset;
  final double extent;

  /// The ring's size across the seam, centered on it: the seam's layout
  /// width, or the whole hit area when that width is 0.
  final double ringExtent;

  final SplitDividerBuilder? builder;

  /// The divider ring's levels 2 and 3, laid together.
  final StratumFocusBorderStyle? ringStyle;

  final MouseCursor cursor;

  /// The seam's place in the split's Tab order, between its two panes.
  final double order;

  /// The slider node's label, value, and step values and actions.
  final String label;
  final String value;
  final String increasedValue;
  final String decreasedValue;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  final FocusNode focusNode;

  /// Handles a key while [focusNode] holds focus.
  final KeyEventResult Function(KeyEvent event) onKey;

  /// The split's layout generation; a drag started under another one
  /// restarts from the panes' current sizes.
  final int generation;

  /// The drawn sizes of the two panes beside the seam.
  final ({double start, double end}) Function() pair;

  /// Draws the seam the given offset along the axis on screen from where
  /// the drag found its panes.
  final void Function(double start, double end, double offset) onDragTo;

  /// Settles a drag that found its start pane at the given size.
  final ValueChanged<double> onDragEnd;

  /// Drops a drag the seam can no longer end.
  final VoidCallback onDragDiscard;

  /// Called once per drag, when the pointer first moves along the axis.
  final VoidCallback onDragStart;

  /// The tap-region group the hit area shares with the divider's step
  /// buttons.
  final Object tapGroup;

  /// Called when the primary button goes down on the hit area, with how far
  /// across from the seam it came down.
  final ValueChanged<double> onPress;

  /// The seam's divider, and the divider whose press shows the dragging
  /// look before any drag starts.
  final int divider;
  final ValueListenable<int?> pressedSeam;

  @override
  State<_Seam> createState() => _SeamState();
}

class _SeamState extends State<_Seam> {
  /// Whether a pointer rests over the seam.
  bool _hovered = false;

  /// The running drag: the pointer along the axis and the two panes' sizes
  /// where it started, under the split's layout [_Seam.generation], and
  /// the pointer at the drag's last move.
  ({double origin, double start, double end, int generation, double last})?
  _from;

  /// Whether the running drag has moved the panes.
  bool _moved = false;

  /// The divider's focus node, the shared focus visibility rule, and the
  /// pressed divider, merged once so a rebuild does not re-subscribe.
  late Listenable _ringChanges = _mergeRing();

  Listenable _mergeRing() => Listenable.merge([
    widget.focusNode,
    FocusVisibility.instance,
    widget.pressedSeam,
  ]);

  @override
  void didUpdateWidget(_Seam oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode ||
        oldWidget.pressedSeam != widget.pressedSeam) {
      _ringChanges = _mergeRing();
    }
  }

  @override
  void dispose() {
    if (_from != null) widget.onDragDiscard();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final node = widget.focusNode;
    final horizontal = widget.axis == Axis.horizontal;
    double along(Offset position) => horizontal ? position.dx : position.dy;
    final dragging = _from != null;
    final hitArea = MouseRegion(
      cursor: widget.cursor,
      opaque: false,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onPointerDown,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          dragStartBehavior: DragStartBehavior.down,
          onHorizontalDragStart: horizontal
              ? (details) => _onStart(along(details.globalPosition))
              : null,
          onHorizontalDragUpdate: horizontal
              ? (details) => _onUpdate(along(details.globalPosition))
              : null,
          onHorizontalDragEnd: horizontal ? (_) => _onEnd() : null,
          onHorizontalDragCancel: horizontal ? _onCancel : null,
          onVerticalDragStart: horizontal
              ? null
              : (details) => _onStart(along(details.globalPosition)),
          onVerticalDragUpdate: horizontal
              ? null
              : (details) => _onUpdate(along(details.globalPosition)),
          onVerticalDragEnd: horizontal ? null : (_) => _onEnd(),
          onVerticalDragCancel: horizontal ? null : _onCancel,
          child: ListenableBuilder(
            listenable: node,
            builder: (context, child) => Semantics(
              // The web slider input would otherwise take the pointer and show
              // the browser's default cursor. A node that is not default-hit
              // cannot merge with the Focus widget's own node, so the focus
              // semantics sit on this node instead.
              hitTestBehavior: SemanticsHitTestBehavior.transparent,
              container: true,
              slider: true,
              focusable: node.canRequestFocus,
              focused: node.canRequestFocus ? node.hasPrimaryFocus : null,
              onFocus: node.canRequestFocus ? node.requestFocus : null,
              label: widget.label,
              value: widget.value,
              increasedValue: widget.increasedValue,
              decreasedValue: widget.decreasedValue,
              onIncrease: widget.onIncrease,
              onDecrease: widget.onDecrease,
              child: child,
            ),
            child: FocusTraversalOrder(
              order: NumericFocusOrder(widget.order),
              child: Focus(
                focusNode: node,
                includeSemantics: false,
                onKeyEvent: (node, event) => widget.onKey(event),
                child: ListenableBuilder(
                  listenable: _ringChanges,
                  builder: (context, _) {
                    final ringShown =
                        node.hasFocus &&
                        FocusVisibility.instance.showsRing(
                          FocusType.focusedVisible,
                        );
                    // A press shows the look before the drag takes the
                    // pointer, which waits for the pointer to stray.
                    final looksDragged =
                        dragging || widget.pressedSeam.value == widget.divider;
                    final state = SplitDividerState(
                      hovered: _hovered && !looksDragged,
                      dragging: looksDragged,
                      focused: ringShown,
                    );
                    return _ringed(
                      context,
                      ringShown: ringShown,
                      horizontal: horizontal,
                      state: state,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // The cover stays in the tree, taking pointers only while the drag
    // runs, so starting a drag never rebuilds the hit area under it.
    return _strip(
      axis: widget.axis,
      offset: widget.offset,
      extent: widget.extent,
      behind: IgnorePointer(
        ignoring: !dragging,
        child: MouseRegion(cursor: widget.cursor),
      ),
      child: TapRegion(groupId: widget.tapGroup, child: hitArea),
    );
  }

  /// The painted divider with its focus ring: around the whole hit area
  /// when the seam has no layout width, else over the painted divider as a
  /// strip as wide as the seam, centered on it.
  Widget _ringed(
    BuildContext context, {
    required bool ringShown,
    required bool horizontal,
    required SplitDividerState state,
  }) {
    final focus = ringShown ? FullWidgetState.focused : FullWidgetState.normal;
    final painted = _painted(context, widget.builder, state);
    if (widget.ringExtent <= 0) {
      return StratumFocusBorder(
        insideEdge: true,
        customStyle: widget.ringStyle,
        state: focus,
        child: painted,
      );
    }
    return StackLayout(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        painted,
        IgnorePointer(
          child: Center(
            child: SizedBox(
              width: horizontal ? widget.ringExtent : null,
              height: horizontal ? null : widget.ringExtent,
              child: StratumFocusBorder(
                insideEdge: true,
                customStyle: widget.ringStyle,
                state: focus,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Tells the split of a primary press and how far across from the seam,
  /// the middle of the hit area, it came down.
  void _onPointerDown(PointerDownEvent event) {
    if (event.buttons != kPrimaryButton) return;
    final across = widget.axis == Axis.horizontal
        ? event.localPosition.dx
        : event.localPosition.dy;
    widget.onPress((across - widget.extent / 2).abs());
  }

  void _onStart(double position) {
    final pair = widget.pair();
    _moved = false;
    setState(
      () => _from = (
        origin: position,
        start: pair.start,
        end: pair.end,
        generation: widget.generation,
        last: position,
      ),
    );
  }

  /// Follows the pointer at [position], restarting from the panes' current
  /// sizes and the pointer's last move when the split laid them out anew
  /// since then.
  void _onUpdate(double position) {
    final from = _from;
    if (from == null) return;
    if (position != from.last && !_moved) {
      _moved = true;
      widget.onDragStart();
    }
    final restart = from.generation != widget.generation;
    final pair = restart ? widget.pair() : null;
    final next = _from = (
      origin: restart ? from.last : from.origin,
      start: pair?.start ?? from.start,
      end: pair?.end ?? from.end,
      generation: widget.generation,
      last: position,
    );
    widget.onDragTo(next.start, next.end, position - next.origin);
  }

  void _onEnd() {
    final from = _from;
    if (from == null) return;
    setState(() => _from = null);
    if (from.generation == widget.generation) widget.onDragEnd(from.start);
  }

  /// Drops a drag the gesture arena gave to a pane before it moved.
  void _onCancel() {
    if (_from != null) setState(() => _from = null);
  }
}
