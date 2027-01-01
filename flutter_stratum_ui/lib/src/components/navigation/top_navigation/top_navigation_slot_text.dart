import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:material_ui/material_ui.dart';

/// Draws the plain text an app puts in a slot of a bar on one line ending in an
/// ellipsis; a `Text` that sets its own lines or overflow keeps them. Internal:
/// the barrel hides it.
class TopNavigationSlotText extends StatelessWidget {
  /// Creates the default for the text of [child].
  const new({super.key, required this.child});

  /// The content of one slot.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // A bar in a slot of a bar keeps the lines around the outer one.
    final outer = BarSlotScope.maybeOf(context);
    final around = DefaultTextStyle.of(context);
    return BarSlotScope(
      maxLines: outer == null ? around.maxLines : outer.maxLines,
      overflow: outer == null ? around.overflow : outer.overflow,
      // softWrap stays on, so a text with its own maxLines still wraps.
      child: DefaultTextStyle.merge(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: child,
      ),
    );
  }
}
