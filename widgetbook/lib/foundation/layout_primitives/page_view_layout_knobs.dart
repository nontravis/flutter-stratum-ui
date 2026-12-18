import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_view_layout/implicit_scrolling.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../kit/preset.dart';

/// One field per `PageViewLayout.builder` constructor param, the `argsType`
/// of its stories; `itemCount` counts the slot pages the item builder builds.
class PageViewLayoutKnobs {
  const PageViewLayoutKnobs({
    this.scrollDirection = Axis.horizontal,
    this.reverse = false,
    required this.controller,
    required this.physics,
    this.pageSnapping = true,
    required this.itemBuilder,
    required this.findChildIndexCallback,
    this.itemCount,
    this.dragStartBehavior = DragStartBehavior.start,
    required this.implicitScrolling,
    this.restorationId,
    this.clipBehavior = Clip.hardEdge,
    this.hitTestBehavior = HitTestBehavior.opaque,
    this.padEnds = true,
    this.showScrollbar,
    this.focusable,
    required this.semanticsLabel,
    required this.scrollFocusStyle,
    required this.style,
  });

  final Axis scrollDirection;
  final bool reverse;
  final Preset<PageController> controller;
  final Preset<ScrollPhysics> physics;
  final bool pageSnapping;
  final Preset<Widget? Function(BuildContext context, int index)> itemBuilder;
  final Preset<ChildIndexGetter> findChildIndexCallback;
  final int? itemCount;
  final DragStartBehavior dragStartBehavior;
  final Preset<ImplicitScrolling> implicitScrolling;
  final String? restorationId;
  final Clip clipBehavior;
  final HitTestBehavior hitTestBehavior;
  final bool padEnds;
  final bool? showScrollbar;
  final bool? focusable;

  /// Names the view for a screen reader.
  final Preset<String> semanticsLabel;

  final Preset<ScrollFocusStyle> scrollFocusStyle;
  final Preset<WidgetStyle> style;
}
