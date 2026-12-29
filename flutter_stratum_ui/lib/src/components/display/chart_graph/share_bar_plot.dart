import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_layer.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_shade.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_widths.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The most the selected part reaches past its row above and below.
const double _selectedReach = 2;

/// The parts of a share bar over their reading nodes; it fills its parent.
///
/// It draws any number of parts. The parts move to new shares by [motion],
/// but a new parent width, or parts and rows of another shape, show at once.
/// While [reader] reads a part or has one selected, it stays lit with those it
/// belongs to and those it holds, and the others fade; the selected part draws
/// past its row, and past the bar's own box.
@internal
class ShareBarPlot extends StatefulWidget {
  const new({
    super.key,
    required this.map,
    required this.reader,
    required this.format,
    required this.radius,
    required this.motion,
    this.readerLabel,
  });

  /// Holds one part at least.
  final ShareReadMap map;
  final ChartReader reader;
  final ChartReadFormat format;

  /// The corner radius of a part.
  final double radius;
  final ChartMotion motion;

  /// The name of the node that steps through the parts, or null for the
  /// built-in one.
  final String? readerLabel;

  @override
  State<ShareBarPlot> createState() => _ShareBarPlotState();
}

class _ShareBarPlotState extends State<ShareBarPlot> {
  /// The end of the tween, which compares by identity: a rebuild with equal
  /// shares keeps this list, so a running move does not start over.
  late List<double> _shares;

  /// The end of the fade, kept as [_shares] is.
  List<double> _opacities = const [];

  @override
  void initState() {
    super.initState();
    _shares = _sharesNow();
  }

  @override
  void didUpdateWidget(ShareBarPlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shares = _sharesNow();
    if (!listEquals(shares, _shares)) _shares = shares;
  }

  @override
  Widget build(BuildContext context) {
    final ShareBarPlot(:map, :reader) = widget;
    final wordsOf = chartShareWording(widget.format, builtInLocaleOf(context));
    return StackLayout(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: ChartViewBuilder(
            reader: reader,
            valueOf: (view) => view,
            builder: _buildParts,
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) => ChartReadingOverlay(
            reader: reader,
            readerNode: reader.isStop ? _readerNode(wordsOf) : null,
            nodes: chartShareNodes(
              items: map.items,
              rects: _boxesAt(constraints.biggest),
              wordsOf: wordsOf,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildParts(BuildContext context, ChartReadView view) {
    final colors = [
      for (final item in widget.map.items) chartItemColorOf(context, item),
    ];
    final fade = chartFadeMotion(context, StratumTheme.of(context).animation);
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;
    final opacities = _opacitiesFor(view);
    if (!listEquals(opacities, _opacities)) _opacities = opacities;
    return TweenAnimationBuilder<List<double>>(
      key: ValueKey(_shape),
      tween: _ListTween(end: _shares),
      duration: widget.motion.duration,
      curve: widget.motion.curve,
      builder: (context, shares, _) => TweenAnimationBuilder<List<double>>(
        tween: _ListTween(end: _opacities),
        duration: fade.duration,
        curve: fade.curve,
        builder: (context, opacities, _) => CustomPaint(
          painter: _PartsPainter(
            map: widget.map,
            shares: shares,
            colors: [
              for (final (index, color) in colors.indexed)
                color.withValues(alpha: color.a * opacities[index]),
            ],
            selected: view.selected,
            radius: widget.radius,
            isRightToLeft: isRightToLeft,
          ),
        ),
      ),
    );
  }

  /// The selected part decides what is lit only while none is read.
  List<double> _opacitiesFor(ChartReadView view) {
    final marked = {?view.read, ?view.cursor};
    final leading = marked.isEmpty ? {?view.selected} : marked;
    final lit = {
      for (final index in leading) ...widget.map.levels.litBy(index),
    };
    return [
      for (var index = 0; index < widget.map.count; index++)
        if (lit.isEmpty || lit.contains(index)) 1 else chartFadedOpacity,
    ];
  }

  Widget _readerNode(String Function(ChartLevelItem item) wordsOf) {
    final ShareBarPlot(:map, :format) = widget;
    return ChartReaderNode(
      reader: widget.reader,
      label: widget.readerLabel ?? format.labels.chartReaderLabel,
      restingValue: chartItemsText(
        format,
        map.items.first.names.last,
        map.items.last.names.last,
      ),
      wordsOf: (index) => wordsOf(map.items[index]),
    );
  }

  List<double> _sharesNow() => [
    for (final item in widget.map.items) item.drawn,
  ];

  /// Which part stands under which one. Parts of another shape cannot move into
  /// these, so they get an animation and a painter of their own.
  String get _shape =>
      widget.map.items.map((item) => item.parent ?? '').join(',');

  /// Where each part stands at rest, as fractions of a bar of [size].
  List<Rect> _boxesAt(Size size) {
    if (size.isEmpty) return List.filled(_shares.length, Rect.zero);
    return [
      for (final box in widget.map.boxesOn(size))
        Rect.fromLTRB(
          box.left / size.width,
          box.top / size.height,
          box.right / size.width,
          box.bottom / size.height,
        ),
    ];
  }
}

class _ListTween extends Tween<List<double>> {
  new({required List<double> super.end});

  @override
  List<double> lerp(double t) => [
    for (var index = 0; index < end!.length; index++)
      lerpDouble(begin![index], end![index], t)!,
  ];
}

class _PartsPainter extends CustomPainter {
  const new({
    required this.map,
    required this.shares,
    required this.colors,
    required this.selected,
    required this.radius,
    required this.isRightToLeft,
  });

  final ShareReadMap map;

  /// The share of its parent each part draws over now.
  final List<double> shares;
  final List<Color> colors;

  /// The index of the part drawn taller, or null for none.
  final int? selected;
  final double radius;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final corner = Radius.circular(radius);
    for (final (index, box) in map.boxesOn(size, drawn: shares).indexed) {
      final left = isRightToLeft ? size.width - box.right : box.left;
      final reach = index == selected ? _reachOn(size) : 0.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            left,
            box.top - reach,
            left + box.width,
            box.bottom + reach,
          ),
          corner,
        ),
        Paint()..color = colors[index],
      );
    }
  }

  /// Half the gap at most, so the selected part never touches the next row.
  double _reachOn(Size size) => map.rows == 1
      ? _selectedReach
      : math.min(_selectedReach, shareRowGap(size.height, map.rows) / 2);

  @override
  bool shouldRepaint(_PartsPainter oldDelegate) =>
      selected != oldDelegate.selected ||
      radius != oldDelegate.radius ||
      isRightToLeft != oldDelegate.isRightToLeft ||
      !listEquals(shares, oldDelegate.shares) ||
      !listEquals(colors, oldDelegate.colors);
}
