import 'dart:ui' show Size;

import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_tree_view_metrics.freezed.dart';

/// The lengths of one tree view step, in logical px.
///
/// [StratumTreeViewMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one tree's `metrics` retunes that tree alone.
/// What Figma binds to a theme token is not here: the corner radius, the
/// padding, the gap, the fills, the guide line, and the text follow the
/// theme's tokens.
@valueModel
abstract class StratumTreeViewMetrics with _$StratumTreeViewMetrics {
  const factory({
    /// The height of a row at the text scale of 1.
    required double rowHeight,

    /// The width of the level space of a top-level row.
    required double levelSpaceBase,

    /// The width each level of depth adds to the level space.
    required double levelSpaceStep,

    /// The side of the box of a row's icon. A tree that shows its expand
    /// button on hover draws the icon in the button's slot, which is then at
    /// least this wide.
    required double icon,

    /// The side of the expand button's caret.
    required double chevron,

    /// The box of the slot at the start of a row, which centers the expand
    /// button, whose fill may reach past it; its height is the content line
    /// every other slot of the row shares. A tree with icons that shows the
    /// button on hover widens it to [icon].
    required Size chevronSlotSize,

    /// The side of the box of a loading row's spinner, centered in a slot as
    /// tall as the chevron slot.
    required double spinner,
  }) = _StratumTreeViewMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumTreeViewMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumTreeViewMetrics(
    rowHeight: 32,
    levelSpaceBase: 4,
    levelSpaceStep: 22,
    icon: 16,
    chevron: 16,
    chevronSlotSize: Size(20, 16),
    spinner: 16,
  );

  static const _medium = StratumTreeViewMetrics(
    rowHeight: 40,
    levelSpaceBase: 6,
    levelSpaceStep: 32,
    icon: 20,
    chevron: 16,
    chevronSlotSize: Size(20, 24),
    spinner: 20,
  );

  static const _large = StratumTreeViewMetrics(
    rowHeight: 48,
    levelSpaceBase: 8,
    levelSpaceStep: 32,
    icon: 24,
    chevron: 16,
    chevronSlotSize: Size(24, 24),
    spinner: 24,
  );
}
