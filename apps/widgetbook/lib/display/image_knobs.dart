import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/stratum_network_image.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';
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
    this.semanticLabel = 'Beach at dusk',
    required this.thumbHash,
    this.ratio = StratumMediaRatio.square,
    this.portrait = false,
    required this.label,
    this.showLabel = true,
    this.showIcon = true,
    this.placeholder = SlotPreset.none,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    required this.removeLabel,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    required this.spinnerMetrics,
    this.load = SampleLoad.instant,
    this.decorative = false,
    this.removable = false,
  });

  final Preset<ImageProvider> image;
  final String semanticLabel;
  final Preset<String> thumbHash;
  final StratumMediaRatio ratio;
  final bool portrait;
  final Preset<String> label;
  final bool showLabel;
  final bool showIcon;
  final SlotPreset placeholder;
  final StratumMediaLoadingLook loadingLook;
  final Preset<String> removeLabel;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<StratumMediaStyle> customStyle;
  final Preset<StratumMediaMetrics> metrics;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
  final SampleLoad load;
  final bool decorative;
  final bool removable;
}

/// The three bundled sample pictures and one web picture, then `None` for a box
/// with no picture.
final imagePresets = <Preset<ImageProvider>>[
  Preset('Checkerboard', (context) => const AssetImage(samplePicturePath)),
  Preset('Sunset', (context) => const AssetImage(sampleSunsetPath)),
  Preset('Ocean', (context) => const AssetImage(sampleOceanPath)),
  Preset(
    'Web picture',
    (context) => StratumNetworkImage('https://picsum.photos/id/1015/800/600'),
  ),
  const Preset.none(),
];

/// The head of a PNG that declares 16000 by 16000 pixels, over the decode
/// limit. It is held in memory, so it is refused on the web too.
final tooLargePicture = MemoryImage(
  Uint8List.fromList(const [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // signature
    0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52, // header chunk
    0, 0, 0x3E, 0x80, // width
    0, 0, 0x3E, 0x80, // height
  ]),
);

/// Picks [tooLargePicture], on the Image and the avatar pages.
final tooLargePreset = Preset<ImageProvider>(
  'Too large (16000 × 16000)',
  (context) => tooLargePicture,
);

/// The Image page's pictures: [imagePresets] with [tooLargePreset] before
/// `None`.
final imagePagePresets = <Preset<ImageProvider>>[
  ...imagePresets.take(imagePresets.length - 1),
  tooLargePreset,
  imagePresets.last,
];

/// `None`, then the ThumbHash of a sunset picture, which a box with no picture
/// and `loading` on shows as its preview.
final thumbHashPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample hash', (context) => _sampleThumbHash),
];

const _sampleThumbHash = 'F2gOPYp3iHeJeIeAeId3eoh2gIgH';

/// The 64 px picture of the catalog's assets.
const samplePicturePath = 'assets/sample_image.png';

/// The generated 480 by 360 px sunset gradient.
const sampleSunsetPath = 'assets/sample_sunset.png';

/// The generated 480 by 360 px ocean gradient.
const sampleOceanPath = 'assets/sample_ocean.png';

/// `None`, which shows the icon alone until the picture fails, then a sample
/// text.
final labelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample label', (context) => 'Add a cover'),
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

/// `None`, which leaves the frame on its one step, then that step with a larger
/// icon, a wider gap, and a deeper close inset. Shared by Image and Video.
final mediaMetricsPresets = <Preset<StratumMediaMetrics>>[
  const Preset.none(),
  Preset(
    'Large icon',
    (context) =>
        StratumMediaMetrics.of(WidgetSize.medium)
            .copyWith(iconSize: 48, gap: 12, closeInset: 16),
  ),
];

/// `None`, which leaves the loading spinner on its large step, then
/// a 24 px side and a 2 px stroke. Shared by Image and Video.
final mediaSpinnerMetricsPresets = <Preset<StratumSpinnerMetrics>>[
  const Preset.none(),
  Preset(
    'Small spinner',
    (context) =>
        StratumSpinnerMetrics.of(WidgetSize.medium)
            .copyWith(side: 24, stroke: 2),
  ),
];
