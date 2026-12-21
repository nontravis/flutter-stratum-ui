import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_breadcrumb_metrics.freezed.dart';

/// The lengths of one breadcrumb step, in logical px.
///
/// [StratumBreadcrumbMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one breadcrumb's `metrics` retunes that
/// breadcrumb alone. What Figma binds to a theme token is not here: the
/// corner radius follows the theme's radius tokens, the padding its space
/// tokens, and the label its type scale.
@valueModel
abstract class StratumBreadcrumbMetrics with _$StratumBreadcrumbMetrics {
  const factory({
    /// The height of a section link at the text scale of 1.
    required double height,

    /// The space between the icon of a section link and its label.
    required double gap,

    /// The side of the icon of a section link.
    required double icon,

    /// The height of the box a separator draws in.
    required double separatorHeight,

    /// The side of the caret an arrow separator draws.
    required double separatorIcon,

    /// The width of the box an arrow separator draws in.
    required double arrowWidth,

    /// The width of the box a slash separator draws in.
    required double slashWidth,

    /// The least width of the first and last label while a narrow parent
    /// shrinks the row, before it scrolls.
    required double minEnds,
  }) = _StratumBreadcrumbMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumBreadcrumbMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumBreadcrumbMetrics(
    height: 24,
    gap: 4,
    icon: 16,
    separatorHeight: 16,
    separatorIcon: 16,
    arrowWidth: 16,
    slashWidth: 8,
    minEnds: 48,
  );

  static const _medium = StratumBreadcrumbMetrics(
    height: 32,
    gap: 6,
    icon: 20,
    separatorHeight: 24,
    separatorIcon: 16,
    arrowWidth: 16,
    slashWidth: 8,
    minEnds: 48,
  );

  static const _large = StratumBreadcrumbMetrics(
    height: 36,
    gap: 6,
    icon: 24,
    separatorHeight: 24,
    separatorIcon: 16,
    arrowWidth: 16,
    slashWidth: 8,
    minEnds: 48,
  );
}
