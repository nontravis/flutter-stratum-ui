import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal, setEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_safe_area.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_host_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_placement.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_compare_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

/// The [text] pinned to an item in its [box] on the plot, x from the start
/// side; a null box for words that hide.
@internal
@immutable
class ChartPinnedWords {
  const new({required this.text, required this.box});

  final String text;
  final Rect? box;
}

/// What lies around a plot that is a part of a chart's box.
@internal
@immutable
class ChartCardSurroundings {
  const new({required this.chartBox, required this.pinnedAt});

  /// The box of the whole chart, laid out by the time a card is placed.
  final ValueGetter<RenderBox> chartBox;

  /// The words pinned to the item whose mark stands at `x`, from the start
  /// side, on a plot of the size given.
  final List<ChartPinnedWords> Function(double x, Size size) pinnedAt;
}

/// Shows a card for the item [reader] names, over everything on the page, by
/// [child], the plot.
///
/// The card fades on the theme's fast level and jumps from item to item. It
/// takes no pointer and no focus and adds no semantics. It hides while a scroll
/// view keeps the item out of sight, and with no [Overlay] above it never
/// shows.
///
/// While the card, or [child] for an item it names itself, names what this
/// chart's own input reads, the reading counts as an open tooltip: Escape or
/// another tooltip clears it.
///
/// Internal: no barrel exports this file.
@internal
class ChartCardHost extends StatefulWidget {
  const new({
    super.key,
    required this.reader,
    required this.tooltip,
    required this.headOf,
    required this.wordValue,
    required this.placeOf,
    required this.anchorOf,
    required this.gap,
    this.markColorOf,
    this.surroundings,
    this.namesItem,
    required this.child,
    this.themeMode,
  });

  final ChartReader reader;

  /// What the card shows, or null for no card.
  final StratumChartTooltip? tooltip;

  /// The first line of the card, or null for none.
  final String? Function(StratumChartHit hit) headOf;
  final String Function(num value) wordValue;
  final ChartCardPlace Function(ChartReadSource source) placeOf;

  /// Where the mark of an item stands on a plot of the size given, x from the
  /// start side.
  final Rect Function(int index, Size plot) anchorOf;

  /// The room between the mark and a card beside it.
  final double gap;

  /// The color of an item's mark in the card, or null for the color each of its
  /// values has.
  final Color Function(BuildContext context, int index)? markColorOf;

  /// Null when [child] is the whole chart.
  final ChartCardSurroundings? surroundings;

  /// Whether [child] names the item itself, as the center of a pie does, so no
  /// card shows for it; null for a [child] that names none. It runs only while
  /// widgets build, as it may ask a builder of the app.
  final bool Function(BuildContext context, StratumChartHit hit)? namesItem;
  final ThemeMode? themeMode;
  final Widget child;

  @override
  State<ChartCardHost> createState() => _ChartCardHostState();
}

class _ChartCardHostState extends State<ChartCardHost> {
  final OverlayPortalController _portal = OverlayPortalController();
  final ValueNotifier<bool> _isOpen = ValueNotifier<bool>(false);

  /// The last card shown, which stays as it is while it fades out.
  _ShownCard? _shown;

  /// The last item [ChartCardHost.namesItem] was asked about, and its answer.
  StratumChartHit? _askedHit;
  bool _isNamedInside = false;

  /// Counts this host's builds, so the card builds again with its chart while
  /// a scroll that only moves it builds nothing.
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    widget.reader.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.reader.entry.attach(context);
  }

  @override
  void didUpdateWidget(ChartCardHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.reader, widget.reader)) {
      oldWidget.reader
        ..removeListener(_sync)
        ..entry.detach(context);
      widget.reader
        ..addListener(_sync)
        ..entry.attach(context);
    }
  }

  @override
  void dispose() {
    widget.reader
      ..removeListener(_sync)
      ..entry.detach(context);
    _isOpen.dispose();
    super.dispose();
  }

  /// The item the card names, or null for none.
  StratumChartHit? get _cardHit =>
      widget.tooltip == null || _isNamedInside ? null : widget.reader.shownHit;

  /// Whether the next build is still to ask who names the item shown.
  bool get _isUnasked {
    final hit = widget.reader.shownHit;
    return widget.namesItem != null && hit != null && hit != _askedHit;
  }

  void _askWhoNames(BuildContext context) {
    final hit = widget.reader.shownHit;
    _askedHit = hit;
    _isNamedInside =
        hit != null && (widget.namesItem?.call(context, hit) ?? false);
    _syncAfterFrame();
  }

  /// Whether the reading counts as open while the card [isOpen] or not.
  bool _isEntryOpen({required bool isOpen}) {
    final ChartReader(:isOwnReading, :shownHit) = widget.reader;
    return isOwnReading && (isOpen || shownHit != null && _isNamedInside);
  }

  /// A portal cannot open or close while widgets build.
  void _syncAfterFrame() {
    final isOpen = _isOpen.value;
    if ((_cardHit != null) == isOpen &&
        _isEntryOpen(isOpen: isOpen) == widget.reader.entry.isOpen) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
  }

  /// Leaves all as it is for an item not asked about yet, whose build syncs
  /// again.
  void _sync() {
    if (_isUnasked) return;
    final isOpen = _cardHit != null && Overlay.maybeOf(context) != null;
    if (isOpen && !_portal.isShowing) _portal.show();
    _isOpen.value = isOpen;
    widget.reader.entry.isOpen = _isEntryOpen(isOpen: isOpen);
  }

  void _hideWhenGone() {
    if (_isOpen.value) return;
    _portal.hide();
    _shown = null;
  }

  /// The card of the item read now on a plot of [size], else the last one.
  _ShownCard? _cardOn(Size size) {
    final ChartCardHost(:reader, :tooltip) = widget;
    final index = reader.shownIndex;
    final hit = _isUnasked ? null : _cardHit;
    if (tooltip == null || index == null || hit == null) return _shown;
    final anchor = widget.anchorOf(index, size);
    return _shown = _ShownCard(
      hit: hit,
      tooltip: tooltip,
      markColor: widget.markColorOf?.call(context, index),
      head: widget.headOf(hit),
      place: widget.placeOf(reader.value.source),
      anchor: chartMirrored(context, anchor, size),
      pinned: _pinnedAt(anchor.left, size),
    );
  }

  List<ChartPinnedWords> _pinnedAt(double x, Size size) => [
    for (final ChartPinnedWords(:text, :box)
        in widget.surroundings?.pinnedAt(x, size) ?? const [])
      ChartPinnedWords(
        text: text,
        box: box == null ? null : chartMirrored(context, box, size),
      ),
  ];

  Widget _buildOverlay(BuildContext context, OverlayChildLayoutInfo info) {
    if (info.childPaintTransform.determinant() == 0) {
      return const SizedBox.shrink();
    }
    return TooltipHostBoundary(
      child: OverlayWindowSizeScope(
        child: OverlaySafeArea(
          overlaySize: info.overlaySize,
          builder: (context, safeArea) => ListenableBuilder(
            listenable: widget.reader,
            builder: (context, _) => _buildCard(context, info, safeArea),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    OverlayChildLayoutInfo info,
    Rect safeArea,
  ) {
    final card = _cardOn(info.childSize);
    final plot = this.context.findRenderObject()! as RenderBox;
    if (card == null || !_isInSight(plot, card.anchor)) {
      return const SizedBox.shrink();
    }
    Rect inOverlay(Rect box) =>
        MatrixUtils.transformRect(info.childPaintTransform, box);
    return RepaintBoundary(
      child: _CardLayout(
        card: card,
        revision: _revision,
        geometry: _CardGeometry(
          place: card.place,
          chart: inOverlay(_chartOn(plot)),
          plot: inOverlay(Offset.zero & info.childSize),
          anchor: inOverlay(card.anchor),
          safeArea: safeArea,
          gap: widget.gap,
          minWidth: chartCardMinWidth(context, widget.themeMode),
          pinned: [
            for (final ChartPinnedWords(:box) in card.pinned)
              if (box == null) null else inOverlay(box),
          ],
          isRtl: Directionality.of(context) == TextDirection.rtl,
        ),
        content: (context, covered) => OverlayFade(
          isOpen: _isOpen,
          kind: OverlayKind.menu,
          onGone: _hideWhenGone,
          child: IgnorePointer(
            child: ExcludeFocus(
              child: ExcludeSemantics(
                child: ChartCard(
                  hit: card.hit,
                  tooltip: card.tooltip,
                  wordValue: widget.wordValue,
                  markColor: card.markColor,
                  head: card.head,
                  pinnedWords: card.wordsToTell(covered),
                  themeMode: widget.themeMode,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The box of the whole chart, in the space of [plot].
  Rect _chartOn(RenderBox plot) {
    final chart = widget.surroundings?.chartBox();
    if (chart == null) return Offset.zero & plot.size;
    return -plot.localToGlobal(Offset.zero, ancestor: chart) & chart.size;
  }

  @override
  Widget build(BuildContext context) {
    _revision++;
    final namesItem = widget.namesItem;
    if (namesItem == null) _askWhoNames(context);
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _portal,
      overlayChildBuilder: _buildOverlay,
      // A build per item lays out and paints the whole frame around the plot.
      child: namesItem == null
          ? widget.child
          : ListenableBuilder(
              listenable: widget.reader,
              builder: (context, child) {
                _askWhoNames(context);
                return child!;
              },
              child: widget.child,
            ),
    );
  }
}

/// Whether some of [box], in the space of [from], shows through every scroll
/// view and clip above it.
bool _isInSight(RenderObject from, Rect box) {
  var visible = box;
  var child = from;
  for (var parent = from.parent; parent != null; parent = parent.parent) {
    final toParent = Matrix4.identity();
    parent.applyPaintTransform(child, toParent);
    visible = MatrixUtils.transformRect(toParent, visible);
    if (parent.describeApproximatePaintClip(child) case final clip?) {
      visible = visible.intersect(clip);
      // A line's anchor has no width of its own.
      if (visible.width < 0 || visible.height <= 0) return false;
    }
    child = parent;
  }
  return true;
}

/// One item's card and where its mark stands on the plot, x from the left.
@immutable
class _ShownCard {
  const new({
    required this.hit,
    required this.tooltip,
    required this.markColor,
    required this.head,
    required this.place,
    required this.anchor,
    required this.pinned,
  });

  final StratumChartHit hit;
  final StratumChartTooltip tooltip;
  final Color? markColor;
  final String? head;
  final ChartCardPlace place;
  final Rect anchor;
  final List<ChartPinnedWords> pinned;

  /// The pinned words the chart hides, and those at [covered], which the card
  /// stands over.
  List<String> wordsToTell(Set<int> covered) => [
    for (final (index, words) in pinned.indexed)
      if (words.box == null || covered.contains(index)) words.text,
  ];
}

/// Everything that decides where a card stands, in the overlay's space.
@immutable
class _CardGeometry {
  const new({
    required this.place,
    required this.chart,
    required this.plot,
    required this.anchor,
    required this.safeArea,
    required this.gap,
    required this.minWidth,
    required this.pinned,
    required this.isRtl,
  });

  final ChartCardPlace place;
  final Rect chart;
  final Rect plot;
  final Rect anchor;
  final Rect safeArea;
  final double gap;
  final double minWidth;

  /// The boxes of the card's pinned words, null for those that hide.
  final List<Rect?> pinned;
  final bool isRtl;

  /// As wide as the chart at most, and never too narrow for the least width.
  BoxConstraints get constraints => BoxConstraints(
    maxWidth: math.max(
      0,
      math.min(safeArea.width, math.max(chart.width, minWidth)),
    ),
  );

  Offset originOf(Size card) => placeChartCard(
    place: place,
    chart: chart,
    plot: plot,
    anchor: anchor,
    card: card,
    safeArea: safeArea,
    gap: gap,
    pinned: pinned.nonNulls.fold(
      null,
      (all, box) => all?.expandToInclude(box) ?? box,
    ),
    isRtl: isRtl,
  );

  Set<int> pinnedUnder(Rect card) => {
    for (final (index, box) in pinned.indexed)
      if (box != null && card.overlaps(box)) index,
  };
}

/// Places its card, and builds it again with the pinned words it covers.
///
/// Whether it covers them needs its laid-out size, and the words it then tells
/// make it taller, never clear of them.
class _CardLayout extends AbstractLayoutBuilder<Set<int>> {
  const new({
    required this.card,
    required this.revision,
    required this.geometry,
    required this.content,
  });

  final _ShownCard card;
  final int revision;
  final _CardGeometry geometry;
  final Widget Function(BuildContext context, Set<int> covered) content;

  @override
  Widget Function(BuildContext context, Set<int> covered) get builder =>
      content;

  @override
  bool updateShouldRebuild(_CardLayout oldWidget) =>
      oldWidget.revision != revision || oldWidget.card.hit != card.hit;

  @override
  RenderAbstractLayoutBuilderMixin<Set<int>, RenderObject> createRenderObject(
    BuildContext context,
  ) => _RenderCardLayout(geometry, card.hit);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCardLayout renderObject,
  ) => renderObject
    ..hit = card.hit
    ..geometry = geometry;
}

class _RenderCardLayout extends RenderShiftedBox
    with
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<Set<int>, RenderBox> {
  new(this._geometry, this._hit) : super(null);

  _CardGeometry _geometry;
  StratumChartHit _hit;

  /// Which pinned words the card stands over.
  Set<int> _covered = const {};

  /// Another item has pinned words of its own.
  set hit(StratumChartHit value) {
    if (value == _hit) return;
    _hit = value;
    _covered = const {};
  }

  set geometry(_CardGeometry value) {
    _geometry = value;
    markNeedsLayout();
  }

  @override
  @protected
  Set<int> get layoutInfo => _covered;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performResize() => size = constraints.biggest;

  @override
  void performLayout() {
    // It starts from the words told last, so a card that only moves builds
    // nothing. A card that drops words may cover them again, hence twice.
    var card = _layOut();
    for (var pass = 0; pass < 2; pass++) {
      final covered = _geometry.pinnedUnder(card);
      if (setEquals(covered, _covered)) break;
      _covered = covered;
      card = _layOut();
    }
    (child!.parentData! as BoxParentData).offset = card.topLeft;
  }

  Rect _layOut() {
    runLayoutCallback();
    child!.layout(_geometry.constraints, parentUsesSize: true);
    return _geometry.originOf(child!.size) & child!.size;
  }
}
