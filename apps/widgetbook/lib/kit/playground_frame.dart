import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/callback_report.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// The stage kept free when no theme is above the frame: the default theme's
/// 3 px outside ring, 2 px gap, and 1 px border.
const double _fallbackGutter = 6;

/// The stage the theme's widest paint outside a box needs: its outside focus
/// ring and the gap before it, and a field's outside border.
double _gutterOf(BuildContext context) {
  final theme = StratumTheme.maybeOf(context);
  if (theme == null) return _fallbackGutter;
  return theme.focus.outsideWidth + theme.focus.outsideGap + theme.border.md;
}

/// Draws a Playground's component at its content size, placed at [alignment]
/// in the stage, or filling the stage when [fill] is set.
///
/// The stage hands a story the whole viewport as tight constraints; a framed
/// component gets them loosened, so it keeps its own size. A component that
/// fills the width stops short of each edge by the widest paint a box
/// puts outside itself, its focus ring, the gap, and its border, so the catalog
/// frame never clips what it paints outside its box.
class PlaygroundFrame extends StatelessWidget {
  const PlaygroundFrame({
    super.key,
    this.fill = false,
    this.alignment = Alignment.center,
    this.keepsOutsideRoom = true,
    required this.child,
  });

  /// Whether the component takes the whole stage.
  final bool fill;

  /// Where a component that does not fill sits in the stage.
  final Alignment alignment;

  /// Whether the stage keeps room around the component for the paint a box
  /// puts outside itself; false for a surface that spans the stage by design,
  /// such as a modal layout, whose own edge is the window's.
  final bool keepsOutsideRoom;
  final Widget child;

  @override
  Widget build(BuildContext context) => fill
      ? child
      : Padding(
          padding: EdgeInsets.all(keepsOutsideRoom ? _gutterOf(context) : 0),
          child: Align(alignment: alignment, child: child),
        );
}

/// The `setup:` of a Playground: [PlaygroundFrame] around the story, with the
/// callback report line pinned at the bottom of the stage.
Widget playgroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => alignedPlaygroundSetup(context, child, args, Alignment.center);

/// [playgroundSetup] with the component placed at [alignment].
Widget alignedPlaygroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
  Alignment alignment, {
  bool keepsOutsideRoom = true,
}) => CallbackReport(
  pinned: true,
  child: PlaygroundFrame(
    alignment: alignment,
    keepsOutsideRoom: keepsOutsideRoom,
    child: Story.defaultSetup(context, child, args),
  ),
);

/// [playgroundSetup] with [PlaygroundFrame.fill] set.
Widget fillingPlaygroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => CallbackReport(
  pinned: true,
  child: PlaygroundFrame(
    fill: true,
    child: Story.defaultSetup(context, child, args),
  ),
);
