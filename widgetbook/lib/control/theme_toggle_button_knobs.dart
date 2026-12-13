import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumThemeToggleButton` constructor param, the `argsType`
/// of its stories.
///
/// `onChanged` has no field: the story passes a callback that reports
/// `onChanged called`.
class ThemeToggleButtonKnobs {
  const ThemeToggleButtonKnobs({
    this.mode = ThemeMode.light,
    required this.semanticLabel,
    required this.lightModeLabel,
    required this.darkModeLabel,
    required this.systemModeLabel,
    required this.tooltip,
    this.style = StratumButtonStyle.ghost,
    this.size,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final ThemeMode mode;
  final Preset<String> semanticLabel;
  final Preset<String> lightModeLabel;
  final Preset<String> darkModeLabel;
  final Preset<String> systemModeLabel;
  final Preset<String> tooltip;
  final StratumButtonStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumIconButtonCustomStyle> customStyle;
  final Preset<StratumIconButtonMetrics> metrics;
}

/// `None`, which reads the built-in "Theme", then a caller's own name.
final themeToggleButtonLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('App colors', (context) => 'App colors'),
];

/// `None`, which reads the built-in "Light", then a caller's own name.
final themeToggleButtonLightPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Day', (context) => 'Day'),
];

/// `None`, which reads the built-in "Dark", then a caller's own name.
final themeToggleButtonDarkPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Night', (context) => 'Night'),
];

/// `None`, which reads the built-in "System", then a caller's own name.
final themeToggleButtonSystemPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Auto', (context) => 'Auto'),
];

/// `None`, which leaves a button on the step its size picks, then two models
/// built by `copyWith` on the medium step: a larger glyph with no padding, and
/// a wider box.
final themeToggleButtonMetricsPresets = <Preset<StratumIconButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Larger glyph',
    (context) =>
        StratumIconButtonMetrics.of(WidgetSize.medium)
            .copyWith(glyphSide: 28, padding: 6),
  ),
  Preset(
    'Wider box',
    (context) =>
        StratumIconButtonMetrics.of(WidgetSize.medium).copyWith(side: 56),
  ),
];

/// `None`, then three own looks: a larger box and glyph, square corners, and
/// brand colors.
final themeToggleButtonCustomStylePresets =
    <Preset<StratumIconButtonCustomStyle>>[
      const Preset.none(),
      Preset(
        'Larger',
        (context) =>
            const StratumIconButtonCustomStyle(side: 64, glyphSide: 32),
      ),
      Preset(
        'Square corners',
        (context) =>
            const StratumIconButtonCustomStyle(borderRadius: BorderRadius.zero),
      ),
      Preset(
        'Brand colors',
        (context) => StratumIconButtonCustomStyle(
          background: context.theme.color.background.subtle.brand,
          foreground: context.theme.color.icon.color.brand,
          borderColor: context.theme.color.border.color.brand,
        ),
      ),
    ];

/// The `customSize` presets of the theme toggle button: `None`, then 28, 36,
/// 52, 64 px, one under the medium side and the rest around and above it.
final themeToggleButtonCustomSizePresets = customSizePresets(const [
  28.0,
  36.0,
  52.0,
  64.0,
]);
