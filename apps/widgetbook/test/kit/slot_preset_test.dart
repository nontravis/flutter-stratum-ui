import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/sample_text.dart';
import 'package:stratum_ui_widgetbook/kit/slot_preset.dart';

import '../support/knob_probe.dart';

/// Pumps the probe with the slot [preset] picked.
Future<void> _pump(WidgetTester tester, SlotPreset preset) => tester.pumpWidget(
  probeApp(
    child: Builder(
      builder: (context) =>
          KnobProbe(slot: slotFor(context, preset, name: 'leading')),
    ),
  ),
);

void main() {
  testWidgets('the slot knob shows each '
      'preset', (tester) async {
    await _pump(tester, SlotPreset.icon);
    expect(find.byIcon(PhosphorIconsRegular.star), findsOneWidget);
    expect(find.text('Label'), findsNothing);

    await _pump(tester, SlotPreset.text);
    expect(find.text(SampleTexts.label.en), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.star), findsNothing);
  });

  testWidgets('none leaves the slot empty', (tester) async {
    await _pump(tester, SlotPreset.none);

    expect(find.byType(KnobProbe), findsOneWidget);
    expect(find.byType(StratumSlot), findsNothing);
    expect(find.byIcon(PhosphorIconsRegular.star), findsNothing);
    expect(find.text('Label'), findsNothing);
  });

  testWidgets('slot placeholder shows a slot '
      'placeholder', (tester) async {
    await _pump(tester, SlotPreset.slot);

    expect(find.text('❖ leading'), findsOneWidget);
    expect(find.byType(StratumSlot), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.star), findsNothing);
    expect(find.text('Label'), findsNothing);
  });

  testWidgets('the text preset follows the toolbar language', (tester) async {
    await tester.pumpWidget(
      probeApp(
        locale: const Locale('th'),
        child: Builder(
          builder: (context) => KnobProbe(
            slot: slotFor(
              context,
              SlotPreset.text,
              name: 'leading',
              text: SampleTexts.close,
            ),
          ),
        ),
      ),
    );

    expect(find.text(SampleTexts.close.th), findsOneWidget);
  });
}
