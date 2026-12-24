import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A [CustomScrollView] that scrolls inside a [WidgetStyle] box.
///
/// Takes either [slivers] or [children]; [children] go into one lazy
/// [SliverList]. The box (fill, border, radius, and shadow) stays in place
/// while the content scrolls. In children mode `style.padding` plus the
/// media padding on both ends of [scrollDirection] becomes a
/// [SliverPadding], so it scrolls with the content, and the children read
/// none of that media padding; with [slivers], wrap them in a
/// [SliverPadding] or a [SliverSafeArea] yourself, because grouping several
/// slivers changes how pinned headers behave. On web, macOS, Windows, and
/// Linux the view is a Tab stop while it can scroll, and its arrows, Page Up,
/// Page Down, Home, and End scroll it; [focusable] true keeps the stop on
/// content that fits.
class CustomScrollViewLayout extends StatelessWidget {
  const new({
    super.key,
    this.slivers,
    this.children,
    this.controller,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
    this.shrinkWrap = false,
    this.semanticChildCount,
    this.physics,
    this.showScrollbar,
    this.focusable,
    this.semanticsLabel,
    this.scrollFocusStyle,
    this.style,
  }) : assert(
         (slivers == null) != (children == null),
         'Pass exactly one of slivers and children',
       ),
       assert(
         children == null || semanticChildCount == null,
         'children counts itself; pass semanticChildCount with slivers',
       ),
       assert(
         semanticsLabel != '',
         'CustomScrollViewLayout.semanticsLabel must not be empty; '
         'pass null for no label.',
       );

  final WidgetStyle? style;
  final List<Widget>? slivers;
  final List<Widget>? children;
  final ScrollController? controller;
  final Axis scrollDirection;
  final bool reverse;
  final bool shrinkWrap;

  /// The number of items the slivers hold, for a screen reader's "n of m";
  /// children count themselves.
  final int? semanticChildCount;
  final ScrollPhysics? physics;

  /// Null keeps the scroll behavior's choice: a scrollbar on desktop.
  final bool? showScrollbar;

  /// Whether the view is a Tab stop that scrolls by keyboard: true always,
  /// false never, and null on web and desktop only while it can scroll.
  final bool? focusable;

  /// Names the view for a screen reader, focusable or not; null leaves it
  /// unnamed. An empty text asserts in debug builds.
  final String? semanticsLabel;

  /// The view's focus ring style, level 3, beside `style`, which draws the
  /// box.
  final ScrollFocusStyle? scrollFocusStyle;

  @override
  Widget build(BuildContext context) {
    final style = this.style?.resolvedIn(context);
    final slivers = this.slivers;
    assert(
      slivers == null || style?.padding == null,
      'style.padding applies to children only; wrap slivers in a '
      'SliverPadding instead',
    );
    return ScrollViewBox(
      style: style,
      focusable: focusable,
      axis: scrollDirection,
      controller: controller,
      semanticsLabel: semanticsLabel,
      showScrollbar: showScrollbar,
      scrollFocusStyle: scrollFocusStyle,
      padsMediaPadding: slivers == null,
      builder: (context, controller, padding) => CustomScrollView(
        controller: controller,
        scrollDirection: scrollDirection,
        reverse: reverse,
        shrinkWrap: shrinkWrap,
        physics: physics,
        semanticChildCount: children?.length ?? semanticChildCount,
        slivers: slivers ?? [_buildChildrenSliver(padding)],
      ),
    );
  }

  Widget _buildChildrenSliver(EdgeInsetsGeometry? padding) {
    final sliver = SliverList.list(children: children!);
    if (padding == null) return sliver;
    return SliverPadding(padding: padding, sliver: sliver);
  }
}
