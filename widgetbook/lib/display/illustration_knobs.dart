import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// The placeholder art the catalog's own `default` theme names, as the
/// illustration names of its `illustrations.files`.
abstract final class IllustrationPlaceholders {
  static const flat = StratumIllustrationName('flat');
  static const multiColor = StratumIllustrationName('multi-color');
  static const pair = StratumIllustrationName('pair');

  static const all = [flat, multiColor, pair];
}

/// One field per `StratumIllustration` constructor param, the `argsType` of
/// its stories.
class IllustrationKnobs {
  const IllustrationKnobs({
    required this.name,
    required this.width,
    required this.semanticLabel,
  });

  final RequiredPreset<StratumIllustrationName> name;
  final Preset<double> width;
  final Preset<String> semanticLabel;
}

/// One preset per placeholder, named by its key.
final illustrationNamePresets = <RequiredPreset<StratumIllustrationName>>[
  for (final name in IllustrationPlaceholders.all)
    RequiredPreset(name.key, (context) => name),
];

/// The widths the width knob offers, in px.
const _widths = [120.0, 240.0, 360.0];

/// `None`, which leaves the art at its own size, then each of [_widths].
final illustrationWidthPresets = <Preset<double>>[
  const Preset.none(),
  for (final width in _widths) Preset('${width.round()}', (context) => width),
];

/// The label the label knob offers, in both toolbar languages.
const illustrationLabel = SampleText(
  th: 'ภาพประกอบตัวอย่าง',
  en: 'Sample illustration',
);

/// `None`, which leaves the art silent, then a sample label.
final illustrationLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Label', (context) => illustrationLabel.of(context)),
];
