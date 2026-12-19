import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show ItemExtentBuilder, ScrollCacheExtent;
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../kit/preset.dart';

/// How the Playground's list takes a reorder drag; it stands for the
/// `longPressDrag` param and for the handles a row draws.
enum ReorderInput {
  /// A long press on a row lifts it; no handle shows.
  longPress,

  /// A handle in every row lifts it; a long press on the row does nothing.
  handles,

  /// An Edit button above the list shows the handles while it reads Done.
  editMode,
}

/// One field per `ReorderableListViewLayout.builder` constructor param, the
/// `argsType` of its stories, then the helper knob `reorderInput`, which
/// stands for `longPressDrag`; `itemCount` counts the slot placeholders the
/// item builder builds.
class ReorderableListViewLayoutKnobs {
  const ReorderableListViewLayoutKnobs({
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
    required this.controller,
    this.primary,
    required this.physics,
    this.showScrollbar,
    this.shrinkWrap = false,
    this.itemExtent,
    required this.itemExtentBuilder,
    required this.prototypeItem,
    required this.itemCount,
    required this.itemBuilder,
    required this.dragStyle,
    required this.itemsController,
    required this.itemTransitionBuilder,
    required this.scrollCacheExtent,
    this.dragStartBehavior = DragStartBehavior.start,
    this.keyboardDismissBehavior,
    this.restorationId,
    this.clipBehavior = Clip.hardEdge,
    this.autoScrollerVelocityScalar,
    this.focusable,
    required this.semanticsLabel,
    required this.scrollFocusStyle,
    required this.findChildIndexCallback,
    required this.moveAnnouncement,
    required this.atStartAnnouncement,
    required this.atEndAnnouncement,
    required this.style,
    this.reorderInput = ReorderInput.longPress,
  });

  final Axis scrollDirection;
  final bool reverse;
  final Preset<ScrollController> controller;
  final bool? primary;
  final Preset<ScrollPhysics> physics;
  final bool? showScrollbar;
  final bool shrinkWrap;
  final double? itemExtent;
  final Preset<ItemExtentBuilder?> itemExtentBuilder;
  final Preset<Widget> prototypeItem;
  final int itemCount;
  final RequiredPreset<Widget Function(BuildContext context, int index)>
  itemBuilder;
  final Preset<WidgetStyle> dragStyle;
  final Preset<ReorderableItemsController> itemsController;
  final Preset<
    Widget Function(
      BuildContext context,
      Animation<double> animation,
      Widget child,
    )?
  >
  itemTransitionBuilder;
  final Preset<ScrollCacheExtent> scrollCacheExtent;
  final DragStartBehavior dragStartBehavior;
  final ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior;
  final String? restorationId;
  final Clip clipBehavior;
  final double? autoScrollerVelocityScalar;
  final bool? focusable;
  final Preset<String> semanticsLabel;
  final Preset<ScrollFocusStyle> scrollFocusStyle;
  final Preset<ChildIndexGetter> findChildIndexCallback;
  final Preset<String Function(int position, int count)> moveAnnouncement;
  final Preset<String> atStartAnnouncement;
  final Preset<String> atEndAnnouncement;
  final Preset<WidgetStyle> style;
  final ReorderInput reorderInput;
}
