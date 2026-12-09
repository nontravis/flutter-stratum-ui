import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_mark_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_wallet_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_circle_flags.g.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumConnectWalletButton` constructor param, the
/// `argsType` of its stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class ConnectWalletButtonKnobs {
  const ConnectWalletButtonKnobs({
    required this.wallet,
    this.label,
    this.semanticLabel,
    required this.loadingLabel,
    this.showLabel = true,
    this.style = StratumBrandButtonStyle.outline,
    this.size,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    required this.spinnerMetrics,
  });

  final RequiredPreset<StratumWalletBrand> wallet;
  final String? label;
  final String? semanticLabel;
  final Preset<String> loadingLabel;
  final bool showLabel;
  final StratumBrandButtonStyle style;
  final WidgetSize? size;
  final Preset<double> customHeight;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<StratumBrandButtonCustomStyle> customStyle;
  final Preset<StratumBrandButtonMetrics> metrics;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
}

/// The wallet an app builds for itself: a name, one mark for every style,
/// and its own filled colors.
///
/// The mark reuses a flag the package ships, since an app would pass its own
/// compiled artwork here.
const appBuiltWallet = StratumWalletBrand(
  name: 'Siam ID',
  filledMark: _appMark,
  outlineMark: _appMark,
  shadedMark: _appMark,
  filledBackground: Color(0xFF5B2A86),
  filledForeground: Color(0xFFFFFFFF),
);

const _appMark = [
  StratumBrandMarkLayer(
    artwork: StratumCircleFlags.thailand,
    followsForeground: false,
  ),
];

/// The four built-in wallets, then one an app builds.
final connectWalletButtonWalletPresets = <RequiredPreset<StratumWalletBrand>>[
  RequiredPreset('MetaMask', (context) => StratumWalletBrand.metaMask),
  RequiredPreset(
    'Coinbase Wallet',
    (context) => StratumWalletBrand.coinbaseWallet,
  ),
  RequiredPreset('Ledger', (context) => StratumWalletBrand.ledger),
  RequiredPreset(
    'WalletConnect',
    (context) => StratumWalletBrand.walletConnect,
  ),
  RequiredPreset('App-built', (context) => appBuiltWallet),
];

/// `None`, which reads the built-in loading label, then a caller's own.
final connectWalletButtonLoadingLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Signing in', (context) => 'Signing in'),
];

/// `None`, which leaves a button on the step its size picks, then three models
/// built by `copyWith` on the medium step: a taller box, a larger mark, and a
/// wider gap.
final connectWalletButtonMetricsPresets = <Preset<StratumBrandButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Taller',
    (context) =>
        StratumBrandButtonMetrics.of(WidgetSize.medium).copyWith(height: 56),
  ),
  Preset(
    'Larger mark',
    (context) =>
        StratumBrandButtonMetrics.of(WidgetSize.medium).copyWith(markSide: 32),
  ),
  Preset(
    'Wider gap',
    (context) =>
        StratumBrandButtonMetrics.of(WidgetSize.medium).copyWith(gap: 16),
  ),
];

/// `None`, which leaves the busy arc on the step its side picks, then one
/// model built by `copyWith` on the medium step with a 4 px stroke; the arc's
/// box stays the mark side.
final connectWalletButtonSpinnerMetricsPresets =
    <Preset<StratumSpinnerMetrics>>[
      const Preset.none(),
      Preset(
        'Thick arc',
        (context) =>
            StratumSpinnerMetrics.of(WidgetSize.medium).copyWith(stroke: 4),
      ),
    ];

/// `None`, then three own looks: a taller box with a larger mark, square
/// corners, and brand colors.
final connectWalletButtonCustomStylePresets =
    <Preset<StratumBrandButtonCustomStyle>>[
      const Preset.none(),
      Preset(
        'Taller',
        (context) =>
            const StratumBrandButtonCustomStyle(height: 64, markSide: 32),
      ),
      Preset(
        'Square corners',
        (context) => const StratumBrandButtonCustomStyle(
          borderRadius: BorderRadius.zero,
        ),
      ),
      Preset(
        'Brand colors',
        (context) => StratumBrandButtonCustomStyle(
          background: context.theme.color.background.subtle.brand,
          foreground: context.theme.color.text.color.brand,
          borderColor: context.theme.color.border.color.brand,
        ),
      ),
    ];

/// The `customHeight` presets of the connect wallet button: `None`, then 32,
/// 44, 56, 64 px.
///
/// One sits under the medium step, one between the steps, and two above the
/// large step.
final connectWalletButtonCustomHeightPresets = customSizePresets(const [
  32.0,
  44.0,
  56.0,
  64.0,
]);
