import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A lazy grid that scrolls inside a [WidgetStyle] box.
///
/// The box (fill, border, radius, and shadow) stays in place while the
/// items scroll. `style.padding` becomes the grid padding, so it scrolls
/// with the items; the media padding on both ends of [scrollDirection] adds
/// to it, as a [GridView] with no padding of its own pads by it, and the
/// items read none of it. Scroll behavior and physics come from
/// [resolveScrollBehavior]; [physics] applies on top of them. On web, macOS,
/// Windows, and Linux the grid is a Tab stop while it can scroll, and its
/// arrows, Page Up, Page Down, Home, and End scroll it; [focusable] true
/// keeps the stop on content that fits.
class GridViewLayout extends StatelessWidget {
  const new builder({
    super.key,
    required this.gridDelegate,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
    this.controller,
    this.primary,
    this.physics,
    this.showScrollbar,
    this.shrinkWrap = false,
    required this.itemCount,
    required this.itemBuilder,
    this.findChildIndexCallback,
    this.addAutomaticKeepAlives = true,
    this.addRepaintBoundaries = true,
    this.addSemanticIndexes = true,
    this.scrollCacheExtent,
    this.semanticChildCount,
    this.dragStartBehavior = DragStartBehavior.start,
    this.keyboardDismissBehavior,
    this.restorationId,
    this.clipBehavior = Clip.hardEdge,
    this.focusable,
    this.semanticsLabel,
    this.scrollFocusStyle,
    this.style,
  }) : assert(
         semanticsLabel != '',
         'GridViewLayout.semanticsLabel must not be empty; '
         'pass null for no label.',
       );

  final WidgetStyle? style;
  final SliverGridDelegate gridDelegate;
  final Axis scrollDirection;
  final bool reverse;
  final ScrollController? controller;
  final bool? primary;
  final ScrollPhysics? physics;

  /// Null keeps the scroll behavior's choice: a scrollbar on desktop.
  final bool? showScrollbar;
  final bool shrinkWrap;
  final int? itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;
  final ChildIndexGetter? findChildIndexCallback;
  final bool addAutomaticKeepAlives;
  final bool addRepaintBoundaries;
  final bool addSemanticIndexes;
  final ScrollCacheExtent? scrollCacheExtent;
  final int? semanticChildCount;
  final DragStartBehavior dragStartBehavior;
  final ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior;
  final String? restorationId;
  final Clip clipBehavior;

  /// Whether the grid is a Tab stop that scrolls by keyboard: true always,
  /// false never, and null on web and desktop only while it can scroll.
  final bool? focusable;

  /// Names the grid for a screen reader, focusable or not; null leaves it
  /// unnamed. An empty text asserts in debug builds.
  final String? semanticsLabel;

  /// The view's focus ring style, level 3, beside `style`, which draws the
  /// box.
  final ScrollFocusStyle? scrollFocusStyle;

  @override
  Widget build(BuildContext context) {
    return ScrollViewBox(
      style: style,
      focusable: focusable,
      axis: scrollDirection,
      controller: controller,
      primary: primary,
      semanticsLabel: semanticsLabel,
      showScrollbar: showScrollbar,
      scrollFocusStyle: scrollFocusStyle,
      padsMediaPadding: true,
      builder: (context, controller, padding) => GridView.builder(
        gridDelegate: gridDelegate,
        scrollDirection: scrollDirection,
        reverse: reverse,
        controller: controller,
        primary: primary,
        physics: physics,
        shrinkWrap: shrinkWrap,
        padding: padding,
        itemBuilder: itemBuilder,
        findChildIndexCallback: findChildIndexCallback,
        itemCount: itemCount,
        addAutomaticKeepAlives: addAutomaticKeepAlives,
        addRepaintBoundaries: addRepaintBoundaries,
        addSemanticIndexes: addSemanticIndexes,
        scrollCacheExtent: scrollCacheExtent,
        semanticChildCount: semanticChildCount,
        dragStartBehavior: dragStartBehavior,
        keyboardDismissBehavior: keyboardDismissBehavior,
        restorationId: restorationId,
        clipBehavior: clipBehavior,
      ),
    );
  }
}
