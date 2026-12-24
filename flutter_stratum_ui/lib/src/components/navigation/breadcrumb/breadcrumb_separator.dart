import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/navigation/item_tap_surface.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The mark between two sections of a breadcrumb: a caret for an arrow, else
/// text.
///
/// Library-internal: the barrel never exports it; tests read it.
class BreadcrumbSeparator extends StatelessWidget {
  const new({super.key, required this.separator, required this.metrics});

  /// The mark to draw.
  final StratumBreadcrumbSeparator separator;

  /// The lengths of the step the breadcrumb draws.
  final StratumBreadcrumbMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final width = switch (separator) {
      StratumBreadcrumbArrow() => metrics.arrowWidth,
      StratumBreadcrumbSlash() => metrics.slashWidth,
      StratumBreadcrumbText() => null,
    };
    return ExcludeSemantics(
      child: ContainerLayout(
        style: WidgetStyle(width: width, height: metrics.separatorHeight),
        child: itemAlignedInMinHeight(
          child: switch (separator) {
            StratumBreadcrumbArrow() => Icon(
              PhosphorIconsRegular.caretRight,
              size: metrics.separatorIcon,
              color: theme.color.icon.defaults.tertiary,
            ),
            StratumBreadcrumbSlash() => _mark(context, theme, '/'),
            StratumBreadcrumbText(:final mark) => _mark(context, theme, mark),
          },
        ),
      ),
    );
  }

  /// The mark centered on the box; its line box may be taller than the box,
  /// so it overflows both ends evenly and paints there, unclipped.
  Widget _mark(BuildContext context, StratumTheme theme, String mark) =>
      OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        minHeight: 0,
        maxHeight: double.infinity,
        child: Text(
          mark,
          textAlign: TextAlign.center,
          style: StratumTextStyle.body.s14
              .color(theme.color.icon.defaults.tertiary)
              .build(context),
        ),
      );
}
