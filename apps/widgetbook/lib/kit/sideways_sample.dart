import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A sample wider than the window: it scrolls sideways under a mouse drag, a
/// trackpad, touch, and the arrow keys, and draws no scrollbar over itself.
class SidewaysSample extends StatelessWidget {
  const SidewaysSample({
    super.key,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    required this.child,
  });

  /// How [child] sits in a box taller than itself.
  final CrossAxisAlignment crossAxisAlignment;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final around = ScrollConfiguration.of(context);
    final behavior = resolveScrollBehavior(context, scrollbars: false);
    return ScrollFocus(
      focusable: null,
      axis: Axis.horizontal,
      child: Builder(
        builder: (context) => ScrollFocus.contentGroup(
          ScrollConfiguration(
            behavior: behavior.copyWith(
              scrollbars: false,
              dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: ScrollFocus.controllerOf(context),
              // The sample keeps the scrolling of the page around it.
              child: ScrollConfiguration(
                behavior: around,
                child: RowLayout(
                  crossAxisAlignment: crossAxisAlignment,
                  children: [child],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
