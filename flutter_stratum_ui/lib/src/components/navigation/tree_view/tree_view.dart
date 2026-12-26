import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_row_tap_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_view_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_row_slide.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_keys.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_refocus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_row.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// Shows a hierarchy of nodes as indented rows the user can open and close.
///
/// Also called: Tree. The tree draws every row from [nodes] inside its own
/// scroll view; only rows on screen build. The tree is controlled: a row is
/// open when its id is in [expandedIds] and selected when its id is
/// [selectedId], so fresh node objects with the same ids keep both. A change
/// of [expandedIds] opens and closes rows with a slide on the theme's
/// `fast` level, a jump under reduced motion. [onSelected] reports the id of a
/// tapped row, and [rowTapAction] says whether a tap on the body of an
/// expandable row selects it or opens or closes it. A tap on its chevron only
/// opens or closes it.
///
/// With [showExpandButton] at `onHover`, a row with an icon and sub items draws
/// the icon at rest and, unless it is disabled, its chevron in the icon's place
/// while the row is hovered, pressed, or carries the focus ring. A row with
/// sub items and no icon always shows its chevron, and iOS and Android show
/// both side by side.
///
/// The tree is one Tab stop that tracks one row: the up and down arrows move
/// to the previous and next enabled row, the right arrow opens a closed row
/// or enters an open one, the left arrow closes an open row or returns to its
/// parent (both swap under right-to-left), and Enter acts on the tracked row
/// as a tap on its body does.
///
/// The tree takes the full width its parent gives, or [customWidth] in px
/// when set, and scrolls its own rows, so its parent must bound its height: a
/// debug build asserts otherwise.
///
/// A [customHeight] sets the height of every row in px; the text, captions,
/// icon, chevron, level space, padding, and gap take the largest size step
/// that fits it. [metrics] replaces the lengths of the step for this tree,
/// below a custom height.
///
/// A node marked `expandable` can be opened before it has children, and a
/// `loading` node draws a spinner at the end of its row and reads
/// [loadingLabel] with its label.
///
/// ## Use when
///
/// - Browsing a nested set such as folders or categories
///
/// ## Don't use when
///
/// - The set is flat; use a list instead
///
/// ## Accessibility
///
/// - Reads each row as a list item: its text, captions, level, position, and
///   open state, and a loading row's loading label too; the open state sits in
///   the label and the expanded flag stays unset, since it would read twice
///   and drop the localized text
/// - Reads the selected row as selected, and offers a screen reader the
///   open or close action on an enabled expandable row
class StratumTreeView extends StratumStatefulWidget {
  /// Creates a tree view that draws a row for each of [nodes].
  const new({
    super.key,
    required this.nodes,
    this.expandedIds = const <String>{},
    this.selectedId,
    this.showGuideLines = false,
    this.showExpandButton = StratumTreeExpandButtonMode.onHover,
    this.rowTapAction = StratumTreeRowTapAction.select,
    this.loadingLabel,
    this.levelLabel,
    this.positionLabel,
    this.expandedLabel,
    this.collapsedLabel,
    super.size,
    super.customWidth,
    super.customHeight,
    this.onSelected,
    this.onExpandChanged,
    this.metrics,
  }) : assert(
         loadingLabel != '',
         'StratumTreeView.loadingLabel must not be empty; pass null for the '
         'built-in label.',
       ),
       assert(
         expandedLabel != '',
         'StratumTreeView.expandedLabel must not be empty; pass null for the '
         'built-in label.',
       ),
       assert(
         collapsedLabel != '',
         'StratumTreeView.collapsedLabel must not be empty; pass null for the '
         'built-in label.',
       );

  /// The top-level nodes, keyed by their stable `id`.
  final List<StratumTreeNode> nodes;

  /// The `id` of every open node.
  final Set<String> expandedIds;

  /// The `id` of the selected node, or null for none.
  final String? selectedId;

  /// Called with the `id` of the row the user taps, or Enter acts on, unless
  /// [rowTapAction] makes that tap open or close the row.
  final ValueChanged<String>? onSelected;

  /// Called with the `id` of a row and whether the user asks it to be open. A
  /// tap on the body of an expandable row, or Enter on it, asks too when
  /// [rowTapAction] is `toggle` or [onSelected] is null.
  final void Function(String id, bool expanded)? onExpandChanged;

  /// Whether a guide line paints in each level of the indent.
  final bool showGuideLines;

  /// When a row with an icon and sub items shows its expand button; iOS and
  /// Android show it at all times, whatever this says.
  final StratumTreeExpandButtonMode showExpandButton;

  /// What a tap on the body of a row with sub items, or Enter on it, does.
  final StratumTreeRowTapAction rowTapAction;

  /// Replaces the lengths of the size step for this tree.
  final StratumTreeViewMetrics? metrics;

  /// What a screen reader reads for a loading row besides its label; null
  /// stands for the built-in loading label. Must not be empty: a debug build
  /// asserts.
  final String? loadingLabel;

  /// Builds what a screen reader reads for a row's level, from `level`, the
  /// row's depth plus one; null stands for the built-in text.
  ///
  /// The level changes with each row, so the caller gets the number and keeps
  /// its own word order. An empty result stops a debug build when the row
  /// builds.
  final String Function(int level)? levelLabel;

  /// Builds what a screen reader reads for a row's place among its siblings,
  /// from its one-based `position` and the sibling `count`; null stands for
  /// the built-in text.
  ///
  /// An empty result stops a debug build when the row builds.
  final String Function(int position, int count)? positionLabel;

  /// What a screen reader reads for an open expandable row; null stands for
  /// the built-in text. Must not be empty: a debug build asserts.
  final String? expandedLabel;

  /// What a screen reader reads for a closed expandable row; null stands for
  /// the built-in text. Must not be empty: a debug build asserts.
  final String? collapsedLabel;

  @override
  State<StratumTreeView> createState() => _StratumTreeViewState();
}

class _StratumTreeViewState extends State<StratumTreeView>
    with SingleTickerProviderStateMixin {
  static const _unboundedHeightMessage =
      'StratumTreeView needs a bounded height: it scrolls its own rows, '
      'so give it a parent that limits its height, such as an Expanded '
      'or a SizedBox.';

  var _controller = TreeSliverController();
  late List<TreeSliverNode<String>> _tree = _treeOf(
    widget.nodes,
    widget.expandedIds,
  );
  late Map<String, StratumTreeNode> _byId = _indexOf(widget.nodes);
  late Map<String, _Place> _placeOf = _placesOf(widget.nodes);
  final _scroll = ScrollController();
  final _focusNode = FocusNode(debugLabel: 'StratumTreeView');
  late bool _hasIcon = _anyIcon(widget.nodes);
  late Set<String> _captions = _trailingCaptionsOf(widget.nodes);
  _LevelCapKey? _capKey;
  double _cap = 0;
  Timer? _windowTimer;
  bool _focusWindowOpen = false;
  int _focusWindow = 0;
  String? _windowTracked;
  bool _toggleScheduled = false;
  bool _hasFocus = false;
  String? _trackedId;
  String? _focusedId;
  bool _ringShows = false;
  bool _isRingRevealPending = false;
  bool _isTakingFocusBack = false;

  /// The id of the row a key last asked to open or close, until it does.
  String? _keyToggledId;
  int _keyToggle = 0;

  /// Ticks beside the slide of a toggle a key asked for, since the sliver
  /// tells nothing about its own: both start in one frame and end in one.
  late final AnimationController _keySlide;
  double _plainPitch = 0;
  double _captionedPitch = 0;

  @override
  void initState() {
    super.initState();
    _keySlide = AnimationController(vsync: this);
    FocusVisibility.instance.addListener(_onFocusVisibility);
  }

  @override
  void dispose() {
    FocusVisibility.instance.removeListener(_onFocusVisibility);
    _windowTimer?.cancel();
    _keySlide.dispose();
    _scroll.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(StratumTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _byId = _indexOf(widget.nodes);
    _placeOf = _placesOf(widget.nodes);
    _hasIcon = _anyIcon(widget.nodes);
    final captions = _trailingCaptionsOf(widget.nodes);
    if (!setEquals(captions, _captions)) _captions = captions;
    if (!_sameShape(oldWidget.nodes, widget.nodes)) {
      // A new controller, and the key below, start the sliver afresh: the old
      // sliver's slide in flight would clip the rows of the new shape.
      _controller = TreeSliverController();
      _tree = _treeOf(widget.nodes, widget.expandedIds);
      _keySlide.stop();
      _keyToggledId = null;
    } else if (!setEquals(oldWidget.expandedIds, widget.expandedIds)) {
      _scheduleToggles();
    }
    _recoverTracked(_parentsOf(oldWidget.nodes));
  }

  /// Moves a tracked row that is hidden, removed, or disabled to its nearest
  /// visible enabled ancestor, else to where focus enters, and scrolls it into
  /// view. [oldParentOf] holds the parents of the tree before this update.
  void _recoverTracked(Map<String, String?> oldParentOf) {
    final tracked = _trackedId;
    if (tracked == null) return;
    final rows = _visibleRows();
    bool usable(String id) => rows.any((row) => row.id == id && !row.disabled);
    if (usable(tracked)) return;
    var next = oldParentOf[tracked];
    while (next != null && !usable(next)) {
      next = oldParentOf[next];
    }
    final target = next ?? treeEntryId(rows, widget.selectedId);
    _trackedId = target;
    if (target == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _trackedId == target) _scrollTo(_visibleRows(), target);
    });
  }

  /// Toggles after the frame: the controller may not run inside a build.
  void _scheduleToggles() {
    if (_toggleScheduled) return;
    _toggleScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) => _applyToggles());
  }

  /// Opens and closes each kept node whose state differs from
  /// [StratumTreeView.expandedIds], ancestors first, skipping a node that is
  /// not active.
  void _applyToggles() {
    _toggleScheduled = false;
    if (!mounted) return;
    final keptFocus = treeViewRefocuses && _hasFocus;
    final keptTracked = _trackedId;
    var toggled = false;
    var toggledByKey = false;
    for (final node in _flatten(_tree)) {
      final wanted = widget.expandedIds.contains(node.content);
      if (node.children.isEmpty ||
          !_controller.isActive(node) ||
          _controller.isExpanded(node) == wanted) {
        continue;
      }
      toggled = true;
      toggledByKey = toggledByKey || node.content == _keyToggledId;
      if (wanted) {
        _controller.expandNode(node);
      } else {
        _controller.collapseNode(node);
      }
    }
    if (keptFocus && toggled) _openFocusWindow(keptTracked);
    if (toggledByKey) _showRingAfterSlide();
  }

  /// Shows the tracked row again when the slide ends, which can move it; a
  /// stopped or restarted clock shows nothing.
  void _showRingAfterSlide() {
    _keyToggledId = null;
    _keySlide.duration = _slideDurationOf(context);
    unawaited(_keySlide.forward(from: 0).then((_) => _scheduleShowRing()));
  }

  /// Opens the span, from a toggle until its slide and the frame after it
  /// end, in which a loss of the tree's focus that parks focus on the root
  /// scope is taken back, with [tracked] as the tracked row.
  ///
  /// WORKAROUND: the web engine re-inserts the focused row's element on expand
  /// and the browser blurs it (flutter/flutter#194550); remove when that issue
  /// is fixed in the Flutter version this package requires.
  void _openFocusWindow(String? tracked) {
    _windowTimer?.cancel();
    final window = ++_focusWindow;
    _focusWindowOpen = true;
    _windowTracked = tracked;
    final slide = _slideDurationOf(context);
    _windowTimer = Timer(slide, () {
      // The blur lands in a microtask after the frame that re-inserts the
      // row, so the window outlasts that frame and the microtasks after it.
      SchedulerBinding.instance
        ..addPostFrameCallback((_) {
          Timer.run(() {
            if (window == _focusWindow) _focusWindowOpen = false;
          });
        })
        ..scheduleFrame();
    });
  }

  /// Whether nothing holds focus: it sits on the root scope, not on a widget
  /// or on the scope of a route or dialog that took it.
  static bool _focusIsParked() =>
      FocusManager.instance.primaryFocus == FocusManager.instance.rootScope;

  @override
  Widget build(BuildContext context) {
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumTreeViewMetrics.of(step).rowHeight,
      steps: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
    );
    final metrics = widget.metrics ?? StratumTreeViewMetrics.of(fit.step);
    final height = fit.height ?? metrics.rowHeight;
    final plainExtent = TreeViewRow.extentOf(
      context,
      step: fit.step,
      metrics: metrics,
      height: height,
      hasBottomCaption: false,
    );
    final captionedExtent = TreeViewRow.extentOf(
      context,
      step: fit.step,
      metrics: metrics,
      height: height,
      hasBottomCaption: true,
    );
    final rows = _visibleRows();
    _focusedId = _hasFocus ? _effectiveTrackedId(rows) : null;
    _ringShows = FocusVisibility.instance.value;
    // A touch pointer never hovers, so it needs the button in sight.
    final showExpandButton = switch (defaultTargetPlatform) {
      TargetPlatform.iOS ||
      TargetPlatform.android => StratumTreeExpandButtonMode.always,
      _ => widget.showExpandButton,
    };
    _plainPitch = _pitchOf(plainExtent);
    _captionedPitch = _pitchOf(captionedExtent);
    final empty = widget.nodes.isEmpty;
    // One root shape for every state, so a change of width or of rows never
    // remounts the focus, the scroll view, or the tree sliver below it.
    return SizedBox(
      width: empty ? null : fit.width,
      child: Focus(
        focusNode: _focusNode,
        canRequestFocus: treeEntryId(rows, widget.selectedId) != null,
        onFocusChange: _onFocusChange,
        onKeyEvent: _onKeyEvent,
        child: LayoutBuilder(
          builder: (context, constraints) {
            assert(constraints.hasBoundedHeight, _unboundedHeightMessage);
            if (empty) return const SizedBox.shrink();
            return _scrollView(
              context,
              fit.step,
              metrics,
              plainExtent,
              captionedExtent,
              _levelCapOf(
                context,
                fit.step,
                metrics,
                constraints.maxWidth,
                showExpandButton,
              ),
              showExpandButton,
            );
          },
        ),
      ),
    );
  }

  /// The one level cap of every row, measured again only when the captions,
  /// the icons, the size step, the lengths, the text scale, the theme, the
  /// width, or the place of the expand button change.
  double _levelCapOf(
    BuildContext context,
    WidgetSize step,
    StratumTreeViewMetrics metrics,
    double rowWidth,
    StratumTreeExpandButtonMode showExpandButton,
  ) {
    final key = _LevelCapKey(
      step: step,
      metrics: metrics,
      rowWidth: rowWidth,
      textScaler: MediaQuery.textScalerOf(context),
      theme: StratumTheme.of(context),
      hasIcon: _hasIcon,
      captions: _captions,
      showExpandButton: showExpandButton,
    );
    if (key != _capKey) {
      _cap = TreeViewRow.levelCapOf(
        context,
        step: step,
        metrics: metrics,
        rowWidth: rowWidth,
        hasIcon: _hasIcon,
        showExpandButton: showExpandButton,
        trailingCaptions: _captions,
      );
      _capKey = key;
    }
    return _cap;
  }

  Widget _scrollView(
    BuildContext context,
    WidgetSize step,
    StratumTreeViewMetrics metrics,
    double plainExtent,
    double captionedExtent,
    double levelCap,
    StratumTreeExpandButtonMode showExpandButton,
  ) {
    return CustomScrollViewLayout(
      controller: _scroll,
      focusable: false,
      // Holds the end of the rows in view as they close, on any physics of the
      // theme, which would let the view run past it and spring back.
      physics: const RangeMaintainingScrollPhysics(),
      slivers: [
        // Pads by the media padding above and below, as the layout scroll
        // views do along their axis, so the last row clears a floating bar.
        SliverPadding(
          padding: _rowsInset(),
          // The list node must be the direct parent of each row's node, so
          // the tree wraps no row in an index node of its own.
          sliver: ScrollAxisMediaConsumed(
            axis: Axis.vertical,
            child: SliverSemantics(
              role: SemanticsRole.list,
              container: true,
              sliver: TreeRowSlide(
                key: ObjectKey(_controller),
                tree: _tree,
                controller: _controller,
                animationStyle: _slideStyleOf(context),
                extentOf: (node) => _byId[node.content]?.bottomCaption == null
                    ? _plainPitch
                    : _captionedPitch,
                rowBuilder: (context, node, animationStyle) => _buildRow(
                  context,
                  node,
                  step: step,
                  metrics: metrics,
                  plainExtent: plainExtent,
                  captionedExtent: captionedExtent,
                  levelCap: levelCap,
                  showExpandButton: showExpandButton,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The media padding above and below the rows, which the scroll view pads
  /// them by and [_scrollTo] keeps a tracked row clear of.
  EdgeInsets _rowsInset() => scrollAxisMediaPadding(context, Axis.vertical);

  /// The rows on screen in tree order: a row's children follow it while its
  /// id is in [StratumTreeView.expandedIds].
  List<VisibleRow> _visibleRows() {
    final rows = <VisibleRow>[];
    void visit(List<StratumTreeNode> level, int depth, String? parentId) {
      for (final node in level) {
        final expandable = node.expandable || node.children.isNotEmpty;
        final open = expandable && widget.expandedIds.contains(node.id);
        rows.add(
          VisibleRow(
            id: node.id,
            depth: depth,
            parentId: parentId,
            expandable: expandable,
            expanded: open,
            disabled: node.disabled,
          ),
        );
        if (open) visit(node.children, depth + 1, node.id);
      }
    }

    visit(widget.nodes, 0, null);
    return rows;
  }

  /// The tracked row: the kept id while it is visible and enabled, else where
  /// focus enters.
  String? _effectiveTrackedId(List<VisibleRow> rows) {
    final tracked = _trackedId;
    if (tracked != null &&
        rows.any((row) => row.id == tracked && !row.disabled)) {
      return tracked;
    }
    return treeEntryId(rows, widget.selectedId);
  }

  void _onFocusVisibility() {
    if (mounted && _hasFocus) setState(() {});
  }

  void _onFocusChange(bool hasFocus) {
    final rows = _visibleRows();
    final entry = hasFocus ? _effectiveTrackedId(rows) : null;
    final recover = !hasFocus && _focusWindowOpen && _focusIsParked();
    final isTakenBack = hasFocus && _isTakingFocusBack;
    if (hasFocus) _isTakingFocusBack = false;
    setState(() {
      _hasFocus = hasFocus;
      _trackedId = recover ? _windowTracked : entry;
    });
    if (entry != null) _scrollTo(rows, entry);
    if (recover) {
      _isTakingFocusBack = true;
      _focusNode.requestFocus();
    }
    // Focus taken back after a toggle is no arrival, so it moves no page.
    if (entry != null && !isTakenBack && FocusVisibility.instance.value) {
      _scheduleShowRing();
    }
  }

  /// Scrolls the tree and every scroll view around it, after this frame lays
  /// out, just far enough to show the tracked row, where the ring paints.
  ///
  /// Focus traversal scrolls the page to an edge of the whole tree, which can
  /// leave that row off screen. Calls within one frame scroll once.
  void _scheduleShowRing() {
    if (_isRingRevealPending) return;
    _isRingRevealPending = true;
    // A key that changes nothing draws no frame on its own.
    WidgetsBinding.instance.ensureVisualUpdate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isRingRevealPending = false;
      if (!mounted) return;
      // Checked here, not at scheduling: the focus and the ring can change
      // before this frame ends, and a focus change may still be pending.
      FocusManager.instance.applyFocusChangesIfNeeded();
      if (!_hasFocus || !FocusVisibility.instance.value) return;
      final rows = _visibleRows();
      final tracked = _effectiveTrackedId(rows);
      if (tracked == null) return;
      final row = _scrollTo(rows, tracked);
      // Asked of the tree's own box, so a row that is not built yet shows too.
      // It jumps, as the tree's own scroll does.
      if (row == null) return;
      context.findRenderObject()?.showOnScreen(
        rect: Rect.fromLTWH(0, row.top, context.size!.width, row.height),
      );
    });
  }

  static TreeKey? _treeKeyOf(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.arrowUp => TreeKey.up,
    LogicalKeyboardKey.arrowDown => TreeKey.down,
    LogicalKeyboardKey.arrowRight => TreeKey.inward,
    LogicalKeyboardKey.arrowLeft => TreeKey.outward,
    LogicalKeyboardKey.enter ||
    LogicalKeyboardKey.numpadEnter => TreeKey.select,
    _ => null,
  };

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final key = _treeKeyOf(event.logicalKey);
    final keyboard = HardwareKeyboard.instance;
    if (key == null ||
        event is KeyUpEvent ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    if (event is KeyRepeatEvent && key != TreeKey.up && key != TreeKey.down) {
      return KeyEventResult.handled;
    }
    final rows = _visibleRows();
    final tracked = _effectiveTrackedId(rows);
    if (tracked == null) return KeyEventResult.ignored;
    final action = treeKeyAction(
      rows,
      tracked,
      key,
      rtl: Directionality.of(context) == TextDirection.rtl,
    );
    switch (action) {
      case null:
        break;
      case TreeFocusMove(:final id):
        setState(() => _trackedId = id);
        _scrollTo(rows, id);
      case TreeExpandChange(:final id, :final expand):
        widget.onExpandChanged?.call(id, expand);
        _noteKeyToggle(id);
      case TreeSelect(:final id):
        _activate(id);
        _noteKeyToggle(id);
    }
    // A handled key shows the ring, even one that moves no row.
    _scheduleShowRing();
    return KeyEventResult.handled;
  }

  /// Notes that a key asked the row [id] to open or close, for two frames: an
  /// app that answers does so by then, and a later toggle of the row is its
  /// own.
  void _noteKeyToggle(String id) {
    _keyToggledId = id;
    final toggle = ++_keyToggle;
    final binding = WidgetsBinding.instance;
    binding
      ..addPostFrameCallback((_) {
        binding
          ..addPostFrameCallback((_) {
            // After the toggles this frame applies, which read the note.
            scheduleMicrotask(() {
              if (toggle == _keyToggle) _keyToggledId = null;
            });
          })
          ..scheduleFrame();
      })
      ..ensureVisualUpdate();
  }

  bool _isExpandable(String id) {
    final model = _byId[id]!;
    return model.expandable || model.children.isNotEmpty;
  }

  /// Whether a tap or Enter on the row [id] is a select; otherwise it opens
  /// or closes the row.
  bool _selectsOnActivate(String id) =>
      !_isExpandable(id) ||
      (widget.rowTapAction == StratumTreeRowTapAction.select &&
          widget.onSelected != null);

  /// Whether a tap or Enter on the row [id] has a callback to call.
  bool _canActivate(String id) => _selectsOnActivate(id)
      ? widget.onSelected != null
      : widget.onExpandChanged != null;

  /// What a tap on the row body or Enter does.
  void _activate(String id) {
    setState(() => _trackedId = id);
    if (_selectsOnActivate(id)) {
      widget.onSelected?.call(id);
    } else {
      widget.onExpandChanged?.call(id, !widget.expandedIds.contains(id));
    }
  }

  /// The distance between two rows of painted height [extent]: the row's own
  /// height, or the platform's tap height when that is taller, which the row's
  /// tap surface pads its footprint to.
  static double _pitchOf(double extent) =>
      math.max(extent, TapTargetSize.currentMinimum.height);

  /// Scrolls the least that brings the row [id] fully into the viewport, and
  /// returns where the row then sits in the tree's box, with no width.
  Rect? _scrollTo(List<VisibleRow> rows, String id) {
    if (!_scroll.hasClients) return null;
    final inset = _rowsInset();
    var top = inset.top;
    for (final row in rows) {
      final extent = _byId[row.id]?.bottomCaption == null
          ? _plainPitch
          : _captionedPitch;
      if (row.id == id) {
        final position = _scroll.position;
        _scroll.jumpTo(
          _revealOffset(
            top,
            top + extent,
            inset,
            position,
          ).clamp(position.minScrollExtent, position.maxScrollExtent),
        );
        return Rect.fromLTWH(0, top - position.pixels, 0, extent);
      }
      top += extent;
    }
    return null;
  }

  /// The scroll offset nearest [position]'s that shows the row from [top] to
  /// [bottom], both counted from the start of the scrolled content, whole
  /// between the [inset] top and bottom of the viewport.
  static double _revealOffset(
    double top,
    double bottom,
    EdgeInsets inset,
    ScrollPosition position,
  ) {
    final first = top - inset.top;
    if (first < position.pixels) return first;
    final last = bottom + inset.bottom - position.viewportDimension;
    return math.max(position.pixels, last);
  }

  /// The slide of an open or close: the theme's `fast` level, a jump
  /// under reduced motion.
  AnimationStyle _slideStyleOf(BuildContext context) {
    if (context.reducesMotion) return AnimationStyle.noAnimation;
    return AnimationStyle(
      duration: _slideDurationOf(context),
      curve: context.theme.animation.fast.curve ?? Curves.easeInOutSine,
    );
  }

  /// How long that slide runs: the sliver's own default for a level that names
  /// no duration.
  Duration _slideDurationOf(BuildContext context) => context.reducesMotion
      ? Duration.zero
      : context.theme.animation.fast.duration ??
            TreeSliver.defaultAnimationDuration;

  String _levelText(StratumLabels labels, int level) {
    final custom = widget.levelLabel?.call(level);
    assert(
      custom != '',
      'StratumTreeView.levelLabel must not return an empty text.',
    );
    return custom ?? labels.treeLevelLabel(level);
  }

  String _positionText(StratumLabels labels, int position, int count) {
    final custom = widget.positionLabel?.call(position, count);
    assert(
      custom != '',
      'StratumTreeView.positionLabel must not return an empty text.',
    );
    return custom ?? labels.treePositionLabel(position, count);
  }

  Widget _buildRow(
    BuildContext context,
    TreeSliverNode<Object?> node, {
    required WidgetSize step,
    required StratumTreeViewMetrics metrics,
    required double plainExtent,
    required double captionedExtent,
    required double levelCap,
    required StratumTreeExpandButtonMode showExpandButton,
  }) {
    final id = node.content! as String;
    final model = _byId[id]!;
    final place = _placeOf[id]!;
    final expandable = model.expandable || model.children.isNotEmpty;
    final expanded = widget.expandedIds.contains(id);
    final labels = builtInLabelsOf(context);
    return TreeViewRow(
      // Built by index: the key keeps a row's fill and turn off its successor.
      key: ValueKey(id),
      label: model.label,
      depth: node.depth ?? 0,
      step: step,
      metrics: metrics,
      height: model.bottomCaption == null ? plainExtent : captionedExtent,
      levelCap: levelCap,
      showGuideLines: widget.showGuideLines,
      showExpandButton: showExpandButton,
      treeHasIcon: _hasIcon,
      expandable: expandable,
      expanded: expanded,
      selected: id == widget.selectedId,
      focused: id == _focusedId,
      showsRing: _ringShows,
      onTap: _canActivate(id)
          ? () {
              _keyToggledId = null;
              _activate(id);
            }
          : null,
      onExpandTap: widget.onExpandChanged == null
          ? null
          : () {
              _keyToggledId = null;
              widget.onExpandChanged!(id, !widget.expandedIds.contains(id));
            },
      state: model.disabled ? FullWidgetState.disabled : FullWidgetState.normal,
      loading: model.loading,
      inList: true,
      loadingLabel: model.loading
          ? widget.loadingLabel ?? labels.loadingLabel
          : null,
      levelLabel: _levelText(labels, (node.depth ?? 0) + 1),
      positionLabel: _positionText(labels, place.index + 1, place.count),
      stateLabel: !expandable
          ? null
          : expanded
          ? widget.expandedLabel ?? labels.expanded
          : widget.collapsedLabel ?? labels.collapsed,
      icon: model.icon,
      trailingCaption: model.trailingCaption,
      bottomCaption: model.bottomCaption,
    );
  }
}

/// The distinct trailing captions of [nodes], at any depth.
Set<String> _trailingCaptionsOf(List<StratumTreeNode> nodes) => {
  for (final node in nodes) ...[
    ?node.trailingCaption,
    ..._trailingCaptionsOf(node.children),
  ],
};

/// What the level cap of a tree depends on; two equal keys give one cap.
@immutable
class _LevelCapKey {
  const new({
    required this.step,
    required this.metrics,
    required this.rowWidth,
    required this.textScaler,
    required this.theme,
    required this.hasIcon,
    required this.captions,
    required this.showExpandButton,
  });

  final WidgetSize step;
  final StratumTreeViewMetrics metrics;
  final double rowWidth;
  final TextScaler textScaler;
  final StratumTheme theme;
  final bool hasIcon;
  final Set<String> captions;
  final StratumTreeExpandButtonMode showExpandButton;

  @override
  bool operator ==(Object other) =>
      other is _LevelCapKey &&
      other.step == step &&
      other.metrics == metrics &&
      other.rowWidth == rowWidth &&
      other.textScaler == textScaler &&
      other.theme == theme &&
      other.hasIcon == hasIcon &&
      other.showExpandButton == showExpandButton &&
      setEquals(other.captions, captions);

  @override
  int get hashCode => Object.hash(
    step,
    metrics,
    rowWidth,
    textScaler,
    theme,
    hasIcon,
    showExpandButton,
  );
}

/// Whether any of [nodes], at any depth, has an icon.
bool _anyIcon(List<StratumTreeNode> nodes) =>
    nodes.any((node) => node.icon != null || _anyIcon(node.children));

List<TreeSliverNode<String>> _treeOf(
  List<StratumTreeNode> nodes,
  Set<String> expandedIds,
) => [
  for (final node in nodes)
    TreeSliverNode<String>(
      node.id,
      expanded: expandedIds.contains(node.id),
      children: _treeOf(node.children, expandedIds),
    ),
];

/// Whether [a] and [b] hold the same ids in the same nesting and order.
bool _sameShape(List<StratumTreeNode> a, List<StratumTreeNode> b) {
  if (a.length != b.length) return false;
  for (var index = 0; index < a.length; index++) {
    if (a[index].id != b[index].id ||
        !_sameShape(a[index].children, b[index].children)) {
      return false;
    }
  }
  return true;
}

/// Maps each id to its parent's id, null at the top level.
Map<String, String?> _parentsOf(List<StratumTreeNode> nodes) {
  final parentOf = <String, String?>{};
  void visit(List<StratumTreeNode> level, String? parentId) {
    for (final node in level) {
      parentOf[node.id] = parentId;
      visit(node.children, node.id);
    }
  }

  visit(nodes, null);
  return parentOf;
}

Iterable<TreeSliverNode<String>> _flatten(
  List<TreeSliverNode<String>> nodes,
) sync* {
  for (final node in nodes) {
    yield node;
    yield* _flatten(node.children);
  }
}

/// A node's zero-based index among its siblings and their count.
class _Place {
  const new(this.index, this.count);

  final int index;
  final int count;
}

/// Maps each id to its place among its siblings.
Map<String, _Place> _placesOf(List<StratumTreeNode> nodes) {
  final placeOf = <String, _Place>{};
  void visit(List<StratumTreeNode> level) {
    for (var index = 0; index < level.length; index++) {
      placeOf[level[index].id] = _Place(index, level.length);
      visit(level[index].children);
    }
  }

  visit(nodes);
  return placeOf;
}

/// Maps each id to its node; a debug build stops on an id used twice.
Map<String, StratumTreeNode> _indexOf(List<StratumTreeNode> nodes) {
  final byId = <String, StratumTreeNode>{};
  void visit(List<StratumTreeNode> level) {
    for (final node in level) {
      assert(
        !byId.containsKey(node.id),
        'StratumTreeNode.id "${node.id}" is used by more than one node',
      );
      byId[node.id] = node;
      visit(node.children);
    }
  }

  visit(nodes);
  return byId;
}
