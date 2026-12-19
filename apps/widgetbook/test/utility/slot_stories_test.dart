import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/utility/slot.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumSlotComponent];

void main() {
  test('the padding param takes a preset knob', () {
    expect($Playground.args.paddingArg, isA<PresetArg<EdgeInsets>>());
    expect($Playground.args.nameArg, isA<StringArg>());
  });

  testWidgets('the Slot Playground shows the placeholder '
      'named by the name knob', (tester) async {
    await openStory<StratumSlot>(
      tester,
      'Utility/Slot/Playground',
      knobs: {'name': 'Avatar'},
      catalog: _catalog,
    );

    expect(find.text('❖ Avatar'), findsOneWidget);
  });
}
