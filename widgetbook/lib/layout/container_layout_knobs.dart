import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `ContainerLayout` constructor param, the `argsType` of its
/// stories.
class ContainerLayoutKnobs {
  const ContainerLayoutKnobs({
    this.ratio,
    this.rotate,
    required this.transform,
    required this.transformAlignment,
    this.keepAlive = false,
    this.repaintBoundary = false,
    required this.semantics,
    required this.interaction,
    required this.scroll,
    this.fit,
    this.child = SlotPreset.slot,
    required this.builder,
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
  final BoxFit? fit;
  final SlotPreset child;
  final Preset<Widget Function(BuildContext context, InteractionState state)>
  builder;
  final Preset<WidgetStyle> style;
}
