import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumCounter` constructor param, the `argsType` of its
/// stories.
class CounterKnobs {
  const CounterKnobs({
    this.count = 3,
    this.max = 99,
    this.variant = StratumCounterVariant.filled,
    this.color = StratumBadgeColor.brand,
    this.size,
    required this.semanticsLabel,
    required this.customStyle,
  });

  final int count;
  final int max;
  final StratumCounterVariant variant;
  final StratumBadgeColor color;
  final WidgetSize? size;
  final Preset<String> semanticsLabel;
  final Preset<StratumChipStyle> customStyle;
}
