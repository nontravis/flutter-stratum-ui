import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';

import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// The placeholder art the catalog's own `default` theme names, as the
/// illustration names of its `illustrations.files`.
abstract final class IllustrationPlaceholders {
  static const flat = StratumIllustrationName('flat');
  static const multiColor = StratumIllustrationName('multi-color');
  static const pair = StratumIllustrationName('pair');

  static const all = [flat, multiColor, pair];

  /// What each placeholder shows, in both toolbar languages: the label the
  /// Playground gives it by default.
  static final words = <StratumIllustrationName, SampleText>{
    flat: SampleText(th: 'ภาพประกอบแบบเรียบ', en: 'Flat illustration'),
    multiColor: SampleText(
      th: 'ภาพประกอบหลายสี',
      en: 'Multi-color illustration',
    ),
    pair: SampleText(
      th: 'ภาพประกอบคู่สว่างและมืด',
      en: 'Light and dark illustration',
    ),
  };
}

/// One field per `StratumIllustration` constructor param, the `argsType` of
/// its stories, and the `decorative` switch of its other constructor.
class IllustrationKnobs {
  const IllustrationKnobs({
    required this.name,
    required this.width,
    required this.height,
    required this.semanticLabel,
    this.decorative = false,
  });

  final RequiredPreset<StratumIllustrationName> name;
  final Preset<double> width;
  final Preset<double> height;

  /// Builds the label from the shown name, since a preset reads only the
  /// context and cannot see the name knob; has no effect while `decorative`
  /// is on.
  final RequiredPreset<String Function(StratumIllustrationName name)>
  semanticLabel;

  /// Builds the decorative form, which adds no screen reader node and takes
  /// no label.
  final bool decorative;
}

/// One preset per placeholder, named by its key.
final illustrationNamePresets = <RequiredPreset<StratumIllustrationName>>[
  for (final name in IllustrationPlaceholders.all)
    RequiredPreset(name.key, (context) => name),
];

/// The sizes the width and height knobs offer, in px.
const _sizes = [120.0, 240.0, 360.0];

/// `None`, which leaves the art at its own size, then each of [_sizes].
final illustrationWidthPresets = <Preset<double>>[
  const Preset.none(),
  for (final width in _sizes) Preset('${width.round()}', (context) => width),
];

/// `None`, which leaves the art at its own size, then each of [_sizes].
final illustrationHeightPresets = <Preset<double>>[
  const Preset.none(),
  for (final height in _sizes) Preset('${height.round()}', (context) => height),
];

/// The label the label knob offers, in both toolbar languages.
const illustrationLabel = SampleText(
  th: 'ภาพประกอบตัวอย่าง',
  en: 'Sample illustration',
);

/// The label of the shown art in words, then one sample label for any art.
final illustrationLabelPresets =
    <RequiredPreset<String Function(StratumIllustrationName name)>>[
      RequiredPreset(
        'Name in words',
        (context) =>
            (name) => IllustrationPlaceholders.words[name]!.of(context),
      ),
      RequiredPreset(
        'Sample label',
        (context) =>
            (_) => illustrationLabel.of(context),
      ),
    ];
