import 'package:flutter_stratum_ui/src/components/navigation/item_tap_surface.dart';
import 'package:flutter_stratum_ui/src/src.dart';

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
              StratumIcons.caretRight,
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
