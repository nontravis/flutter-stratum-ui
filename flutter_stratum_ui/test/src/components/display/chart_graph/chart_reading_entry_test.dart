import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reading_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a host that leaves takes the entry off the page only while the '
      'entry is its own', (tester) async {
    const first = Key('first');
    const second = Key('second');
    await tester.pumpWidget(
      const Column(
        children: [
          SizedBox(key: first),
          SizedBox(key: second),
        ],
      ),
    );
    final replaced = tester.element(find.byKey(first));
    final host = tester.element(find.byKey(second));
    final entry = ChartReadingEntry(() {});
    addTearDown(entry.dispose);

    entry
      ..attach(replaced)
      ..attach(host)
      ..isOpen = true
      ..detach(replaced);
    expect(entry.isOpen, isTrue);
    expect(entry.context, host);

    entry.detach(host);
    expect(entry.isOpen, isFalse);
  });
}
