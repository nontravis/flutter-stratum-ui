import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import 'sample_load.dart';

/// One field per `StratumImage` constructor param the page shows a knob
/// for, the `argsType` of its stories.
///
/// `onRemove` has no field: `removable` decides whether the story passes a
/// callback that reports `onRemove called`. `load` is the catalog's own knob:
/// it decides how the picture arrives, so the loading look has time to show.
class ImageKnobs {
  const ImageKnobs({
    required this.image,
    this.load = SampleLoad.instant,
    this.semanticLabel = 'Beach at dusk',
    this.decorative = false,
    required this.thumbHash,
    this.ratio = StratumMediaRatio.square,
    this.portrait = false,
    required this.label,
    this.showIcon = true,
    required this.placeholder,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    this.loading = false,
    this.removable = false,
    required this.removeLabel,
    required this.customStyle,
  });

  final Preset<ImageProvider> image;
  final SampleLoad load;
  final String semanticLabel;
  final bool decorative;
  final Preset<String> thumbHash;
  final StratumMediaRatio ratio;
  final bool portrait;
  final Preset<String> label;
  final bool showIcon;
  final Preset<Widget> placeholder;
  final StratumMediaLoadingLook loadingLook;
  final bool loading;
  final bool removable;
  final Preset<String> removeLabel;
  final Preset<StratumMediaStyle> customStyle;
}

/// The three sample pictures the catalog ships, then `None` for a box with no
/// picture.
final imagePresets = <Preset<ImageProvider>>[
  Preset('Checkerboard', (context) => const AssetImage(samplePicturePath)),
  Preset('Sunset', (context) => const AssetImage(_sunsetPicturePath)),
  Preset('Ocean', (context) => const AssetImage(_oceanPicturePath)),
  const Preset.none(),
];

/// `None`, then the ThumbHash of a sunset picture, which a box with no picture
/// and `loading` on shows as its preview.
final thumbHashPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample hash', (context) => _sampleThumbHash),
];

const _sampleThumbHash = '3OcRJYB4d3h/iIeHeEh3eIhw+j2w';

/// The 64 px picture of the catalog's assets.
const samplePicturePath = 'assets/sample_image.png';

/// The generated 480 by 360 px sunset gradient.
const _sunsetPicturePath = 'assets/sample_sunset.png';

/// The generated 480 by 360 px ocean gradient.
const _oceanPicturePath = 'assets/sample_ocean.png';

/// `None`, which shows the icon alone until the picture fails, then a sample
/// text.
final labelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample label', (context) => 'Add a cover'),
];

/// `None`, which keeps the built-in looks, then a centered pair of initials
/// that stands in for them.
final placeholderPresets = <Preset<Widget>>[
  const Preset.none(),
  Preset(
    'Initials',
    (context) => Align(
      child: Text('AB', style: StratumTextStyle.header.s20.build(context)),
    ),
  ),
];

/// `None`, which reads the built-in name, then a name of the app's own.
final removeLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample name', (context) => 'Remove cover'),
];

/// `None`, then a style over each field the frame honors.
final imageStylePresets = <Preset<StratumMediaStyle>>[
  const Preset.none(),
  Preset(
    'Square corners',
    (context) => const StratumMediaStyle(borderRadius: BorderRadius.zero),
  ),
  Preset(
    'Brand surface',
    (context) => StratumMediaStyle(
      background: context.theme.color.background.subtle.brand,
    ),
  ),
];
