import 'dart:math' as math;

import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Points from running text to a related page or an outside resource, as a
/// standalone link in the reading flow.
///
/// Draws the Figma LinkText: the words in the link color with an underline
/// that deepens on hover and press, and, when it is external, the outside-link
/// icon after them. A tap, click, or Enter runs [onPressed]; the package
/// never opens an address, so the app does. Space does not press it: it
/// passes to the page, which scrolls where the platform's shortcuts bind
/// Space to scrolling. The tap target grows to the platform minimum around
/// the drawn row. A [customHeight] picks the larger of the two sizes whose
/// line of words fits it; a [customWidth] sets the width the words wrap
/// inside, never narrower than an external link's icon and its gap, and the
/// tap target still grows to the platform minimum around it, so the laid-out
/// box is never smaller than that minimum.
///
/// On a `MediaPlate`, the words, icon, and underline take the plate's color;
/// the underline is whole and doubles in thickness on hover and press.
///
/// ## Use when
///
/// - A sentence or paragraph points to another page or an outside resource,
///   such as "terms & conditions" in a consent line
/// - The link leaves the product; set [isExternal] so the icon and the
///   screen reader say so, unless it sits in a feedback surface that marks it
///
/// ## Don't use when
///
/// - The link is the main call to action, or it submits, saves, or deletes;
///   use a button instead
/// - The tap moves between top-level sections of the app; use the
///   navigation instead
///
/// ## Accessibility
///
/// - Reads as a link labelled by [text]; an external link adds the built-in
///   "opens in a new tab", or [externalLabel], to that label
/// - Is a Tab stop in reading order while enabled; a disabled link, or one
///   with a null [onPressed], is none and reads disabled, drawn in its normal
///   look in grayscale at the theme's disabled opacity
/// - Keeps the link recognizable without color by the underline and the icon
/// - Keeps the hover and press color fade under reduced motion, since only
///   movement is cut and this link moves nothing
class StratumLinkText extends StratumStatelessWidget {
  const new({
    super.key,
    required this.text,
    this.isExternal,
    this.externalLabel,
    this.semanticLabel,
    this.underlined = true,
    super.size,
    super.customWidth,
    super.customHeight,
    super.state,
    super.disabled,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
  }) : assert(
         size == null || size == WidgetSize.medium || size == WidgetSize.small,
         'StratumLinkText.size must be WidgetSize.medium or WidgetSize.small.',
       ),
       assert(text != '', 'StratumLinkText.text must not be empty.'),
       assert(
         externalLabel != '',
         'StratumLinkText.externalLabel must not be empty; pass null for the '
         'built-in label.',
       ),
       assert(
         semanticLabel != '',
         'StratumLinkText.semanticLabel must not be empty; pass null to read '
         'the text.',
       );

  /// The words of the link. Must not be empty: a debug build asserts.
  final String text;

  /// Runs on a tap, a click, or Enter; null disables the link.
  final VoidCallback? onPressed;

  /// Whether the link leaves the product: it shows the outside-link icon
  /// and a screen reader reads the external label after [text].
  ///
  /// Null takes the mark of the feedback surface that holds the link, else
  /// false.
  final bool? isExternal;

  /// What a screen reader reads after [text] of an external link; null
  /// stands for the built-in label. Never shows on screen. Must not be
  /// empty: a debug build asserts.
  final String? externalLabel;

  /// What a screen reader reads in place of [text]; null reads [text]. The
  /// link keeps its role, focus, and tap, and an external link still adds
  /// its external label. Never shows on screen. Must not be empty: a debug
  /// build asserts.
  final String? semanticLabel;

  /// Whether the words carry an underline in every state.
  final bool underlined;

  /// This link's own text size and icon side, over the size's; null draws
  /// the size's.
  final StratumLinkTextMetrics? metrics;

  /// This link's own colors, over the app-wide ones and the theme's.
  final StratumLinkTextStyle? customStyle;

  /// The sizes the design draws, ascending.
  static const List<WidgetSize> _steps = [WidgetSize.small, WidgetSize.medium];

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    // The link reads no entry of the componentDefaults styles map; one
    // registered under StratumLinkText is a mistake.
    assert(
      debugCheckNoComponentStyle(
        context,
        StratumLinkText,
        StratumLinkTextStyle,
      ),
      'unreachable: debugCheckNoComponentStyle either returns true or throws',
    );
    final appWide = StratumComponentDefaults.partsOf<StratumLinkTextStyle>(
      context,
      StratumLinkText,
    );
    final scope = FeedbackSlotScope.maybeOf(context, slot: this);
    final mode = themeMode ?? scope?.linkThemeMode;
    final theme = StratumTheme.of(context, themeMode: mode);
    final fit = _LinkBox(this, scope?.linkSize).resolveBoxSize(
      context,
      boxOf: (step) => _lineHeight(context, step),
      steps: _steps,
    );
    final width = fit.width;
    final isExternal = this.isExternal ?? scope?.linkIsExternal ?? false;
    final iconSide = (metrics ?? StratumLinkTextMetrics.of(fit.step)).iconSize;
    final surfaceStyle = scope?.linkStyle?.over(appWide) ?? appWide;
    // The base wrapper dims nothing (see [dimsWhenDisabled]); this one draws
    // the normal look faded in gray, and the surface reports the disabled
    // node of a null `onPressed`, so it adds none.
    return StratumDisabled(
      disabled: disabled || onPressed == null,
      grayscale: true,
      contributesSemantics: false,
      child: LinkSurface(
        text: text,
        onPressed: _tap(scope),
        isExternal: isExternal,
        externalLabel: externalLabel,
        semanticLabel: semanticLabel,
        underlined: underlined,
        width: width == null || !isExternal
            ? width
            : math.max(width, iconSide + theme.space.xs5),
        size: fit.step,
        metrics: metrics,
        style: customStyle?.over(surfaceStyle) ?? surfaceStyle,
        forcedState: state,
        themeMode: mode,
      ),
    );
  }

  /// The tap of an active link: [onPressed], then the surface's after-press
  /// hook while the link is one of its slot widgets.
  VoidCallback? _tap(FeedbackSlotScope? scope) {
    final press = onPressed;
    final afterPress = scope?.afterPress;
    final isSlot = scope?.slots?.any((slot) => identical(slot, this));
    if (press == null || afterPress == null || isSlot != true) return press;
    return () {
      press();
      afterPress();
    };
  }

  /// The height of one line of the words at [step].
  double _lineHeight(BuildContext context, WidgetSize step) {
    final words = StratumTextStyle.body
        .size(StratumLinkTextMetrics.of(step).textSize.value)
        .colorPrimary
        .build(context);
    return words.fontSize! * (words.height ?? 1);
  }
}

/// The props of one link that resolve its box on the size of the feedback
/// surface around it when the link sets none.
class _LinkBox with StratumWidgetProps {
  new(this._link, this._surfaceSize);

  final StratumLinkText _link;
  final WidgetSize? _surfaceSize;

  @override
  WidgetSize resolveDefaultSize(BuildContext context) =>
      _link.size ?? _surfaceSize ?? _link.resolveDefaultSize(context);

  @override
  WidgetSize? get size => _link.size;

  @override
  double? get customWidth => _link.customWidth;

  @override
  double? get customHeight => _link.customHeight;

  @override
  ColorEnum? get color => _link.color;

  @override
  ThemeMode? get themeMode => _link.themeMode;

  @override
  WindowSize? get windowSize => _link.windowSize;

  @override
  FullWidgetState get state => _link.state;

  @override
  FeedbackState? get feedbackState => _link.feedbackState;

  @override
  bool get disabled => _link.disabled;

  @override
  bool get loading => _link.loading;
}
