/// @docImport 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/target_split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Steps through ordered content one item at a time, with a previous part and
/// a next part joined as one pair.
///
/// Draws the Figma BackForwardButton: two medium IconButton boxes, a left
/// caret and a right caret, in one of three [StratumButtonStyle]s. The previous
/// part rounds its start corners and the next part its end corners; the
/// `outline` style shows the two 1 px borders meeting as a divider. Under
/// right-to-left text the previous part moves to the right and both carets
/// mirror. Each part has its own tap surface, so it shows its own hover and
/// press look, focus ring, and Tab stop. A part whose callback is null, as at
/// the first or last item, draws at half opacity in its place and size, takes
/// no Tab stop, and reads as a disabled button. A boxed style draws an 8 px
/// space on the end side; the `ghost` style draws none. A forced `state`
/// shows on both parts.
///
/// ## Use when
///
/// - A carousel, paged view, or calendar lets the user move both backward and
///   forward
///
/// ## Don't use when
///
/// - The user only returns to the previous step of a flow; use
///   [StratumBackButton] instead
///
/// ## Accessibility
///
/// - Reads two button nodes, the previous part named by
///   [previousSemanticLabel] and the next part by [nextSemanticLabel], each
///   with its enabled, disabled, and focused states; name where each goes,
///   such as "Previous month", since no text shows
/// - Holds two Tab stops, previous then next; a part whose callback is null
///   takes no stop and stays announced as unavailable, so the pair keeps its
///   place
/// - Grows each part's target to the platform minimum away from the other
///   part, so a tap in a drawn box always runs that part; under a bar that
///   keeps hit-only controls, the pair keeps its drawn size and each target
///   grows past its outer edges instead
/// - Keeps its drawn size at any text scale, since it holds no text
/// - Shows each part's name as its own tooltip on a pointer rest, keyboard
///   focus, or a long press, even while that part is disabled; one tooltip
///   shows at a time. [previousTooltip] and [nextTooltip] replace the text of
///   their part, and an empty one turns only that part's tooltip off
/// - Binds no key but Enter and Space; the view it steps through owns Escape,
///   and while a tooltip shows the first Escape closes only the tooltip
/// - Honors reduced motion by jumping the hover and press change
class StratumBackForwardButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.previousSemanticLabel,
    required this.nextSemanticLabel,
    this.previousTooltip,
    this.nextTooltip,
    this.style = StratumButtonStyle.ghost,
    double? customSize,
    super.state,
    super.disabled,
    super.themeMode,
    this.onPreviousPressed,
    this.onNextPressed,
    this.customStyle,
    this.metrics,
  }) : assert(
         previousSemanticLabel != '',
         'StratumBackForwardButton.previousSemanticLabel must not be empty.',
       ),
       assert(
         nextSemanticLabel != '',
         'StratumBackForwardButton.nextSemanticLabel must not be empty.',
       ),
       assert(
         style == StratumButtonStyle.ghost ||
             style == StratumButtonStyle.outline ||
             style == StratumButtonStyle.shaded,
         'StratumBackForwardButton.style takes ghost, outline, or shaded, '
         'the three styles its Figma set draws.',
       ),
       super(
         size: WidgetSize.medium,
         customWidth: customSize,
         customHeight: customSize,
       );

  /// Where the previous part goes, read by a screen reader as its name. Must
  /// not be empty: a debug build asserts.
  final String previousSemanticLabel;

  /// Where the next part goes, read by a screen reader as its name. Must not
  /// be empty: a debug build asserts.
  final String nextSemanticLabel;

  /// The text the previous part's tooltip shows in place of
  /// [previousSemanticLabel], read after the name; null shows the name, and an
  /// empty text turns that part's tooltip off.
  final String? previousTooltip;

  /// The text the next part's tooltip shows in place of [nextSemanticLabel],
  /// read after the name; null shows the name, and an empty text turns that
  /// part's tooltip off.
  final String? nextTooltip;

  /// Runs on a tap, Enter, or Space on the previous part; null blocks that
  /// part, as at the first item.
  final VoidCallback? onPreviousPressed;

  /// Runs on a tap, Enter, or Space on the next part; null blocks that part,
  /// as at the last item.
  final VoidCallback? onNextPressed;

  /// The Figma look: `ghost`, `outline`, or `shaded`; any other style asserts
  /// in a debug build.
  final StratumButtonStyle style;

  /// Each part's own side, glyph side, padding, radius, and colors, over the
  /// theme's; null draws the style.
  final StratumIconButtonCustomStyle? customStyle;

  /// Each part's own side, glyph side, and padding, over the medium step's;
  /// null draws the step. A custom size sets the box over it, and a
  /// [customStyle] value wins over both.
  final StratumIconButtonMetrics? metrics;

  @override
  State<StratumBackForwardButton> createState() =>
      _StratumBackForwardButtonState();
}

class _StratumBackForwardButtonState extends State<StratumBackForwardButton> {
  final FocusNode _previousFocus = FocusNode(
    debugLabel: 'StratumBackForwardButton.previous',
  );
  final FocusNode _nextFocus = FocusNode(
    debugLabel: 'StratumBackForwardButton.next',
  );

  /// Whether the previous part holds focus, so it paints over the next part
  /// and its ring shows whole.
  bool _previousFocused = false;

  @override
  void initState() {
    super.initState();
    _previousFocus.addListener(_trackFocus);
  }

  void _trackFocus() {
    if (_previousFocus.hasFocus == _previousFocused) return;
    setState(() => _previousFocused = _previousFocus.hasFocus);
  }

  @override
  void dispose() {
    _previousFocus
      ..removeListener(_trackFocus)
      ..dispose();
    _nextFocus.dispose();
    super.dispose();
  }

  /// The side of one part, as the frame draws it.
  double _sideOf(BuildContext context) {
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumIconButtonMetrics.of(step).side,
      steps: const [WidgetSize.medium],
    );
    return IconButtonFrame.boxSide(
      widget.metrics ?? StratumIconButtonMetrics.of(WidgetSize.medium),
      widget.customStyle,
      fit.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final glyph = smallGlyphOf(widget.style, tokens);
    final look = buttonLookOf(widget.style, tokens);
    final radius = Radius.circular(tokens.radius.md);
    final hitOnly =
        ButtonBarScope.tapTargetSizeOf(context) == TapTargetSize.hitOnly;
    Widget part({
      required String label,
      required String? tooltip,
      required IconData icon,
      required VoidCallback? onPressed,
      required FocusNode focusNode,
      required BorderRadiusGeometry borderRadius,
    }) {
      final frame = IconButtonFrame(
        host: widget,
        steps: const [WidgetSize.medium],
        metricsOf: StratumIconButtonMetrics.of,
        metrics: widget.metrics,
        semanticLabel: label,
        tooltip: tooltip,
        look: look,
        isShaded: widget.style == StratumButtonStyle.shaded,
        restForeground: glyph.rest,
        activeForeground: glyph.active,
        content: (context, foreground, glyphSide) =>
            Icon(icon, size: glyphSide, color: foreground),
        borderRadius: borderRadius,
        tapTargetSize: hitOnly
            ? TapTargetSize.hitOnly
            : TapTargetSize.shrinkWrap,
        disabledNode: true,
        focusNode: focusNode,
        onPressed: onPressed,
        customStyle: widget.customStyle,
      );
      return frame;
    }

    return spacedButton(
      button: TargetSplitLayout(
        main: part(
          label: widget.previousSemanticLabel,
          tooltip: widget.previousTooltip,
          icon: PhosphorIconsRegular.caretLeft,
          onPressed: widget.onPreviousPressed,
          focusNode: _previousFocus,
          borderRadius: BorderRadiusDirectional.horizontal(start: radius),
        ),
        menu: part(
          label: widget.nextSemanticLabel,
          tooltip: widget.nextTooltip,
          icon: PhosphorIconsRegular.caretRight,
          onPressed: widget.onNextPressed,
          focusNode: _nextFocus,
          borderRadius: BorderRadiusDirectional.horizontal(end: radius),
        ),
        menuWidth: _sideOf(context),
        seam: 0,
        minimumTarget: TapTargetSize.currentMinimum,
        textDirection: Directionality.of(context),
        mainOnTop: _previousFocused,
        hitOnly: hitOnly,
      ),
      style: widget.style,
      theme: tokens,
      start: false,
      end: true,
    );
  }
}
