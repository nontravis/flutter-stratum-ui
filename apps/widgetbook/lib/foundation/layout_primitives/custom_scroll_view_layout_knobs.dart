import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../kit/preset.dart';

/// One field per `CustomScrollViewLayout` constructor param, the `argsType`
/// of its stories; `children` counts the slot placeholders the one lazy list
/// builds. The constructor takes exactly one of `slivers` and `children`, so
/// the Playground passes the slivers while their preset is set and the
/// children count otherwise; `semanticChildCount` reaches the layout only
/// beside slivers.
class CustomScrollViewLayoutKnobs {
  const CustomScrollViewLayoutKnobs({
    required this.slivers,
    this.children = 3,
    required this.controller,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
    this.shrinkWrap = false,
    this.semanticChildCount,
    required this.physics,
    this.showScrollbar,
    this.focusable,
    required this.semanticsLabel,
    required this.scrollFocusStyle,
    required this.style,
  });

  /// The slivers the preset builds, or null in the `children` mode.
  final Preset<List<Widget>?> slivers;

  final int children;
  final Preset<ScrollController> controller;
  final Axis scrollDirection;
  final bool reverse;
  final bool shrinkWrap;
  final int? semanticChildCount;
  final Preset<ScrollPhysics> physics;
  final bool? showScrollbar;
  final bool? focusable;
  final Preset<String> semanticsLabel;
  final Preset<ScrollFocusStyle> scrollFocusStyle;
  final Preset<WidgetStyle> style;
}
