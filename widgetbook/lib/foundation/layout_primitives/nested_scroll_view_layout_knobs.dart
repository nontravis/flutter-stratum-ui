import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../kit/preset.dart';
import '../../kit/slot_preset.dart';

/// One field per `NestedScrollViewLayout` constructor param, the `argsType`
/// of its stories.
class NestedScrollViewLayoutKnobs {
  const NestedScrollViewLayoutKnobs({
    required this.controller,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
    required this.physics,
    this.showScrollbar,
    required this.headerSliverBuilder,
    this.body = SlotPreset.slot,
    this.dragStartBehavior = DragStartBehavior.start,
    this.floatHeaderSlivers = false,
    this.clipBehavior = Clip.hardEdge,
    this.hitTestBehavior = HitTestBehavior.opaque,
    this.restorationId,
    required this.style,
  });

  final Preset<ScrollController> controller;
  final Axis scrollDirection;
  final bool reverse;
  final Preset<ScrollPhysics> physics;
  final bool? showScrollbar;

  /// Builds the header slivers.
  final RequiredPreset<NestedScrollViewHeaderSliversBuilder>
  headerSliverBuilder;

  final SlotPreset body;
  final DragStartBehavior dragStartBehavior;
  final bool floatHeaderSlivers;
  final Clip clipBehavior;
  final HitTestBehavior hitTestBehavior;
  final String? restorationId;
  final Preset<WidgetStyle> style;
}
