import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:stratum_ui_widgetbook/kit/callback_report.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// Draws a Playground's component at its content size, placed at [alignment]
/// in the stage, or filling the stage when [fill] is set.
///
/// The stage hands a story the whole viewport as tight constraints; a framed
/// component gets them loosened, so it keeps its own size.
class PlaygroundFrame extends StatelessWidget {
  const PlaygroundFrame({
    super.key,
    this.fill = false,
    this.alignment = Alignment.center,
    required this.child,
  });

  /// Whether the component takes the whole stage.
  final bool fill;

  /// Where a component that does not fill sits in the stage.
  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      fill ? child : Align(alignment: alignment, child: child);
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
  Alignment alignment,
) => CallbackReport(
  pinned: true,
  child: PlaygroundFrame(
    alignment: alignment,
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
