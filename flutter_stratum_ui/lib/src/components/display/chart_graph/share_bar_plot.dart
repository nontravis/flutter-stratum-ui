import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_shade.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_widths.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The parts of a share bar over their reading nodes; it fills its parent.
///
/// It draws any number of parts. The parts move to new shares by [motion],
/// but a new parent width, or another number of parts, shows at once.
@internal
class ShareBarPlot extends StatefulWidget {
  const new({
    super.key,
    required this.levels,
    required this.format,
    required this.radius,
    required this.motion,
  });

  /// Holds one item at least.
  final ChartLevels levels;
  final ChartReadFormat format;

  /// The corner radius of a part.
  final double radius;
  final ChartMotion motion;

  @override
  State<ShareBarPlot> createState() => _ShareBarPlotState();
}

class _ShareBarPlotState extends State<ShareBarPlot> {
  late List<ChartLevelItem> _items;

  /// The end of the tween, which compares by identity: a rebuild with equal
  /// shares keeps this list, so a running move does not start over.
  late List<double> _shares;

  @override
  void initState() {
    super.initState();
    _items = _topRow();
    _shares = _sharesOf(_items);
  }

  @override
  void didUpdateWidget(ShareBarPlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _items = _topRow();
    final shares = _sharesOf(_items);
    if (!listEquals(shares, _shares)) _shares = shares;
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      for (final item in _items)
        chartShadeOf(
          context,
          item.color,
          item.shade,
          level: item.level,
          step: item.step,
        ),
    ];
    final wordsOf = chartShareWording(widget.format, builtInLocaleOf(context));
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;
    return StackLayout(
      fit: StackFit.expand,
      children: [
        TweenAnimationBuilder<List<double>>(
          key: ValueKey(_shares.length),
          tween: _SharesTween(end: _shares),
          duration: widget.motion.duration,
          curve: widget.motion.curve,
          builder: (context, shares, _) => CustomPaint(
            painter: _PartsPainter(
              shares: shares,
              colors: colors,
              radius: widget.radius,
              isRightToLeft: isRightToLeft,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) => ChartReadingOverlay(
            nodes: chartShareNodes(
              items: _items,
              rects: _boxesAt(constraints.maxWidth),
              wordsOf: wordsOf,
            ),
          ),
        ),
      ],
    );
  }

  List<ChartLevelItem> _topRow() => [
    for (final index in widget.levels.itemsOn(0)) widget.levels.items[index],
  ];

  static List<double> _sharesOf(List<ChartLevelItem> items) => [
    for (final item in items) item.drawn,
  ];

  /// Where each part stands at rest, as fractions of a bar [width] px wide.
  List<Rect> _boxesAt(double width) {
    if (width <= 0) return List.filled(_shares.length, Rect.zero);
    final split = shareBarWidths(_shares, width);
    var start = 0.0;
    final boxes = <Rect>[];
    for (final part in split.widths) {
      boxes.add(Rect.fromLTWH(start / width, 0, part / width, 1));
      start += part + split.gap;
    }
    return boxes;
  }
}

class _SharesTween extends Tween<List<double>> {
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
    required this.radius,
    required this.isRightToLeft,
  });

  final List<double> shares;
  final List<Color> colors;
  final double radius;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final split = shareBarWidths(shares, size.width);
    final corner = Radius.circular(radius);
    var start = 0.0;
    for (final (index, width) in split.widths.indexed) {
      final left = isRightToLeft ? size.width - start - width : start;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, 0, width, size.height),
          corner,
        ),
        Paint()..color = colors[index],
      );
      start += width + split.gap;
    }
  }

  @override
  bool shouldRepaint(_PartsPainter oldDelegate) =>
      radius != oldDelegate.radius ||
      isRightToLeft != oldDelegate.isRightToLeft ||
      !listEquals(shares, oldDelegate.shares) ||
      !listEquals(colors, oldDelegate.colors);
}
