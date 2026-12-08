import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// The body [StratumFilterButton] and [StratumSortButton] share: a small
/// icon button at the small, medium, or large step, with a [StratumCounter]
/// laid at the top end corner of its box while [count] is above 0.
///
/// Package-internal: the host widget owns the disabled wrapper and the checks
/// of its style and label. The counter sits outside the box's layout, so the
/// box and its tap target keep their size at any count and text scale, and it
/// takes no pointer and adds no screen reader node of its own: the count
/// reaches the screen reader as the button's value. A [count] below 0 reads
/// as 0.
class CountedButton extends StatelessWidget {
  const new({
    super.key,
    required this.host,
    required this.glyph,
    required this.semanticLabel,
    required this.count,
    required this.style,
    required this.showLeadingSpace,
    required this.showTrailingSpace,
    required this.onPressed,
    required this.customStyle,
    required this.metrics,
  });

  /// The widget whose size, state, disabled, and theme mode the body draws.
  final StratumStatefulWidget host;

  /// The glyph, drawn at the step's glyph side.
  final IconData glyph;

  /// The name a screen reader reads.
  final String semanticLabel;

  /// How many criteria are on; 0 or less draws the rest glyph and no counter.
  final int count;

  /// The look of the box.
  final StratumButtonStyle style;

  /// Whether a boxed style draws its 8 px space on the leading side.
  final bool showLeadingSpace;

  /// Whether a boxed style draws its 8 px space on the trailing side.
  final bool showTrailingSpace;

  /// Runs on a tap, Enter, or Space.
  final VoidCallback? onPressed;

  /// The host's own side, glyph side, padding, radius, and colors.
  final StratumIconButtonCustomStyle? customStyle;

  /// The host's own side, glyph side, and padding, over the step's.
  final StratumIconButtonMetrics? metrics;

  /// The steps the Figma sets draw, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The step of [size] among the three the Figma sets draw; an undrawn size
  /// takes the nearest.
  static StratumIconButtonMetrics _metricsOf(WidgetSize size) =>
      StratumIconButtonMetrics.of(switch (size) {
        WidgetSize.extraTiny => WidgetSize.small,
        WidgetSize.tiny => WidgetSize.small,
        WidgetSize.small => WidgetSize.small,
        WidgetSize.medium => WidgetSize.medium,
        WidgetSize.large => WidgetSize.large,
        WidgetSize.huge => WidgetSize.large,
        WidgetSize.extraHuge => WidgetSize.large,
      });

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: host.themeMode);
    final shown = count > 0 ? count : 0;
    final glyphs = smallGlyphOf(style, tokens);
    final button = IconButtonFrame(
      host: host,
      steps: _steps,
      metricsOf: _metricsOf,
      metrics: metrics,
      semanticLabel: semanticLabel,
      semanticValue: shown > 0 ? '$shown' : null,
      look: buttonLookOf(style, tokens),
      restForeground: shown > 0 ? glyphs.active : glyphs.rest,
      activeForeground: glyphs.active,
      content: (context, foreground, glyphSide) =>
          Icon(glyph, size: glyphSide, color: foreground),
      onPressed: onPressed,
      customStyle: customStyle,
    );
    return spacedButton(
      button: StackLayout(
        clipBehavior: Clip.none,
        children: [
          button,
          if (shown > 0)
            PositionedDirectional(
              top: 0,
              end: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: MediaQuery.withNoTextScaling(
                    child: StratumCounter(
                      count: shown,
                      variant: StratumCounterVariant.filled,
                      color: StratumBadgeColor.blue,
                      size: WidgetSize.small,
                      themeMode: host.themeMode,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      style: style,
      theme: tokens,
      start: showLeadingSpace,
      end: showTrailingSpace,
    );
  }
}
