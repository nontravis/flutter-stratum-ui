import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/item_tap_surface.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
    final box = metrics.separatorBox;
    return ExcludeSemantics(
      child: ContainerLayout(
        style: WidgetStyle(minHeight: box),
        child: itemAlignedInMinHeight(
          child: switch (separator) {
            StratumBreadcrumbArrow() => Icon(
              PhosphorIconsRegular.caretRight,
              size: box,
              color: theme.color.icon.defaults.tertiary,
            ),
            StratumBreadcrumbSlash() => _mark(context, theme, '/'),
            StratumBreadcrumbText(:final mark) => _mark(context, theme, mark),
          },
        ),
      ),
    );
  }

  Widget _mark(BuildContext context, StratumTheme theme, String mark) => Text(
    mark,
    textAlign: TextAlign.center,
    style: StratumTextStyle.body.s14
        .color(theme.color.icon.defaults.tertiary)
        .build(context),
  );
}

/// The separator of [trail] at the step the trail resolves in this context,
/// for a bar that draws one mark after the trail.
///
/// Library-internal: the barrel never exports it. It resolves the step and
/// lengths the way [StratumBreadcrumb] does, so the mark follows the trail's
/// separator kind, size, and metrics, and mirrors with the text direction.
class BreadcrumbTrailingSeparator extends StatelessWidget {
  const new({super.key, required this.trail});

  /// The breadcrumb whose separator look this mark takes.
  final StratumBreadcrumb trail;

  @override
  Widget build(BuildContext context) {
    final fit = trail.resolveBoxSize(
      context,
      boxOf: (step) => StratumBreadcrumbMetrics.of(step).height,
      steps: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
    );
    return BreadcrumbSeparator(
      separator: trail.separator,
      metrics: trail.metrics ?? StratumBreadcrumbMetrics.of(fit.step),
    );
  }
}
