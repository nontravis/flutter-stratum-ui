import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_center.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

/// The largest size whose widest value keeps 8 px to the ring, or null when
/// none does. [values] are every text the center can show as a value.
///
/// A size also needs room for its name's full width and for an icon and a name
/// above the value, at the text size in use.
///
/// - [hole]: the diameter inside the ring, in logical px
@internal
WidgetSize? pieCenterSizeFor(
  BuildContext context, {
  required double hole,
  required List<String> values,
}) => const [
  WidgetSize.large,
  WidgetSize.medium,
  WidgetSize.small,
].where((size) => _fits(context, size, hole: hole, values: values)).firstOrNull;

bool _fits(
  BuildContext context,
  WidgetSize size, {
  required double hole,
  required List<String> values,
}) {
  final space = StratumTheme.of(context).space;
  final look = _CenterLook.of(context, size);
  final ring = hole / 2;
  final clear = ring - space.xs2;
  if (look.width / 2 > clear) return false;
  final nameHeight = look.nameHeightIn(context);
  final valueStyle = look.value.build(context);
  return values.every((value) {
    final Size(:width, :height) = chartTextLayout(
      context,
      text: value,
      style: valueStyle,
      maxWidth: double.infinity,
      maxLines: 1,
    ).size;
    final iconTop =
        height / 2 + space.xs5 + nameHeight + space.xs5 + look.iconSide;
    return Offset(width / 2, height / 2).distance <= clear &&
        Offset(look.iconSide / 2, iconTop).distance <= ring;
  });
}

/// Names the slice or the part a pie reads or has selected in the hole of its
/// innermost ring, or shows what [center] gives for rest.
///
/// The value stands in the middle of the ring, whatever stands above and below
/// it. The lines fade in and out on the theme's fast level and jump from slice
/// to slice. It takes no pointer and no focus and adds no semantics.
///
/// Internal: no barrel exports this file.
@internal
class ChartPieCenter extends StatelessWidget {
  const new({
    super.key,
    required this.reader,
    required this.center,
    required this.hole,
    required this.wordValue,
    required this.wordShare,
    required this.iconOf,
    required this.markColorOf,
    required this.size,
    this.themeMode,
  });

  final ChartReader reader;
  final StratumPieCenter center;

  /// Null when the lines have no room, so only the app's own widget shows.
  final WidgetSize? size;

  /// The diameter inside the ring, in logical px.
  final double hole;
  final String Function(num value) wordValue;

  /// Words a share from 0 to 1.
  final String Function(double share) wordShare;
  final Widget? Function(int index) iconOf;

  /// The color of an item's icon.
  final Color Function(BuildContext context, int index) markColorOf;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeFocus(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: Center(
            child: SizedBox.square(
              dimension: hole,
              child: ListenableBuilder(
                listenable: reader,
                builder: (context, _) => _fading(context),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _fading(BuildContext context) {
    final hit = reader.shownHit;
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final motion = chartFadeMotion(context, theme.animation);
    final size = this.size;
    final content =
        _slotOf(context, hit) ??
        (size == null ? null : _linesOf(context, hit, size));
    return AnimatedSwitcher(
      duration: motion.duration,
      switchInCurve: motion.curve,
      switchOutCurve: motion.curve,
      child: content == null
          ? null
          : KeyedSubtree(key: ValueKey(hit != null), child: content),
    );
  }

  Widget? _slotOf(BuildContext context, StratumChartHit? hit) {
    final slot = center.slotBuilder?.call(context, hit);
    if (slot == null) return null;
    return ClipOval(
      child: SizedBox.square(
        dimension: hole,
        child: Center(child: slot),
      ),
    );
  }

  /// The lines of [hit], or of rest; null when there are none.
  Widget? _linesOf(
    BuildContext context,
    StratumChartHit? hit,
    WidgetSize size,
  ) {
    if (hit == null) {
      if (center.label == null && center.value == null) return null;
      return _lines(context, size, name: center.label, value: center.value);
    }
    final value = hit.values.first;
    final share = value.share;
    return _lines(
      context,
      size,
      name: hit.label,
      value: value.value,
      icon: _icon(context, size),
      share: center.showPercent && share != null ? wordShare(share) : null,
    );
  }

  Widget? _icon(BuildContext context, WidgetSize size) {
    final index = reader.shownIndex;
    final icon = index == null ? null : iconOf(index);
    if (index == null || icon == null) return null;
    final side = _CenterLook.of(context, size).iconSide;
    return SizedBox.square(
      dimension: side,
      child: IconTheme(
        data: IconThemeData(color: markColorOf(context, index), size: side),
        child: icon,
      ),
    );
  }

  Widget _lines(
    BuildContext context,
    WidgetSize size, {
    required String? name,
    required num? value,
    Widget? icon,
    String? share,
  }) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final colors = theme.color.text.defaults;
    final look = _CenterLook.of(context, size);
    Widget line(String text, StratumTextStyle style) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: style.build(context),
    );
    return SizedBox.square(
      dimension: hole,
      child: CustomMultiChildLayout(
        delegate: _AroundValue(
          gap: theme.space.xs5,
          valueWidth: math.max(0, hole - 2 * theme.space.xs2),
          nameWidth: look.nameWidthIn(context),
          nameHeight: look.nameHeightIn(context),
          nameRadius: math.max(0, hole / 2 - theme.space.xs4),
        ),
        children: [
          if (name != null || icon != null)
            LayoutId(
              id: _Line.above,
              child: ColumnLayout(
                mainAxisSize: MainAxisSize.min,
                gap: theme.space.xs5,
                children: [
                  ?icon,
                  if (name != null)
                    line(name, look.name.color(colors.secondary)),
                ],
              ),
            ),
          if (value != null)
            LayoutId(
              id: _Line.value,
              child: line(wordValue(value), look.value.color(colors.primary)),
            ),
          if (share != null && look.showsShare)
            LayoutId(
              id: _Line.below,
              child: line(share, look.share.color(colors.secondary)),
            ),
        ],
      ),
    );
  }
}

/// The type and the sides of the center at one size.
class _CenterLook {
  const new({
    required this.name,
    required this.value,
    required this.share,
    required this.iconSide,
    required this.width,
    this.showsShare = true,
  });

  factory of(BuildContext context, WidgetSize size) {
    final space = StratumTheme.of(context).space;
    return switch (size) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => _CenterLook(
        name: StratumTextStyle.body.s10.regular,
        value: StratumTextStyle.body.s16.semiBold,
        share: StratumTextStyle.number.s10.mono,
        iconSide: space.md,
        width: space.xl8,
        showsShare: false,
      ),
      WidgetSize.medium => _CenterLook(
        name: StratumTextStyle.body.s12.regular,
        value: StratumTextStyle.header.s24,
        share: StratumTextStyle.number.s12.mono,
        iconSide: space.xl,
        width: space.xl11,
      ),
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => _CenterLook(
        name: StratumTextStyle.body.s14.regular,
        value: StratumTextStyle.header.s36,
        share: StratumTextStyle.number.s14.mono,
        iconSide: space.xl3,
        width: space.xl13,
      ),
    };
  }

  final StratumTextStyle name;
  final StratumTextStyle value;
  final StratumTextStyle share;
  final double iconSide;

  /// The widest the name and the share draw at the normal text size.
  final double width;
  final bool showsShare;

  /// [width] at the text size in use, so larger text cuts a name no sooner.
  double nameWidthIn(BuildContext context) {
    final fontSize = name.build(context).fontSize!;
    return width * MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
  }

  double nameHeightIn(BuildContext context) => chartTextHeight(
    context,
    text: '',
    style: name.build(context),
    maxWidth: double.infinity,
    maxLines: 1,
  );
}

enum _Line { above, value, below }

/// Puts the value exactly in the middle, and the other lines [gap] above and
/// below it; with no value the name takes the middle.
class _AroundValue extends MultiChildLayoutDelegate {
  new({
    required this.gap,
    required this.valueWidth,
    required this.nameWidth,
    required this.nameHeight,
    required this.nameRadius,
  });

  final double gap;
  final double valueWidth;
  final double nameWidth;
  final double nameHeight;

  /// The radius the name and the share stay inside.
  final double nameRadius;

  @override
  void performLayout(Size size) {
    final middle = size.center(Offset.zero);
    if (!hasChild(_Line.value)) return _layoutNameIn(middle);
    final value = layoutChild(
      _Line.value,
      BoxConstraints(maxWidth: valueWidth),
    );
    positionChild(_Line.value, middle - value.center(Offset.zero));
    final edge = value.height / 2 + gap;
    final constraints = BoxConstraints(
      maxWidth: math.min(nameWidth, _chordAt(edge + nameHeight)),
    );
    if (hasChild(_Line.above)) {
      final Size(:width, :height) = layoutChild(_Line.above, constraints);
      positionChild(_Line.above, middle + Offset(-width / 2, -edge - height));
    }
    if (hasChild(_Line.below)) {
      final Size(:width) = layoutChild(_Line.below, constraints);
      positionChild(_Line.below, middle + Offset(-width / 2, edge));
    }
  }

  void _layoutNameIn(Offset middle) {
    final name = layoutChild(
      _Line.above,
      BoxConstraints(maxWidth: math.min(nameWidth, _chordAt(nameHeight / 2))),
    );
    positionChild(_Line.above, middle - name.center(Offset.zero));
  }

  /// The width inside [nameRadius] at [distance] from the middle.
  double _chordAt(double distance) =>
      2 * math.sqrt(math.max(0, nameRadius * nameRadius - distance * distance));

  @override
  bool shouldRelayout(_AroundValue oldDelegate) =>
      gap != oldDelegate.gap ||
      valueWidth != oldDelegate.valueWidth ||
      nameWidth != oldDelegate.nameWidth ||
      nameHeight != oldDelegate.nameHeight ||
      nameRadius != oldDelegate.nameRadius;
}
