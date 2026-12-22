@TestOn('browser')
library;

import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

void main() {
  testWidgets('on web the clear button empties the pick, tells the app once, '
      'and leaves focus on the field', (tester) async {
    var cleared = 0;
    String? value = 'de';
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      themedHost(
        StatefulBuilder(
          builder: (context, setState) => StratumDropdown<String>(
            label: 'Country',
            options: const [
              StratumDropdownOption(value: 'de', label: 'Germany'),
              StratumDropdownOption(value: 'fr', label: 'France'),
            ],
            value: value,
            focusNode: focusNode,
            isClearable: true,
            onChanged: (next) => setState(() => value = next),
            onCleared: () => cleared++,
          ),
        ),
      ),
    );
    expect(find.text('Germany'), findsOneWidget);

    await tester.tap(find.byType(ClearButton));
    expect(cleared, 0);

    await tester.pump(Duration.zero);

    expect(value, isNull);
    expect(find.text('Germany'), findsNothing);
    expect(cleared, 1);
    expect(focusNode.hasFocus, isTrue);
  });
}
