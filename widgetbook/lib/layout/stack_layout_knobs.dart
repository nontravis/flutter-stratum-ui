import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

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
