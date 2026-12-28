/// @docImport 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The body [StratumFilterButton] and [StratumSortButton] share: a small
/// icon button at the small, medium, or large step, with a [StratumCounter]
/// laid off the top end corner of its glyph while [count] is above 0.
///
/// Package-internal: the host widget owns the disabled wrapper and the checks
/// of its style and label. The counter sits outside the glyph's layout and may
/// overflow the box, so the box and its tap target keep their size at any count
/// and text scale, and it takes no pointer and adds no screen reader node of
/// its own: the count reaches the screen reader as the button's value. A
/// [count] below 0 reads as 0.
class CountedButton extends StatelessWidget {
  const new({
    super.key,
    required this.host,
    required this.glyph,
    required this.semanticLabel,
    required this.count,
    required this.tooltip,
    required this.showLeadingSpace,
    required this.showTrailingSpace,
    required this.style,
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

  /// The text the tooltip shows in place of the name; null shows the name,
  /// and an empty text turns the tooltip off. The tooltip never shows [count].
  final String? tooltip;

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

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: host.themeMode);
    final shown = count > 0 ? count : 0;
    final glyphs = smallGlyphOf(style, tokens);
    final button = IconButtonFrame(
      host: host,
      steps: IconButtonFrame.threeSteps,
      metricsOf: IconButtonFrame.threeStepMetricsOf,
      metrics: metrics,
      semanticLabel: semanticLabel,
      tooltip: tooltip,
      semanticValue: shown > 0 ? '$shown' : null,
      look: buttonLookOf(style, tokens),
      isShaded: style == StratumButtonStyle.shaded,
      restForeground: shown > 0 ? glyphs.active : glyphs.rest,
      activeForeground: glyphs.active,
      content: (context, foreground, glyphSide) =>
          Icon(glyph, size: glyphSide, color: foreground),
      badge: shown > 0 ? _counter(shown) : null,
      onPressed: onPressed,
      customStyle: customStyle,
    );
    return spacedButton(
      button: button,
      style: style,
      theme: tokens,
      start: showLeadingSpace,
      end: showTrailingSpace,
    );
  }

  Widget _counter(int shown) => MediaQuery.withNoTextScaling(
    child: StratumCounter(
      count: shown,
      variant: StratumCounterVariant.filled,
      color: StratumBadgeColor.blue,
      size: WidgetSize.small,
      themeMode: host.themeMode,
    ),
  );
}
