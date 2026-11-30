import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// The `setup:` of a story whose widget sizes itself to its content.
///
/// The stage hands a story the whole viewport as tight constraints, and a
/// widget under tight constraints fills them. This loosens them, so the
/// widget keeps its own size at the top center, and keeps the key that resets
/// the story when a knob changes.
Widget hugSetup(BuildContext context, Widget child, StoryArgs<Widget> args) =>
    Align(
      alignment: Alignment.topCenter,
      child: Story.defaultSetup(context, child, args),
    );
