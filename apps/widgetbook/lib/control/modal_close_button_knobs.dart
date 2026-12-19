import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumModalCloseButton` constructor param, the `argsType`
/// of its stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class ModalCloseButtonKnobs {
  const ModalCloseButtonKnobs({
    this.semanticLabel = 'Close settings',
    required this.escLabel,
    required this.tooltip,
    this.showEscHint = true,
    this.size,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final String semanticLabel;
  final Preset<String> escLabel;
  final Preset<String> tooltip;
  final bool showEscHint;
  final WidgetSize? size;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumModalCloseButtonCustomStyle> customStyle;
  final Preset<StratumModalCloseButtonMetrics> metrics;
}

/// `None`, which leaves a button on the step its size picks, then two models
/// built by `copyWith` on the medium step: a larger glyph with no padding, and
/// a wider box.
final modalCloseButtonMetricsPresets = <Preset<StratumModalCloseButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Larger glyph',
    (context) =>
        StratumModalCloseButtonMetrics.of(WidgetSize.medium)
            .copyWith(glyphSide: 28, padding: 4),
  ),
  Preset(
    'Wider box',
    (context) =>
        StratumModalCloseButtonMetrics.of(WidgetSize.medium).copyWith(side: 56),
  ),
];

/// `None`, then three own looks: a larger box and glyph, square corners, and
/// brand colors.
final modalCloseButtonCustomStylePresets =
    <Preset<StratumModalCloseButtonCustomStyle>>[
      const Preset.none(),
      Preset(
        'Larger',
        (context) =>
            const StratumModalCloseButtonCustomStyle(side: 56, glyphSide: 28),
      ),
      Preset(
        'Square corners',
        (context) => const StratumModalCloseButtonCustomStyle(
          borderRadius: BorderRadius.zero,
        ),
      ),
      Preset(
        'Brand colors',
        (context) => StratumModalCloseButtonCustomStyle(
          background: context.theme.color.background.subtle.brand,
          foreground: context.theme.color.icon.color.brand,
          borderColor: context.theme.color.border.color.brand,
        ),
      ),
    ];

/// The `customSize` presets of the modal close button: `None`, then 24, 28,
/// 36, 52 px, around the two sides the Figma set draws.
final modalCloseButtonCustomSizePresets = customSizePresets(const [
  24.0,
  28.0,
  36.0,
  52.0,
]);
