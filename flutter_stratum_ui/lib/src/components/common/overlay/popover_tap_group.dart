import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The tap groups of the popover whose content is below, and of every popover
/// that popover was opened from, outermost first.
///
/// A tap inside any region of a group is not an outside tap for that popover,
/// so a popover or an interactive tooltip opened from its content joins every
/// group of the chain and leaves each popover above it open.
@internal
class PopoverTapGroup extends InheritedWidget {
  const new({super.key, required this.groups, required super.child});

  /// The group ids of the popover chain, outermost first.
  final List<Object> groups;

  /// The groups of the popovers above [context], outermost first; empty
  /// outside a popover.
  static List<Object> of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PopoverTapGroup>()?.groups ??
      const [];

  /// Wraps [child] in one tap region per popover above [context], so a tap in
  /// [child] is a tap inside each of them.
  static Widget join(BuildContext context, Widget child) {
    var joined = child;
    for (final group in of(context)) {
      joined = TapRegion(
        groupId: group,
        behavior: HitTestBehavior.translucent,
        child: joined,
      );
    }
    return joined;
  }

  @override
  bool updateShouldNotify(PopoverTapGroup oldWidget) => false;
}
