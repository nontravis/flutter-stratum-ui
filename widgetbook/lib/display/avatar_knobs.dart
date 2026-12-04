import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'image_knobs.dart' show samplePicturePath;
import 'sample_load.dart';

/// One field per constructor param the two avatars share, the `argsType` of
/// the Circle avatar and Squared avatar pages' stories.
class AvatarKnobs {
  const AvatarKnobs({
    required this.name,
    required this.initials,
    required this.image,
    this.style = StratumAvatarStyle.image,
    this.color,
    this.size,
    required this.customSize,
    this.statusRingColor,
    this.statusDotColor,
    required this.statusLabel,
    this.badgeCount,
    required this.badgeLabel,
    this.decorative = false,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    required this.onPressed,
    required this.customStyle,
    required this.metrics,
    required this.counterMetrics,
    required this.imageMetrics,
  });

  final Preset<String> name;
  final Preset<String> initials;
  final Preset<ImageProvider> image;
  final StratumAvatarStyle style;
  final StratumBadgeColor? color;
  final WidgetSize? size;
  final Preset<double> customSize;
  final StratumBadgeColor? statusRingColor;
  final ColorEnum? statusDotColor;
  final Preset<String> statusLabel;
  final int? badgeCount;
  final Preset<String> badgeLabel;

  /// Builds the decorative form, which adds no screen reader node; a set
  /// press action wins over it, since that form takes none.
  final bool decorative;

  /// The forced look of Figma's variants; hovered and pressed draw only with
  /// `onPressed`.
  final FullWidgetState state;
  final bool disabled;
  final Preset<VoidCallback> onPressed;
  final Preset<StratumChipStyle> customStyle;
  final Preset<StratumAvatarMetrics> metrics;
  final Preset<StratumCounterMetrics> counterMetrics;
  final Preset<StratumMediaMetrics> imageMetrics;
}

/// The status words of the avatars' status dot.
const avatarOnline = SampleText(th: 'ออนไลน์', en: 'online');

/// The words a screen reader reads for the avatars' counter.
const avatarNewMessages = SampleText(th: '6 ข้อความใหม่', en: '6 new messages');

/// The sample picture, which fails to load at once, so the initials show.
final avatarFailingPicture = LoadingPicture(
  const AssetImage(samplePicturePath),
  SampleLoad.fails,
);

/// The six sizes Figma draws, smallest first.
const avatarSizes = [
  WidgetSize.tiny,
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
  WidgetSize.extraHuge,
];

/// The `initials` presets of both avatar pages.
final avatarInitials = <Preset<String>>[
  const Preset.none(),
  Preset('Custom', (context) => 'AB'),
];

/// The `image` presets of both avatar pages.
final avatarImages = <Preset<ImageProvider>>[
  Preset('Picture', (context) => const AssetImage(samplePicturePath)),
  Preset('Fails', (context) => avatarFailingPicture),
  const Preset.none(),
];

/// The `statusLabel` presets of both avatar pages.
final avatarStatusLabels = <Preset<String>>[
  Preset('Online', (context) => avatarOnline.of(context)),
  const Preset.none(),
];

/// The `badgeLabel` presets of both avatar pages.
final avatarBadgeLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Messages', (context) => avatarNewMessages.of(context)),
];

/// The `onPressed` presets of both avatar pages.
final avatarOnPresseds = <Preset<VoidCallback>>[
  const Preset.none(),
  Preset('Report', (context) => reportCallback(context, 'onPressed')),
];

/// The `customStyle` presets of both avatar pages.
final avatarStyles = <Preset<StratumChipStyle>>[
  const Preset.none(),
  Preset(
    'Dark initials',
    (context) =>
        StratumChipStyle(labelColor: context.theme.color.text.defaults.primary),
  ),
  Preset(
    'Brand box',
    (context) => StratumChipStyle(
      box: WidgetStyle(
        backgroundColor: context.theme.color.background.subtle.brand,
      ),
    ),
  ),
];

/// `None`, which leaves an avatar on the step its size picks, then one model
/// built by `copyWith` on the medium step: a thick, wide-set status ring.
///
/// The model carries the medium side, so the box takes it at any size.
final avatarMetricsPresets = <Preset<StratumAvatarMetrics>>[
  const Preset.none(),
  Preset(
    'Thick ring',
    (context) =>
        StratumAvatarMetrics.of(WidgetSize.medium)
            .copyWith(ringWidth: 4, ringGap: 4),
  ),
];

/// `None`, which leaves the corner counter on the small step it draws at,
/// then one model built by `copyWith` on that step: a taller counter. It
/// shows from the `large` size up with a badge count.
final avatarCounterMetricsPresets = <Preset<StratumCounterMetrics>>[
  const Preset.none(),
  Preset(
    'Tall counter',
    (context) =>
        StratumCounterMetrics.of(WidgetSize.small).copyWith(height: 24),
  ),
];

/// `None`, which leaves the picture on its own step, then one model built by
/// `copyWith` on the medium step. The avatar's picture always draws a
/// placeholder, so the model changes nothing visible.
final avatarImageMetricsPresets = <Preset<StratumMediaMetrics>>[
  const Preset.none(),
  Preset(
    'Larger placeholder icon',
    (context) =>
        StratumMediaMetrics.of(WidgetSize.medium).copyWith(iconSize: 30),
  ),
];

/// The `customSize` presets of the two avatar pages: `None`, then 12, 40, 80, 128 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final avatarCustomSizePresets = customSizePresets(const [
  12.0,
  40.0,
  80.0,
  128.0,
]);
