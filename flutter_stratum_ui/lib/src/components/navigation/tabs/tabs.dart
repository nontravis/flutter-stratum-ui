import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_close.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_part.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_indicator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_keys.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_press_guard.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_scroll.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows a bar of tabs, one of which is selected.
///
/// Also called: Tab bar. The bar draws only itself; the Developer places each
/// tab's content.
///
/// A [customWidth] sets the width of the bar in px, in place of the width its
/// direction gives it. A [customHeight] sets the height of each tab in px; its
/// text, padding, and corners take the largest size step that fits it.
/// [metrics] replaces the lengths of the step for this bar, below a custom
/// height.
///
/// With [equalWidth], every tab of a horizontal bar is as wide as its widest
/// tab, and the tabs share a [customWidth] with room to spare.
///
/// A vertical bar is one column wide, and its tabs fill the column; a tab's
/// label wraps inside it. With the icons above the labels the column is
/// narrower, and each icon and label sit centered on the tab.
///
/// A bar whose tabs outgrow it scrolls along its direction and draws no
/// scrollbar.
///
/// The bar is controlled: the Developer owns the list and the index. A tap on
/// a tab calls [onSelected]; a tap on a close button calls [onClose], and then
/// [onSelected] with the index to select in the list without the closed tab.
///
/// ## Use when
///
/// - Switching between views that share one place on screen
///
/// ## Don't use when
///
/// - The views are steps in a fixed order; use a stepper instead
///
/// ## Accessibility
///
/// - Reads the bar as a tab bar and each tab as one tab: its label, its
///   place, its badge, and whether it is selected and enabled
/// - Reads a close button apart from its tab
class StratumTabs extends StratumStatefulWidget {
  /// Creates a tab bar that draws a tab for each of [items].
  const new({
    super.key,
    required this.items,
    required this.selectedIndex,
    this.direction = StratumTabsDirection.horizontal,
    this.iconPosition = StratumTabIconPosition.start,
    this.closeButtonLabel,
    this.positionLabel,
    this.equalWidth = false,
    this.style = StratumTabsStyle.filled,
    super.size,
    super.customWidth,
    super.customHeight,
    this.onSelected,
    this.onClose,
    this.metrics,
  }) : assert(
         selectedIndex >= 0,
         'StratumTabs.selectedIndex must not be negative; a bar always has a '
         'selected tab.',
       ),
       assert(
         closeButtonLabel != '',
         'StratumTabs.closeButtonLabel must not be empty; pass null for the '
         'built-in label.',
       ),
       assert(
         direction != StratumTabsDirection.vertical ||
             style != StratumTabsStyle.underline,
         'A vertical StratumTabs bar takes the filled, outline, or shaded '
         'style, not underline.',
       );

  /// The tabs, in order.
  final List<StratumTabItem> items;

  /// The index of the selected tab.
  ///
  /// A negative index fails an assert in a debug build; an index past the last
  /// tab selects the last one.
  final int selectedIndex;

  /// How the bar draws its tabs and marks the selected one.
  ///
  /// The mark slides to a new selection, except an outline mark, which jumps.
  final StratumTabsStyle style;

  /// Whether every tab of a horizontal bar is as wide as the widest one, and
  /// shares a `customWidth` with room to spare; a vertical bar ignores it.
  final bool equalWidth;

  /// The axis the tabs lie along; a vertical bar stacks them in a column.
  ///
  /// A vertical bar takes no underline style: a debug build fails an assert,
  /// and a release build draws filled.
  final StratumTabsDirection direction;

  /// Where each tab draws its icon: before the label or above it.
  final StratumTabIconPosition iconPosition;

  /// Replaces the lengths of the size step for this bar.
  ///
  /// A vertical bar reads `verticalTabHeight` in place of `height`,
  /// `verticalTabGap` in place of `tabGap`, and `verticalColumnWidth`; for each
  /// that the row leaves null it reads the field of the size step. What a
  /// style binds to a theme token, such as the gap of a filled or shaded
  /// horizontal bar, ignores the override.
  final StratumTabsMetrics? metrics;

  /// Called with a tab's index when the user taps it.
  ///
  /// After a close it gets the index to select in the list without the closed
  /// tab, unless the selection needs no change.
  final ValueChanged<int>? onSelected;

  /// Called with a tab's index in the current list when the user closes it.
  ///
  /// A closable tab acts on its close button only while this is set.
  final ValueChanged<int>? onClose;

  /// The screen-reader label of each close button; null reads the built-in
  /// label of the app's language. Must not be empty.
  final String? closeButtonLabel;

  /// Builds the position text each tab reads, from its place counting from 1
  /// and the number of tabs, such as "tab 2 of 5"; null reads the built-in
  /// text of the app's language. The text must not be empty.
  final String Function(int position, int count)? positionLabel;

  @override
  State<StratumTabs> createState() => _StratumTabsState();
}

/// The thickness of the line along the bottom of an underline bar.
const _hairlineWidth = 1.0;

class _StratumTabsState extends State<StratumTabs>
    with TickerProviderStateMixin {
  late final AnimationController _slide;
  List<GlobalKey> _tabKeys = [];
  final FocusNode _focus = FocusNode(debugLabel: 'StratumTabs');
  final GlobalKey _stripKey = GlobalKey();
  late final TabsPressGuard _pressGuard = TabsPressGuard(
    canScroll: () => _scroll.hasClients && _scroll.position.maxScrollExtent > 0,
  );
  late final TabsScrollController _scroll = TabsScrollController(
    middleOf: _middleOf,
    onRevealDue: _scheduleBarReveal,
  );
  bool _hasFocus = false;
  bool _isRingRevealPending = false;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController.unbounded(
      vsync: this,
      value: _selectedIndexOf(widget).toDouble(),
    );
    FocusVisibility.instance.addListener(_onFocusVisibility);
  }

  @override
  void didUpdateWidget(StratumTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    final resized = oldWidget.items.length != widget.items.length;
    if (resized || _selectedIndexOf(oldWidget) != _selectedIndexOf(widget)) {
      _moveIndicator(jump: resized);
      // A list that only grows or shrinks round the same tab changes the
      // bar's size, which the scroll position answers for, unless the ring
      // shows: a keyboard user must see the focus.
      if (_selectsAnotherTab(oldWidget) ||
          resized && _hasFocus && FocusVisibility.instance.value) {
        _scheduleReveal();
      }
    } else if (widget.style == StratumTabsStyle.outline &&
        oldWidget.style != widget.style) {
      // Ends a slide in flight: an outline mark never lies between two tabs.
      _moveIndicator(jump: true);
    }
  }

  @override
  void dispose() {
    FocusVisibility.instance.removeListener(_onFocusVisibility);
    _slide.dispose();
    _focus.dispose();
    _pressGuard.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Whether the selection moved from the tab [oldWidget] selected to another
  /// one; a list of another length can give the same tab another index, told
  /// by a label that occurs once in each list.
  bool _selectsAnotherTab(StratumTabs oldWidget) {
    final before = _selectedIndexOf(oldWidget);
    final after = _selectedIndexOf(widget);
    if (oldWidget.items.length == widget.items.length) return before != after;
    if (oldWidget.items.isEmpty || widget.items.isEmpty) return true;
    final label = widget.items[after].label;
    bool occursOnce(List<StratumTabItem> items) =>
        items.where((item) => item.label == label).length == 1;
    return oldWidget.items[before].label != label ||
        !occursOnce(oldWidget.items) ||
        !occursOnce(widget.items);
  }

  /// The slide of the indicator and of the scroll to the selected tab: the
  /// theme's `fast` level, a jump under reduced motion.
  AnimationStyle _motionOf(BuildContext context) {
    if (context.reducesMotion) return AnimationStyle.noAnimation;
    final fast = context.theme.animation.fast;
    return AnimationStyle(
      duration: fast.duration ?? Duration.zero,
      curve: fast.curve ?? Curves.easeInOutSine,
    );
  }

  void _moveIndicator({required bool jump}) {
    final target = _selectedIndexOf(widget).toDouble();
    final motion = _motionOf(context);
    final duration = motion.duration ?? Duration.zero;
    final isOutline = widget.style == StratumTabsStyle.outline;
    if (jump || isOutline || duration == Duration.zero) {
      _slide.value = target;
      return;
    }
    _slide.animateTo(target, duration: duration, curve: motion.curve!);
  }

  /// Shows the selected tab after it moves: in the page too while the focus
  /// ring shows, else in the bar's own scroll view alone.
  void _scheduleReveal() {
    if (_hasFocus && FocusVisibility.instance.value) {
      _scheduleShowRing();
    } else {
      _scheduleBarReveal();
    }
  }

  /// Scrolls the bar, after this frame lays out, to bring the selected tab to
  /// its middle; the page around it never moves.
  void _scheduleBarReveal() {
    // A bar the person lets go of draws no frame on its own.
    WidgetsBinding.instance.ensureVisualUpdate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _revealInBar();
    });
  }

  /// The offset that puts the selected tab in the middle of [position], from
  /// what the strip laid out; null before it has the tab.
  double? _middleOf(ScrollPosition position) {
    final strip = _stripKey.currentContext?.findRenderObject();
    final selected = _selectedIndexOf(widget);
    if (strip is! RenderTabsStrip || selected >= strip.paintedRects.length) {
      return null;
    }
    final center = strip.paintedRects[selected].center;
    final along = switch (position.axisDirection) {
      AxisDirection.down => center.dy,
      AxisDirection.up => strip.laidOutSize.height - center.dy,
      AxisDirection.right => center.dx,
      AxisDirection.left => strip.laidOutSize.width - center.dx,
    };
    return along - position.viewportDimension / 2;
  }

  /// Brings the selected tab to the middle of a bar that scrolls, as far as
  /// the bar's two ends allow. With [inPage], the scroll views around the bar
  /// also show that tab, where the bar's scroll leaves it.
  void _revealInBar({bool inPage = false}) {
    final selected = _selectedIndexOf(widget);
    final tab = selected < _tabKeys.length
        ? _tabKeys[selected].currentContext
        : null;
    final object = tab?.findRenderObject();
    if (tab == null || object == null || !tab.mounted) return;
    final viewport = RenderAbstractViewport.maybeOf(object);
    final position = _scroll.hasClients ? _scroll.position : null;
    if (viewport == null || position is! TabsScrollPosition) return;
    final middle = _middleOf(position);
    if (middle == null) return;
    final offset = clampDouble(
      middle,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final motion = _motionOf(context);
    final duration = motion.duration ?? Duration.zero;
    final curve = motion.curve ?? Curves.easeInOutSine;
    if (inPage) {
      final now = MatrixUtils.transformRect(
        object.getTransformTo(viewport),
        object.paintBounds,
      );
      final shift = position.pixels - offset;
      // Asked of the viewport itself, so the bar's own offset stays put.
      viewport.showOnScreen(
        rect: now.shift(switch (position.axisDirection) {
          AxisDirection.down => Offset(0, shift),
          AxisDirection.up => Offset(0, -shift),
          AxisDirection.right => Offset(shift, 0),
          AxisDirection.left => Offset(-shift, 0),
        }),
        duration: duration,
        curve: curve,
      );
    }
    position.place(offset, duration: duration, curve: curve);
    // A scroll by code shuts the tabs to the pointer until it ends, which
    // would drop the next click of a person walking along the bar.
    position.context.setIgnorePointer(false);
  }

  void _onFocusChange(bool hasFocus) {
    setState(() => _hasFocus = hasFocus);
    if (hasFocus && FocusVisibility.instance.value) _scheduleShowRing();
  }

  /// Scrolls the bar and every scroll view around it, after this frame lays
  /// out, to show the selected tab, where the ring paints.
  ///
  /// Focus traversal scrolls the page to an edge of the whole bar, which can
  /// leave that tab off screen. Calls within one frame scroll once.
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
      _revealInBar(inPage: _hasFocus && FocusVisibility.instance.value);
    });
  }

  /// Closes the tab at [index]: calls `onClose`, then `onSelected` with the
  /// index [selectedIndexAfterClose] names. Closing the selected tab moves the
  /// bar's focus onto the new selection once the list has rebuilt; a bar
  /// whose focus sat on a shifted selected tab keeps it there.
  void closeTab(int index) {
    final selected = _selectedIndexOf(widget);
    final next = selectedIndexAfterClose(
      closed: index,
      selected: selected,
      enabled: [for (final item in widget.items) !item.disabled],
    );
    widget.onClose?.call(index);
    if (next == null) return;
    widget.onSelected?.call(next);
    if (index != selected) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  void _onFocusVisibility() {
    if (mounted && _hasFocus) setState(() {});
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final result = event.logicalKey == LogicalKeyboardKey.delete
        ? _onDelete(event)
        : _onMoveKey(event.logicalKey);
    // A handled key shows the ring, even one that moves no selection.
    if (result == KeyEventResult.handled) _scheduleShowRing();
    return result;
  }

  KeyEventResult _onMoveKey(LogicalKeyboardKey key) {
    final vertical = widget.direction == StratumTabsDirection.vertical;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (previous, next) = vertical
        ? (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown)
        : rtl
        ? (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft)
        : (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight);
    final move = key == previous
        ? TabKey.previous
        : key == next
        ? TabKey.next
        : key == LogicalKeyboardKey.home
        ? TabKey.first
        : key == LogicalKeyboardKey.end
        ? TabKey.last
        : null;
    if (move == null) return KeyEventResult.ignored;
    final target = nextTabIndex(
      [for (final item in widget.items) !item.disabled],
      _selectedIndexOf(widget),
      move,
    );
    if (target != null) widget.onSelected?.call(target);
    return KeyEventResult.handled;
  }

  /// Closes the selected tab through [closeTab], the path its close button
  /// takes, when the tab is closable and the bar has an `onClose`; a held key
  /// closes one tab.
  KeyEventResult _onDelete(KeyEvent event) {
    final target = TabPart.closeTargetOf(
      widget.items,
      _selectedIndexOf(widget),
      widget.iconPosition,
      hasOnClose: widget.onClose != null,
    );
    if (target == null) return KeyEventResult.ignored;
    if (event is KeyDownEvent) closeTab(target);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final style = TabPart.styleFor(widget.direction, widget.style);
    final vertical = widget.direction == StratumTabsDirection.vertical;
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) {
        final metrics = StratumTabsMetrics.of(step, style, widget.iconPosition);
        return (vertical ? metrics.verticalTabHeight : null) ?? metrics.height;
      },
      steps: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
    );
    final metrics = _metricsOf(
      StratumTabsMetrics.of(fit.step, style, widget.iconPosition),
    );
    final theme = StratumTheme.of(context);
    final count = widget.items.length;
    final selected = _selectedIndexOf(widget);
    if (_tabKeys.length != count) {
      _tabKeys = [
        for (var i = 0; i < count; i++)
          if (i < _tabKeys.length) _tabKeys[i] else GlobalKey(),
      ];
    }
    final onSelected = widget.onSelected;
    final onClose = widget.onClose;
    final ringShows = _hasFocus && FocusVisibility.instance.value;
    final axis = widget.direction == StratumTabsDirection.vertical
        ? Axis.vertical
        : Axis.horizontal;
    final labels = builtInLabelsOf(context);
    final closeLabel = widget.closeButtonLabel ?? labels.closeButtonLabel;
    final positions = [
      for (var i = 0; i < count; i++) _positionLabelOf(labels, i, count),
    ];
    assert(
      _firstUnlabelledIndex == null,
      'StratumTabs.items[$_firstUnlabelledIndex] hides its label, so it needs '
      'a semanticsLabel.',
    );
    assert(
      _firstIconTopPartIndex == null,
      'StratumTabs.items[$_firstIconTopPartIndex] sets a badge or closable, '
      'which a tab with iconPosition top does not draw.',
    );
    assert(
      _firstIconlessIndex == null,
      'StratumTabs.items[$_firstIconlessIndex] hides its label, so it needs '
      'an icon.',
    );
    final columnWidth =
        fit.width ?? (vertical ? metrics.verticalColumnWidth : null);
    final modalShape = ModalShapeScope.maybeOf(context);
    // One root shape whatever the width: a width that comes and goes would
    // remount the scroll view and lose its offset. Inside a modal layout the
    // track measures its own box, so its fill bends where it paints.
    Widget sized(Widget bar) => ContainerLayout(
      style: WidgetStyle(width: columnWidth),
      child: modalShape == null
          ? bar
          : BentRadius(scope: modalShape, child: bar),
    );
    // The same Focus stays mounted while the list is empty, so its focus loss
    // reaches the handler and no ring outlives the tabs.
    return Focus(
      focusNode: _focus,
      canRequestFocus: widget.items.any((item) => !item.disabled),
      onFocusChange: _onFocusChange,
      onKeyEvent: _onKeyEvent,
      child: widget.items.isEmpty
          ? const SizedBox.shrink()
          : sized(
              TabsTrack(
                axis: axis,
                inset: _trackInsetOf(theme, style),
                decoration: _trackDecorationOf(
                  theme,
                  fit.step,
                  style,
                  vertical,
                ),
                // The scroll view takes no Tab stop: the bar's one Focus is
                // the stop. It scrolls only while the tabs outgrow the bar.
                child: TabsRoom(
                  shared: widget.equalWidth && !vertical && columnWidth != null,
                  child: ScrollViewBox(
                    focusable: false,
                    controller: _scroll,
                    axis: axis,
                    // A scrollbar would lie over the tabs and their marks.
                    showScrollbar: false,
                    builder: (context, controller, padding) =>
                        SingleChildScrollView(
                          scrollDirection: axis,
                          controller: controller,
                          child: Semantics(
                            container: true,
                            role: onSelected == null
                                ? SemanticsRole.none
                                : SemanticsRole.tabBar,
                            child: Listener(
                              onPointerDown: _pressGuard.addPointer,
                              child: TabsStrip(
                                key: _stripKey,
                                axis: axis,
                                equalWidth: widget.equalWidth,
                                gap: _tabGapOf(
                                  theme,
                                  fit.step,
                                  metrics,
                                  style,
                                  vertical: vertical,
                                ),
                                position: _slide,
                                indicator: AnimatedBuilder(
                                  animation: _slide,
                                  builder: (context, _) => TabsIndicator(
                                    tabsStyle: style,
                                    step: fit.step,
                                    metrics: metrics,
                                    position: _slide.value
                                        .clamp(0, count - 1)
                                        .toDouble(),
                                    count: count,
                                    direction: widget.direction,
                                  ),
                                ),
                                tabs: [
                                  for (final (index, item)
                                      in widget.items.indexed)
                                    CloseHitRedirect(
                                      child: TabPart(
                                        key: _tabKeys[index],
                                        label: item.label,
                                        step: fit.step,
                                        tabsStyle: style,
                                        iconPosition: widget.iconPosition,
                                        direction: widget.direction,
                                        metrics: metrics,
                                        index: index,
                                        count: count,
                                        positionLabel: positions[index],
                                        height: fit.height,
                                        selected: index == selected,
                                        focused: ringShows && index == selected,
                                        closable: item.closable,
                                        showLabel: item.showLabel,
                                        semanticsLabel: item.semanticsLabel,
                                        badge: item.badge,
                                        icon: item.icon,
                                        state: item.disabled
                                            ? FullWidgetState.disabled
                                            : FullWidgetState.normal,
                                        onTap: onSelected == null
                                            ? null
                                            : () {
                                                if (index != selected) {
                                                  _pressGuard.tabSelected();
                                                }
                                                onSelected(index);
                                              },
                                        onClose: onClose == null
                                            ? null
                                            : () => closeTab(index),
                                        closeLabel: closeLabel,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                  ),
                ),
              ),
            ),
    );
  }

  /// The lengths this bar draws: the Developer's `metrics`, where set, with
  /// each vertical field it leaves null read from [stepMetrics].
  StratumTabsMetrics _metricsOf(StratumTabsMetrics stepMetrics) {
    final given = widget.metrics;
    if (given == null) return stepMetrics;
    return given.copyWith(
      verticalColumnWidth:
          given.verticalColumnWidth ?? stepMetrics.verticalColumnWidth,
      verticalTabHeight:
          given.verticalTabHeight ?? stepMetrics.verticalTabHeight,
      verticalTabGap: given.verticalTabGap ?? stepMetrics.verticalTabGap,
    );
  }

  /// The index of the first tab that hides its label and sets no
  /// `semanticsLabel`, or null when every tab has a reading label.
  int? get _firstUnlabelledIndex {
    for (final (index, item) in widget.items.indexed) {
      if (!item.showLabel && item.semanticsLabel == null) return index;
    }
    return null;
  }

  /// The index of the first tab that sets a badge or closable while the icons
  /// sit on top, or null when none does.
  int? get _firstIconTopPartIndex {
    if (TabPart.takesBadgeAndClose(widget.iconPosition)) return null;
    for (final (index, item) in widget.items.indexed) {
      if (item.badge != null || item.closable) return index;
    }
    return null;
  }

  /// The index of the first tab that hides its label and has no icon, which
  /// would draw nothing, or null when every such tab has an icon.
  int? get _firstIconlessIndex {
    for (final (index, item) in widget.items.indexed) {
      if (!item.showLabel && item.icon == null) return index;
    }
    return null;
  }

  /// The position text of the tab at [index] of [count]: the Developer's
  /// builder when set, else the built-in text.
  String _positionLabelOf(StratumLabels labels, int index, int count) {
    final text =
        widget.positionLabel?.call(index + 1, count) ??
        labels.tabPositionLabel(index + 1, count);
    assert(
      text.isNotEmpty,
      'StratumTabs.positionLabel must not return an empty text.',
    );
    return text;
  }

  /// What the track paints: the fill and rounded corners of a filled bar, the
  /// line along the bottom of an underline bar, else none.
  BoxDecoration? _trackDecorationOf(
    StratumTheme theme,
    WidgetSize step,
    StratumTabsStyle style,
    bool vertical,
  ) => switch (style) {
    StratumTabsStyle.filled => BoxDecoration(
      color: theme.color.background.control.inputShaded,
      borderRadius: BorderRadius.circular(
        _trackRadiusOf(theme, step, vertical: vertical),
      ),
    ),
    StratumTabsStyle.underline => BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: theme.color.border.defaults.normal,
          width: _hairlineWidth,
        ),
      ),
    ),
    _ => null,
  };

  /// The space the track paints around the boxes the tabs paint: the filled
  /// track's padding, and the underline track's hairline below them.
  static EdgeInsets _trackInsetOf(StratumTheme theme, StratumTabsStyle style) =>
      switch (style) {
        StratumTabsStyle.filled => EdgeInsets.all(theme.space.xs4),
        StratumTabsStyle.underline => const EdgeInsets.only(
          bottom: _hairlineWidth,
        ),
        _ => EdgeInsets.zero,
      };

  /// The corner radius of the filled track at [step]: `radius.lg` at small,
  /// `radius.xl` at medium and large, and for a vertical bar `radius.md`
  /// at small and `radius.lg` above; the undrawn sizes take the nearest.
  static double _trackRadiusOf(
    StratumTheme theme,
    WidgetSize step, {
    required bool vertical,
  }) {
    final small = switch (step) {
      WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => true,
      WidgetSize.medium ||
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => false,
    };
    if (vertical) return small ? theme.radius.md : theme.radius.lg;
    return small ? theme.radius.lg : theme.radius.xl;
  }

  /// The space between two tabs of a vertical bar: `metrics.verticalTabGap`,
  /// else `space.5xs`; of a horizontal bar: `space.2xs` at large, `space.3xs`
  /// at medium, and `space.4xs` at small for a filled or shaded bar, else
  /// `metrics.tabGap`.
  double _tabGapOf(
    StratumTheme theme,
    WidgetSize step,
    StratumTabsMetrics metrics,
    StratumTabsStyle style, {
    required bool vertical,
  }) {
    if (vertical) return metrics.verticalTabGap ?? theme.space.xs5;
    return switch (style) {
      StratumTabsStyle.filled || StratumTabsStyle.shaded => switch (step) {
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => theme.space.xs2,
        WidgetSize.medium => theme.space.xs3,
        WidgetSize.small ||
        WidgetSize.tiny ||
        WidgetSize.extraTiny => theme.space.xs4,
      },
      _ => metrics.tabGap,
    };
  }

  static int _selectedIndexOf(StratumTabs tabs) => tabs.items.isEmpty
      ? 0
      : tabs.selectedIndex.clamp(0, tabs.items.length - 1);
}
