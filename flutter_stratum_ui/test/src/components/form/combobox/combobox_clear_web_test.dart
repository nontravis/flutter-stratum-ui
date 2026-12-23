@TestOn('browser')
library;

import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

void main() {
  testWidgets('on web the clear button empties the field, tells the app once, '
      'and leaves focus in the field', (tester) async {
    var cleared = 0;
    await tester.pumpWidget(
      themedHost(
        Overlay.wrap(
          child: Center(
            child: StratumCombobox<String>(
              optionsBuilder: (query) => const ['Berlin', 'Bern'],
              label: 'City',
              onCleared: () => cleared++,
            ),
          ),
        ),
      ),
    );
    final editable = find.byType(EditableText);
    await tester.enterText(editable, 'be');
    await tester.pump();

    await tester.tap(find.byType(ClearButton));
    expect(cleared, 0);

    await tester.pump(Duration.zero);

    final field = tester.widget<EditableText>(editable);
    expect(field.controller.text, '');
    expect(cleared, 1);
    expect(field.focusNode.hasFocus, isTrue);
  });
}
