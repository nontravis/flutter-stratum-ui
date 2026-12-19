import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../kit/preset.dart';

/// One field per `WrapLayout` constructor param, the `argsType` of its
/// stories; `children` counts the slot placeholders.
class WrapLayoutKnobs {
  const WrapLayoutKnobs({
    this.ratio,
    this.rotate,
    required this.transform,
    required this.transformAlignment,
    this.keepAlive = false,
    this.repaintBoundary = false,
    required this.semantics,
    required this.interaction,
    required this.scroll,
    this.direction = Axis.horizontal,
    this.alignment = WrapAlignment.start,
    this.gap,
    this.runGap,
    this.runAlignment = WrapAlignment.start,
    this.crossAxisAlignment = WrapCrossAlignment.start,
    this.textDirection,
    this.verticalDirection = VerticalDirection.down,
    this.clipBehavior = Clip.none,
    required this.focusGroup,
    this.maxRuns,
    this.maxChildren,
    this.extraHiddenCount = 0,
    required this.overflowBuilder,
    this.children = 3,
    required this.style,
  });

  final double? ratio;
  final double? rotate;
  final Preset<Matrix4> transform;
  final Preset<AlignmentGeometry> transformAlignment;
  final bool keepAlive;
  final bool repaintBoundary;
  final Preset<SemanticsProperties> semantics;
  final Preset<Interaction> interaction;
  final Preset<Scroll> scroll;
  final Axis direction;
  final WrapAlignment alignment;
  final double? gap;
  final double? runGap;
  final WrapAlignment runAlignment;
  final WrapCrossAlignment crossAxisAlignment;
  final TextDirection? textDirection;
  final VerticalDirection verticalDirection;
  final Clip clipBehavior;
  final Preset<FocusGroup> focusGroup;
  final int? maxRuns;
  final int? maxChildren;
  final int extraHiddenCount;
  final Preset<Widget Function(BuildContext context, int hiddenCount)>
  overflowBuilder;
  final int children;
  final Preset<WidgetStyle> style;
}
