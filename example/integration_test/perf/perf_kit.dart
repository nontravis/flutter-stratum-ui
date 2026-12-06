// ignore_for_file: implementation_imports
import 'package:flutter_stratum_ui/src/src.dart';

import '../baseline/baseline.dart';

/// The layouts one side of the comparison draws with.
///
/// Scenes reach layouts only through a kit, so moving to a new layout API
/// changes the kits and leaves the scenes as they are.
abstract interface class PerfKit {
  /// A row; a non-null [onTap] makes it a tap surface with the theme's
  /// `fast` level style animation.
  Widget row({
    WidgetStyle? style,
    VoidCallback? onTap,
    required MainAxisAlignment mainAxisAlignment,
    required List<Widget> children,
  });

  /// A column without style. A true [crossAxisIntrinsic] sizes the column
  /// to its widest child.
  Widget column({
    required MainAxisSize mainAxisSize,
    required CrossAxisAlignment crossAxisAlignment,
    bool crossAxisIntrinsic = false,
    required List<Widget> children,
  });

  /// A box with [style] around [child].
  Widget container({WidgetStyle? style, Widget? child});

  /// A reorderable list of [itemCount] items [itemBuilder] builds, each
  /// keyed by the builder, that applies no move.
  Widget reorderList({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  });

  /// A wrap in overflow mode: [children] cut by [maxRuns] and [maxChildren],
  /// with [overflowBuilder] building the "+N" child.
  Widget wrap({
    required double gap,
    required int maxRuns,
    required int maxChildren,
    required Widget Function(BuildContext context, int hiddenCount)
    overflowBuilder,
    required List<Widget> children,
  });

  /// A wrap of [children] whose "+N" child also counts [extraHiddenCount]
  /// items it was not given, at least 1; [maxRuns] cuts it.
  Widget extraCountWrap({
    required double gap,
    required int maxRuns,
    required int extraHiddenCount,
    required Widget Function(BuildContext context, int hiddenCount)
    overflowBuilder,
    required List<Widget> children,
  });
}

/// The layouts of the code under test.
class CurrentKit implements PerfKit {
  const new();

  @override
  Widget row({
    WidgetStyle? style,
    VoidCallback? onTap,
    required MainAxisAlignment mainAxisAlignment,
    required List<Widget> children,
  }) {
    return RowLayout(
      style: style,
      interaction: onTap == null ? null : Interaction(onTap: onTap),
      mainAxisAlignment: mainAxisAlignment,
      children: children,
    );
  }

  @override
  Widget column({
    required MainAxisSize mainAxisSize,
    required CrossAxisAlignment crossAxisAlignment,
    bool crossAxisIntrinsic = false,
    required List<Widget> children,
  }) {
    return ColumnLayout(
      mainAxisSize: mainAxisSize,
      crossAxisAlignment: crossAxisAlignment,
      crossAxisIntrinsic: crossAxisIntrinsic,
      children: children,
    );
  }

  @override
  Widget container({WidgetStyle? style, Widget? child}) {
    return ContainerLayout(style: style, child: child);
  }

  @override
  Widget reorderList({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    return ReorderableListViewLayout.builder(
      itemCount: itemCount,
      onReorderItem: (from, to) {},
      itemBuilder: itemBuilder,
    );
  }

  @override
  Widget wrap({
    required double gap,
    required int maxRuns,
    required int maxChildren,
    required Widget Function(BuildContext context, int hiddenCount)
    overflowBuilder,
    required List<Widget> children,
  }) {
    return WrapLayout(
      gap: gap,
      maxRuns: maxRuns,
      maxChildren: maxChildren,
      overflowBuilder: overflowBuilder,
      children: children,
    );
  }

  @override
  Widget extraCountWrap({
    required double gap,
    required int maxRuns,
    required int extraHiddenCount,
    required Widget Function(BuildContext context, int hiddenCount)
    overflowBuilder,
    required List<Widget> children,
  }) {
    return WrapLayout(
      gap: gap,
      maxRuns: maxRuns,
      extraHiddenCount: extraHiddenCount,
      overflowBuilder: overflowBuilder,
      children: children,
    );
  }
}

/// The layouts of the frozen baseline: the branch's base commit, so the
/// comparison covers the changes on top of it.
///
/// A tappable row is a `BaselineRowLayout` on `BaselineFlexLayout`, with
/// the live `StratumInkWell` tap surface and the shared `Interaction`. The
/// wrap is a `BaselineWrapLayout` on the frozen cut and overflow frame.
class BaselineKit implements PerfKit {
  // WORKAROUND: perf_freeze renames the ink well's types that the live
  // Interaction still takes, so the frozen layouts build the live
  // StratumInkWell; remove when perf_freeze can freeze the ink well beside
  // the layouts.
  const new();

  @override
  Widget row({
    WidgetStyle? style,
    VoidCallback? onTap,
    required MainAxisAlignment mainAxisAlignment,
    required List<Widget> children,
  }) {
    return BaselineRowLayout(
      style: style,
      interaction: onTap == null ? null : Interaction(onTap: onTap),
      mainAxisAlignment: mainAxisAlignment,
      children: children,
    );
  }

  @override
  Widget column({
    required MainAxisSize mainAxisSize,
    required CrossAxisAlignment crossAxisAlignment,
    bool crossAxisIntrinsic = false,
    required List<Widget> children,
  }) {
    return BaselineColumnLayout(
      mainAxisSize: mainAxisSize,
      crossAxisAlignment: crossAxisAlignment,
      crossAxisIntrinsic: crossAxisIntrinsic,
      children: children,
    );
  }

  @override
  Widget container({WidgetStyle? style, Widget? child}) {
    return BaselineContainerLayout(style: style, child: child);
  }

  // WORKAROUND: perf_freeze refuses a source with part directives, so the
  // reorder list scene builds the live layout; remove when perf_freeze
  // freezes part files.
  @override
  Widget reorderList({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    return ReorderableListViewLayout.builder(
      itemCount: itemCount,
      onReorderItem: (from, to) {},
      itemBuilder: itemBuilder,
    );
  }

  @override
  Widget wrap({
    required double gap,
    required int maxRuns,
    required int maxChildren,
    required Widget Function(BuildContext context, int hiddenCount)
    overflowBuilder,
    required List<Widget> children,
  }) {
    return BaselineWrapLayout(
      gap: gap,
      maxRuns: maxRuns,
      maxChildren: maxChildren,
      overflowBuilder: overflowBuilder,
      children: children,
    );
  }

  /// The baseline has no extra hidden count, so it hides one more child
  /// behind `maxChildren` and adds the rest of the count in the builder:
  /// both sides show the same "+N".
  @override
  Widget extraCountWrap({
    required double gap,
    required int maxRuns,
    required int extraHiddenCount,
    required Widget Function(BuildContext context, int hiddenCount)
    overflowBuilder,
    required List<Widget> children,
  }) {
    return BaselineWrapLayout(
      gap: gap,
      maxRuns: maxRuns,
      maxChildren: children.length,
      overflowBuilder: (context, hiddenCount) =>
          overflowBuilder(context, hiddenCount + extraHiddenCount - 1),
      children: [...children, const SizedBox.shrink()],
    );
  }
}
