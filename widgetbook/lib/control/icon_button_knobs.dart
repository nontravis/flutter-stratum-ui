import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumIconButton` constructor param, the `argsType` of its
/// stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class IconButtonKnobs {
  const IconButtonKnobs({
    required this.icon,
    this.semanticLabel = 'Delete comment',
    this.style = StratumIconButtonStyle.filledBrand,
    this.size,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    required this.loadingLabel,
    this.themeMode,
    this.progress,
    required this.customStyle,
  });

  final RequiredPreset<IconData> icon;
  final String semanticLabel;
  final StratumIconButtonStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final Preset<String> loadingLabel;
  final ThemeMode? themeMode;
  final double? progress;
  final Preset<StratumIconButtonCustomStyle> customStyle;
}

/// The `customSize` presets of the icon button: `None`, then 28, 36, 52, 64 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final iconButtonCustomSizePresets = customSizePresets(const [
  28.0,
  36.0,
  52.0,
  64.0,
]);
