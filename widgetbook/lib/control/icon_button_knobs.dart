import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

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
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final Preset<String> loadingLabel;
  final ThemeMode? themeMode;
  final double? progress;
  final Preset<StratumIconButtonCustomStyle> customStyle;
}
