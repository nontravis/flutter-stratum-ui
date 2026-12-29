/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar.dart';
library;

import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_legend_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Names one series, category, or threshold of a chart: a rounded square in
/// its color, its [label], and an optional [value].
///
/// Also called: Chart Key.
///
/// The mark takes the same [color] the chart draws the series in, so a legend
/// and its series never drift apart. [value] is text the caller formats, such
/// as "30%" or "1,240". [loading] draws the dot and the text as one shimmer.
/// Place one legend per series beside the chart, in the series order; the
/// legend hugs its content, and a long text wraps once the parent's width ends.
///
/// [size] picks one of two steps: [WidgetSize.small], also taken for null,
/// draws an 8 px dot and 12 px text, and [WidgetSize.medium] a 12 px dot and
/// 14 px text. Any other size takes the nearer step. The theme's default
/// widget size does not apply. [customWidth] sets the width, and
/// [customHeight] the least height, which the legend grows past with its text;
/// one of 24 px or more picks the medium step.
///
/// With a [controller] and a [place] the entry is tied to the chart on that
/// controller that has the item. A mouse on either lights both, and the other
/// tied entries fade to 40%; the selected item's entry has a border. An entry
/// of a whole line lights that line and fades the others. The entry of a
/// category looks read while a part of it is read or selected. A tap selects
/// the item, or clears the selected one, once the chart has an
/// `onSelectionChanged`, which hears it as it hears a tap on the chart. An
/// entry whose item no chart has, and one that is [loading], stay as with no
/// controller.
///
/// ## Keyboard
///
/// - Tab stops at an entry that can be selected, with the focus ring around it
/// - Enter and Space select its item, or clear it when it is the selected one
///
/// ## Use when
///
/// - A chart has several series or categories the reader must tell apart
/// - One color repeats across a dashboard and needs one explicit key
///
/// ## Don't use when
///
/// - Every series is labeled directly on the chart
/// - A status stands alone; use the status indicator instead
///
/// ## Accessibility
///
/// - Reads as one node, the [label] then the [value]; the dot adds none, so
///   the color never carries the meaning alone
/// - Reads "Loading" instead while [loading]
/// - Is a button that says "selected" when its chart takes a selection, 44 px
///   on iOS, 48 px on Android, and 24 px elsewhere at the least; else takes no
///   focus and no tap
/// - Holds the shimmer still and changes its look at once while reduced motion
///   is on
class StratumChartLegend extends StratumStatelessWidget {
  const new({
    super.key,
    required this.label,
    this.value,
    this.controller,
    this.place,
    super.color = ColorEnum.brand,
    super.size,
    super.customWidth,
    super.customHeight,
    super.loading,
    super.themeMode,
    this.customStyle,
  }) : assert(label != '', 'StratumChartLegend.label must not be empty.'),
       assert(
         (controller == null) == (place == null),
         'StratumChartLegend needs both a controller and a place, or neither.',
       );

  /// The series name in short terms from the data, such as "Orders".
  final String label;

  /// The series value or share in the chart's unit, such as "30%"; null
  /// shows none, and a blank text counts as none.
  final String? value;

  /// The controller of the chart this entry follows, the same one the
  /// [StratumLineChart], [StratumBarChart], [StratumPieChart], or
  /// [StratumShareBar] takes; null for an entry on its own.
  final StratumChartController? controller;

  /// The item of the chart the entry stands for: a bar, a slice, a main
  /// category of a share bar, or a whole line.
  final StratumChartPlace? place;

  /// The legend's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  /// The corner radius of the loading square at both steps, in px.
  static const double _loadingSquareRadius = 3;

  static const List<WidgetSize> _steps = [WidgetSize.small, WidgetSize.medium];

  /// A legend with no size stays small beside its chart, whatever the theme's
  /// default widget size is.
  @override
  WidgetSize resolveDefaultSize(BuildContext context) =>
      size ?? WidgetSize.small;

  @override
  Widget build(BuildContext context) {
    final StratumChartLegend(:controller, :place) = this;
    if (controller == null || place == null || loading) return _entry(context);
    return _TiedEntry(
      controller: controller,
      place: place,
      builder: (context, look, onPick) =>
          _entry(context, look: look, onPick: onPick),
    );
  }

  /// The entry in its tied [look], null for one that follows no chart; a button
  /// with [onPick].
  Widget _entry(BuildContext context, {_TiedLook? look, VoidCallback? onPick}) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final radius = BorderRadius.circular(theme.radius.full);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumChartLegendMetrics.of(step).height,
      steps: _steps,
      bounds: customStyle,
    );
    final isMedium = fit.step.index >= WidgetSize.medium.index;
    final metrics = StratumChartLegendMetrics.of(fit.step);
    final spacing = isMedium ? theme.space.xs3 : theme.space.xs4;
    final style = resolveStyle(
      context,
      WidgetStyle(
        width: fit.width,
        padding: SpaceDirectional.insetSymmetric(
          horizontal: spacing,
          vertical: 0,
        ),
        borderRadius: radius,
      ).merge(look == null ? null : _styleOf(context, look)),
      customStyle,
    ).resolvedIn(context);
    // Merged with the style, its lower minHeight would replace the custom one.
    final box = fit.height == null || style.height != null
        ? style
        : style.copyWith(minHeight: fit.height);
    final value = this.value?.trim().isEmpty ?? true ? null : this.value;
    final row = RowLayout(
      style: box,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: spacing,
      children: loading
          ? _loadingParts(metrics, isMedium: isMedium)
          : [
              _swatch(
                context,
                side: metrics.dot,
                radius: metrics.dotRadius ?? theme.radius.xs2,
              ),
              Flexible(
                child: _text(context, label, primary: true, isMedium: isMedium),
              ),
              if (value != null)
                Flexible(
                  child: _text(
                    context,
                    value,
                    primary: false,
                    isMedium: isMedium,
                  ),
                ),
            ],
    );
    if (onPick != null) {
      return StratumInkWell(
        borderRadius: box.borderRadius,
        disabledPressAnimation: true,
        semantics: SemanticsProperties(
          label: label,
          value: value,
          selected: look == _TiedLook.selected,
        ),
        onTap: onPick,
        child: ExcludeSemantics(child: row),
      );
    }
    return Semantics(
      container: true,
      label: loading ? builtInLabelsOf(context).loadingLabel : label,
      value: loading ? null : value,
      excludeSemantics: true,
      child: loading ? SkeletonZone(child: row) : row,
    );
  }

  /// What [look] draws over the entry, which it fades to on the theme's fast
  /// level.
  WidgetStyle _styleOf(BuildContext context, _TiedLook look) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final motion = chartFadeMotion(context, theme.animation);
    return WidgetStyle(
      opacity: look == _TiedLook.faded ? chartFadedOpacity : 1,
      backgroundColor: switch (look) {
        _TiedLook.hovered => theme.color.state.hover,
        _TiedLook.selected => theme.color.state.press,
        _TiedLook.normal || _TiedLook.faded => null,
      },
      border: look == _TiedLook.selected
          ? Border.all(
              color: theme.color.border.muted.gray,
              width: theme.border.md,
            )
          : null,
      animationStyle: AnimationStyle(
        duration: motion.duration,
        curve: motion.curve,
      ),
    );
  }

  /// The rounded square in the series color, out of the semantics tree.
  Widget _swatch(
    BuildContext context, {
    required double side,
    required double radius,
  }) => ExcludeSemantics(
    child: ContainerLayout(
      key: const ValueKey('chart-legend-swatch'),
      style: WidgetStyle(
        width: side,
        height: side,
        backgroundColor: chartColorOf(
          context,
          color ?? ColorEnum.brand,
          themeMode: themeMode,
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );

  Widget _text(
    BuildContext context,
    String text, {
    required bool primary,
    required bool isMedium,
  }) {
    final colors = StratumTheme.of(
      context,
      themeMode: themeMode,
    ).color.text.defaults;
    final style = isMedium
        ? StratumTextStyle.body.s14
        : StratumTextStyle.body.s12;
    return Text(
      text,
      style: style.regular
          .color(primary ? colors.primary : colors.secondary)
          .build(context),
    );
  }

  /// The skeleton form Figma draws: a square where the dot sits and a text
  /// bar where the label sits.
  List<Widget> _loadingParts(
    StratumChartLegendMetrics metrics, {
    required bool isMedium,
  }) => [
    SkeletonShape(
      radius: _loadingSquareRadius,
      width: metrics.dot,
      height: metrics.dot,
    ),
    SizedBox(
      width: metrics.loadingTextWidth,
      child: StratumTextSkeleton(
        fontSize: isMedium ? FontSize.s14 : FontSize.s12,
        length: StratumTextSkeletonLength.full,
      ),
    ),
  ];
}

/// How a tied entry looks beside its chart.
enum _TiedLook { normal, hovered, selected, faded }

/// Ties one legend entry to the charts on [controller]: it builds [builder]
/// with the look of [place] and, while a chart takes a pick of it, the pick.
///
/// A mouse on it reads the item through one of those charts.
class _TiedEntry extends StatefulWidget {
  const new({
    required this.controller,
    required this.place,
    required this.builder,
  });

  final StratumChartController controller;
  final StratumChartPlace place;
  final Widget Function(
    BuildContext context,
    _TiedLook look,
    VoidCallback? onPick,
  )
  builder;

  @override
  State<_TiedEntry> createState() => _TiedEntryState();
}

class _TiedEntryState extends State<_TiedEntry> {
  bool _isHovered = false;

  /// The chart the mouse on this entry reads through.
  ChartControllerHost? _readThrough;

  /// What was built last.
  _TiedLook? _look;
  bool? _isPickable;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(_TiedEntry oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.controller, widget.controller) &&
        oldWidget.place == widget.place) {
      return;
    }
    _detach(oldWidget);
    _attach();
    if (_isHovered) _read();
  }

  @override
  void dispose() {
    _detach(widget);
    super.dispose();
  }

  void _attach() => widget.controller
    ..addListener(_sync)
    ..tieChanges.addListener(_handleTieChange)
    ..attachEntry(widget.place);

  void _detach(_TiedEntry from) {
    _endReading();
    from.controller
      ..removeListener(_sync)
      ..tieChanges.removeListener(_handleTieChange)
      ..detachEntry(from.place);
  }

  void _handleHover({required bool isInside}) {
    _isHovered = isInside;
    isInside ? _read() : _endReading();
  }

  void _read() =>
      _readThrough = widget.controller.readerFor(widget.place)
        ?..readPlace(widget.place);

  void _endReading() {
    final through = _readThrough;
    _readThrough = null;
    through?.readPlace(null);
  }

  /// Reads anew under a mouse that stayed when the chart it read through can
  /// read no more or another one has begun to. An item that Escape cleared
  /// stays clear, as its chart still can.
  void _handleTieChange() {
    final _TiedEntry(:controller, :place) = widget;
    final through = _readThrough;
    if (through != null && !controller.canReadThrough(through, place)) {
      _endReading();
    }
    if (_isHovered && _readThrough == null) _read();
    _sync();
  }

  void _pick() =>
      widget.controller.hostFor(widget.place)?.pickPlace(widget.place);

  /// Builds again when the entry looks or acts another way than it did last.
  void _sync() => runOutsideBuild(() {
    if (!mounted) return;
    if (_lookNow() != _look || _canPick() != _isPickable) setState(() {});
  });

  bool _canPick() => widget.controller.hostFor(widget.place) != null;

  _TiedLook _lookNow() {
    final _TiedEntry(:controller, :place) = widget;
    final isSelected = controller.isSameItem(controller.selected, place);
    final isRead =
        controller.isSameItem(controller.highlighted, place) ||
        controller.isPartLit(place);
    if (!isSelected && !isRead && !controller.lightsEntry ||
        !controller.isHeld(place)) {
      return _TiedLook.normal;
    }
    if (isSelected) return _TiedLook.selected;
    return isRead ? _TiedLook.hovered : _TiedLook.faded;
  }

  @override
  Widget build(BuildContext context) {
    final look = _look = _lookNow();
    final isPickable = _isPickable = _canPick();
    return MouseRegion(
      onEnter: (_) => _handleHover(isInside: true),
      onExit: (_) => _handleHover(isInside: false),
      child: widget.builder(context, look, isPickable ? _pick : null),
    );
  }
}
