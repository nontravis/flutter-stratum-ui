import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show ItemExtentBuilder;
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A lazy list that scrolls inside a [WidgetStyle] box.
///
/// The box (fill, border, radius, and shadow) stays in place while the
/// items scroll. `style.padding` becomes the list padding, so it scrolls
/// with the items; the media padding on both ends of [scrollDirection] adds
/// to it, as a [ListView] with no padding of its own pads by it, and the
/// items read none of it. Scroll behavior and physics come from
/// [resolveScrollBehavior]; [physics] applies on top of them. On web, macOS,
/// Windows, and Linux the list is a Tab stop while it can scroll, and its
/// arrows, Page Up, Page Down, Home, and End scroll it; [focusable] true
/// keeps the stop on content that fits.
class ListViewLayout extends StatelessWidget {
  const new builder({
    super.key,
    this.gap,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
    this.controller,
    this.primary,
    this.physics,
    this.showScrollbar,
    this.shrinkWrap = false,
    this.itemExtent,
    this.prototypeItem,
    this.itemExtentBuilder,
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
         gap == null ||
             (itemCount != null &&
                 itemExtent == null &&
                 prototypeItem == null &&
                 itemExtentBuilder == null &&
                 semanticChildCount == null),
         'gap needs an itemCount and takes no itemExtent, prototypeItem, '
         'itemExtentBuilder, or semanticChildCount',
       ),
       assert(
         semanticsLabel != '',
         'ListViewLayout.semanticsLabel must not be empty; '
         'pass null for no label.',
       );

  final WidgetStyle? style;

  /// Space between items along [scrollDirection].
  final double? gap;
  final Axis scrollDirection;
  final bool reverse;
  final ScrollController? controller;
  final bool? primary;
  final ScrollPhysics? physics;

  /// Null keeps the scroll behavior's choice: a scrollbar on desktop.
  final bool? showScrollbar;
  final bool shrinkWrap;
  final double? itemExtent;
  final Widget? prototypeItem;

  /// The extent of the item at an index, for items of differing extents the
  /// caller knows; the list then positions any item at once.
  final ItemExtentBuilder? itemExtentBuilder;
  final int? itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;

  /// Returns item indices, without separators, also when [gap] is set.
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

  /// Whether the list is a Tab stop that scrolls by keyboard: true always,
  /// false never, and null on web and desktop only while it can scroll.
  final bool? focusable;

  /// Names the list for a screen reader, focusable or not; null leaves it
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
      builder: (context, controller, padding) =>
          _buildList(controller, padding),
    );
  }

  Widget _buildList(ScrollController? controller, EdgeInsetsGeometry? padding) {
    final gap = this.gap;
    if (gap != null) {
      return ListView.separated(
        scrollDirection: scrollDirection,
        reverse: reverse,
        controller: controller,
        primary: primary,
        physics: physics,
        shrinkWrap: shrinkWrap,
        padding: padding,
        itemBuilder: itemBuilder,
        findItemIndexCallback: findChildIndexCallback,
        separatorBuilder: (context, index) => scrollDirection == Axis.vertical
            ? SizedBox(height: gap)
            : SizedBox(width: gap),
        itemCount: itemCount!,
        addAutomaticKeepAlives: addAutomaticKeepAlives,
        addRepaintBoundaries: addRepaintBoundaries,
        addSemanticIndexes: addSemanticIndexes,
        scrollCacheExtent: scrollCacheExtent,
        dragStartBehavior: dragStartBehavior,
        keyboardDismissBehavior: keyboardDismissBehavior,
        restorationId: restorationId,
        clipBehavior: clipBehavior,
      );
    }
    return ListView.builder(
      scrollDirection: scrollDirection,
      reverse: reverse,
      controller: controller,
      primary: primary,
      physics: physics,
      shrinkWrap: shrinkWrap,
      padding: padding,
      itemExtent: itemExtent,
      prototypeItem: prototypeItem,
      itemExtentBuilder: itemExtentBuilder,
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
    );
  }
}
