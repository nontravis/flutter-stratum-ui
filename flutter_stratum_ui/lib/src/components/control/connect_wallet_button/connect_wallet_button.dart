/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/social_button/social_button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_wallet_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/brand_button_frame.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Starts connecting a crypto wallet, drawing the wallet's mark and name.
///
/// Draws the Figma ConnectWalletButton: one of three [StratumBrandButtonStyle]s
/// at the four steps [StratumBrandButtonMetrics] holds (small 32, medium 40,
/// large 48, and huge 56), for the [wallet] record it is given, a built-in
/// [StratumWalletBrand] member or one an app builds. The mark sits at the
/// leading edge and the label is centered in the space after it. The button
/// fills a bounded width and hugs its content in an unbounded one. A label that
/// does not fit, or a larger text scale, wraps onto more lines and grows the
/// button taller; it is never cut with an ellipsis. A
/// tap, Enter, or Space runs [onPressed] through the tap surface of
/// [StratumInkWell], which brings the focus ring and a target grown to the
/// platform minimum around the drawn size.
///
/// ## Use when
///
/// - A screen lets people connect a crypto wallet the app supports, such as
///   MetaMask or Ledger
///
/// ## Don't use when
///
/// - The action is not connecting a wallet; use [StratumButton] instead
/// - The person signs in with a social account; use [StratumSocialButton]
///   instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] when set, else the built-in connect phrase naming
///   the wallet, as the name of its one button node, also when [showLabel]
///   hides the label
/// - Hides the mark and the visible label from the screen reader so the name
///   is read once
/// - While [loading], keeps its size, focus, and Tab stop but runs nothing on
///   a tap, Enter, or Space; reads the name, then [loadingLabel] or the
///   built-in loading label
/// - With a null [onPressed], reads as disabled and runs nothing
/// - Scales the label with the text size and wraps it; the button grows taller
/// - Honors reduced motion by jumping the hover and press change and stopping
///   the spinner on a still frame
class StratumConnectWalletButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.wallet,
    this.label,
    this.semanticLabel,
    this.loadingLabel,
    this.showLabel = true,
    this.style = StratumBrandButtonStyle.outline,
    super.size,
    super.customHeight,
    super.state,
    bool disabled = false,
    super.loading,
    super.themeMode,
    required this.onPressed,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
  }) : assert(
         label != '',
         'StratumConnectWalletButton.label must not be empty.',
       ),
       assert(
         semanticLabel != '',
         'StratumConnectWalletButton.semanticLabel must not be empty; pass '
         'null for the built-in connect phrase.',
       ),
       assert(
         loadingLabel != '',
         'StratumConnectWalletButton.loadingLabel must not be empty; pass '
         'null for the built-in loading label.',
       ),
       super(disabled: disabled || onPressed == null);

  /// The wallet whose name, mark, and filled colors the button draws.
  final StratumWalletBrand wallet;

  /// The text beside the mark; null shows the built-in label filled with the
  /// wallet's name. Must not be empty: a debug build asserts.
  final String? label;

  /// What a screen reader reads as the button's name; null reads the built-in
  /// connect phrase filled with the wallet's name, whatever the label shows.
  /// Must not be empty: a debug build asserts.
  final String? semanticLabel;

  /// What a screen reader reads after the name while [loading]; null stands
  /// for the built-in loading label. Never shows on screen. Must not be empty:
  /// a debug build asserts.
  final String? loadingLabel;

  /// Whether the label draws; false draws the mark alone in a square of the
  /// button's height, and a screen reader still reads the name.
  final bool showLabel;

  /// The Figma look of the fill, border, label, and mark colors.
  final StratumBrandButtonStyle style;

  /// Runs on a tap, Enter, or Space; null disables the button.
  final VoidCallback? onPressed;

  /// This button's own height, mark side, padding, radius, and colors, over
  /// the theme's; null draws the step.
  final StratumBrandButtonCustomStyle? customStyle;

  /// This button's own lengths over the step's; null draws the step. A
  /// [customHeight] or [customStyle] value wins over its height, and a
  /// [customStyle] value over the rest. The label size and the padding follow
  /// [size], so a metrics height alone does not change them.
  final StratumBrandButtonMetrics? metrics;

  /// The stroke and inset of the busy spinner, whose box stays the mark side;
  /// null draws the spinner's step of that side.
  final StratumSpinnerMetrics? spinnerMetrics;

  @override
  State<StratumConnectWalletButton> createState() =>
      _StratumConnectWalletButtonState();
}

class _StratumConnectWalletButtonState
    extends State<StratumConnectWalletButton> {
  @override
  Widget build(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final name = widget.wallet.name;
    return BrandButtonFrame(
      host: widget,
      label: widget.label ?? labels.walletButtonLabel(name),
      semanticLabel: widget.semanticLabel ?? labels.connectWalletLabel(name),
      loadingLabel: widget.loadingLabel,
      showLabel: widget.showLabel,
      mark: widget.wallet.markOf(widget.style),
      filledBackground: widget.wallet.filledBackground,
      filledForeground: widget.wallet.filledForeground,
      filledHoverTone: widget.wallet.filledHoverTone,
      style: widget.style,
      onPressed: widget.onPressed,
      customStyle: widget.customStyle,
      metrics: widget.metrics,
      spinnerMetrics: widget.spinnerMetrics,
      mediumHorizontalSpace: (theme) => theme.space.xs,
    );
  }
}
