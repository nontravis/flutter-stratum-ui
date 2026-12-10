/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_social_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/brand_button_frame.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Starts a sign-in or sign-up with a social identity provider, drawing the
/// provider's mark and name.
///
/// Draws the Figma SocialButton: one of three [StratumBrandButtonStyle]s at
/// the four steps [StratumBrandButtonMetrics] holds (small 32, medium 40,
/// large 48, and huge 56), for the [brand] record it is given, a built-in
/// [StratumSocialBrand] member or one an app builds. The
/// mark sits at the leading edge and the label is centered in the space after
/// it. The button fills a bounded width and hugs its content in an unbounded
/// one. A label that does not fit, or a larger text scale, wraps onto more
/// lines and grows the button taller; it is never cut with an ellipsis. A
/// tap, Enter, or Space runs [onPressed] through the tap surface of
/// [StratumInkWell], which brings the focus ring and a target grown to the
/// platform minimum around the drawn size.
///
/// ## Use when
///
/// - A sign-in or sign-up screen lets people authenticate with a social
///   account the app supports, such as Google or Apple
///
/// ## Don't use when
///
/// - The action is not authentication; use [StratumButton] instead
/// - The person connects a crypto wallet; use a connect-wallet button instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] when set, else the label, as the name of its one
///   button node, also when [showTitle] hides the label
/// - Hides the mark and the visible label from the screen reader so the name
///   is read once
/// - While [loading], keeps its size, focus, and Tab stop but runs nothing on
///   a tap, Enter, or Space; reads the name, then [loadingLabel] or the
///   built-in loading label
/// - With a null [onPressed], reads as disabled and runs nothing
/// - Scales the label with the text size and wraps it; the button grows taller
/// - Honors reduced motion by jumping the hover and press change and stopping
///   the spinner on a still frame
class StratumSocialButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.brand,
    this.label,
    this.semanticLabel,
    this.loadingLabel,
    this.showTitle = true,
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
  }) : assert(label != '', 'StratumSocialButton.label must not be empty.'),
       assert(
         semanticLabel != '',
         'StratumSocialButton.semanticLabel must not be empty; pass null to '
         'name the button by its label.',
       ),
       assert(
         loadingLabel != '',
         'StratumSocialButton.loadingLabel must not be empty; pass null for '
         'the built-in loading label.',
       ),
       super(disabled: disabled || onPressed == null);

  /// The provider whose name, mark, and filled colors the button draws.
  final StratumSocialBrand brand;

  /// The text beside the mark; null shows the built-in label filled with the
  /// provider's name. Must not be empty: a debug build asserts.
  final String? label;

  /// What a screen reader reads as the button's name in place of the label;
  /// null names the button by its label. Must not be empty: a debug build
  /// asserts.
  final String? semanticLabel;

  /// What a screen reader reads after the name while [loading]; null stands
  /// for the built-in loading label. Never shows on screen. Must not be empty:
  /// a debug build asserts.
  final String? loadingLabel;

  /// Whether the label draws; false draws the mark alone in a square of the
  /// button's height, and a screen reader still reads the name.
  final bool showTitle;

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
  State<StratumSocialButton> createState() => _StratumSocialButtonState();
}

class _StratumSocialButtonState extends State<StratumSocialButton> {
  @override
  Widget build(BuildContext context) {
    final label =
        widget.label ??
        builtInLabelsOf(context).socialButtonLabel(widget.brand.name);
    return BrandButtonFrame(
      host: widget,
      label: label,
      semanticLabel: widget.semanticLabel ?? label,
      loadingLabel: widget.loadingLabel,
      showLabel: widget.showTitle,
      mark: widget.brand.markOf(widget.style),
      filledBackground: widget.brand.filledBackground,
      filledForeground: widget.brand.filledForeground,
      filledHoverTone: widget.brand.filledHoverTone,
      style: widget.style,
      onPressed: widget.onPressed,
      customStyle: widget.customStyle,
      metrics: widget.metrics,
      spinnerMetrics: widget.spinnerMetrics,
    );
  }
}
