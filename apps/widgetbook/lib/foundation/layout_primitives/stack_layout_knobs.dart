import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../kit/preset.dart';

/// One field per `StackLayout` constructor param, the `argsType` of its
/// stories; `children` counts the slot placeholders.
class StackLayoutKnobs {
  const StackLayoutKnobs({
    this.ratio,
    this.rotate,
    required this.transform,
    required this.transformAlignment,
    this.keepAlive = false,
    this.repaintBoundary = false,
    required this.semantics,
    required this.interaction,
    required this.scroll,
    required this.alignment,
    this.fit = StackFit.loose,
    this.textDirection,
    this.clipBehavior = Clip.hardEdge,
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
  final Preset<AlignmentGeometry> alignment;
  final StackFit fit;
  final TextDirection? textDirection;
  final Clip clipBehavior;
  final int children;
  final Preset<WidgetStyle> style;
}
