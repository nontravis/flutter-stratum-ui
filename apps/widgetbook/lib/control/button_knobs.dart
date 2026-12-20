import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumButton` constructor param, the `argsType` of its
/// stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class ButtonKnobs {
  const ButtonKnobs({
    this.label = 'Save changes',
    this.semanticLabel,
    required this.leadingIcon,
    required this.trailingIcon,
    required this.badgeText,
    required this.badgeIcon,
    required this.shortcut,
    required this.loadingLabel,
    this.progress,
    this.style = StratumButtonStyle.filledBrand,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    required this.spinnerMetrics,
    required this.progressBarMetrics,
  });

  final String label;
  final String? semanticLabel;
  final Preset<IconData> leadingIcon;
  final Preset<IconData> trailingIcon;
  final Preset<String> badgeText;
  final Preset<IconData> badgeIcon;
  final Preset<StratumKeyboardShortcut> shortcut;
  final Preset<String> loadingLabel;
  final double? progress;
  final StratumButtonStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<StratumButtonCustomStyle> customStyle;
  final Preset<StratumButtonMetrics> metrics;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
  final Preset<StratumProgressBarMetrics> progressBarMetrics;
}

/// `None`, then four glyphs a button commonly carries.
final buttonIconPresets = <Preset<IconData>>[
  const Preset.none(),
  Preset('Check', (context) => PhosphorIconsRegular.check),
  Preset('Arrow right', (context) => PhosphorIconsRegular.arrowRight),
  Preset('Plus', (context) => PhosphorIconsRegular.plus),
  Preset('Paper plane', (context) => PhosphorIconsRegular.paperPlaneTilt),
];

/// `None`, then a count and a word.
final buttonBadgePresets = <Preset<String>>[
  const Preset.none(),
  Preset('Count', (context) => '233'),
  Preset('Word', (context) => 'New'),
];

/// `None`, then two shortcuts; the Playground declares both in a scope above
/// the button.
final buttonShortcutPresets = <Preset<StratumKeyboardShortcut>>[
  const Preset.none(),
  Preset(
    'Primary S',
    (context) => StratumKeyboardShortcut(
      id: 'save',
      keys: const [StratumKey.primary(), StratumKey.character('S')],
      onInvoked: reportCallback(context, 'shortcut'),
    ),
  ),
  Preset(
    'Primary Shift P',
    (context) => StratumKeyboardShortcut(
      id: 'palette',
      keys: const [
        StratumKey.primary(),
        StratumKey.shift(),
        StratumKey.character('P'),
      ],
      onInvoked: reportCallback(context, 'shortcut'),
    ),
  ),
];

/// `None`, which leaves a button on the step its size picks, then three models
/// built by `copyWith` on the medium step: a taller box, larger type, and wider
/// padding.
final buttonMetricsPresets = <Preset<StratumButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Taller',
    (context) =>
        StratumButtonMetrics.of(WidgetSize.medium).copyWith(height: 56),
  ),
  Preset(
    'Larger type',
    (context) =>
        StratumButtonMetrics.of(WidgetSize.medium)
            .copyWith(labelSize: FontSize.s18),
  ),
  Preset(
    'Wider padding',
    (context) =>
        StratumButtonMetrics.of(WidgetSize.medium)
            .copyWith(horizontalPadding: 28),
  ),
];

/// `None`, which leaves the busy arc on the step its side picks, then one
/// model built by `copyWith` on the medium step with a 4 px stroke; the arc's
/// box stays the step's spinner side.
final buttonSpinnerMetricsPresets = <Preset<StratumSpinnerMetrics>>[
  const Preset.none(),
  Preset(
    'Thick arc',
    (context) =>
        StratumSpinnerMetrics.of(WidgetSize.medium).copyWith(stroke: 4),
  ),
];

/// `None`, which leaves the busy bar on the small step, then one model built
/// by `copyWith` on the small step at 6 px.
final buttonBarMetricsPresets = <Preset<StratumProgressBarMetrics>>[
  const Preset.none(),
  Preset(
    'Thick track',
    (context) =>
        StratumProgressBarMetrics.of(WidgetSize.small).copyWith(thickness: 6),
  ),
];

/// The `customWidth` presets of the a button: `None`, then 160, 240, 320 px.
///
/// Each is wider than the content of the default label, so it never wraps it.
final buttonCustomWidthPresets = customSizePresets(const [160.0, 240.0, 320.0]);

/// The `customHeight` presets of the a button: `None`, then 36, 44, 52, 64 px.
///
/// One sits under the smallest step, one above the largest, and the rest
/// between steps.
final buttonCustomHeightPresets = customSizePresets(const [
  36.0,
  44.0,
  52.0,
  64.0,
]);
