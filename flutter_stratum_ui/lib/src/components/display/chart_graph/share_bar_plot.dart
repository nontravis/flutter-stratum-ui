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

/// How far the selected part reaches past the bar above and below.
const double _selectedReach = 2;

/// The parts of a share bar over their reading nodes; it fills its parent.
///
/// It draws any number of parts. The parts move to new shares by [motion],
/// but a new parent width, or another number of parts, shows at once. While
/// [reader] reads a part or has one selected, the others fade; the selected
/// part draws past the bar's own box.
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
              rects: _boxesAt(constraints.maxWidth),
              wordsOf: wordsOf,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildParts(BuildContext context, ChartReadView view) {
    final colors = [
      for (final item in widget.map.items)
        chartShadeOf(
          context,
          item.color,
          item.shade,
          level: item.level,
          step: item.step,
        ),
    ];
    final fade = chartFadeMotion(context, StratumTheme.of(context).animation);
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;
    final opacities = _opacitiesFor(view);
    if (!listEquals(opacities, _opacities)) _opacities = opacities;
    return TweenAnimationBuilder<List<double>>(
      key: ValueKey(_shares.length),
      tween: _ListTween(end: _shares),
      duration: widget.motion.duration,
      curve: widget.motion.curve,
      builder: (context, shares, _) => TweenAnimationBuilder<List<double>>(
        tween: _ListTween(end: _opacities),
        duration: fade.duration,
        curve: fade.curve,
        builder: (context, opacities, _) => CustomPaint(
          painter: _PartsPainter(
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
    final lit = marked.isEmpty ? {?view.selected} : marked;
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

  /// Where each part stands at rest, as fractions of a bar [width] px wide.
  List<Rect> _boxesAt(double width) {
    if (width <= 0) return List.filled(_shares.length, Rect.zero);
    return [
      for (final box in widget.map.boxesOn(Size(width, 1)))
        Rect.fromLTRB(box.left / width, 0, box.right / width, 1),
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
    required this.shares,
    required this.colors,
    required this.selected,
    required this.radius,
    required this.isRightToLeft,
  });

  final List<double> shares;
  final List<Color> colors;

  /// The index of the part drawn taller, or null for none.
  final int? selected;
  final double radius;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final split = shareBarWidths(shares, size.width);
    final corner = Radius.circular(radius);
    var start = 0.0;
    for (final (index, width) in split.widths.indexed) {
      final left = isRightToLeft ? size.width - start - width : start;
      final reach = index == selected ? _selectedReach : 0.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(left, -reach, left + width, size.height + reach),
          corner,
        ),
        Paint()..color = colors[index],
      );
      start += width + split.gap;
    }
  }

  @override
  bool shouldRepaint(_PartsPainter oldDelegate) =>
      selected != oldDelegate.selected ||
      radius != oldDelegate.radius ||
      isRightToLeft != oldDelegate.isRightToLeft ||
      !listEquals(shares, oldDelegate.shares) ||
      !listEquals(colors, oldDelegate.colors);
}
