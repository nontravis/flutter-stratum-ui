// Imports the package barrel on purpose, to prove the guard is public.
// ignore_for_file: stratum_lint/stratum_no_own_barrel_import
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('primaryFocusInEditableText', () {
    testWidgets('is false while a button has focus', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: TextButton(
              focusNode: node,
              onPressed: () {},
              child: const Text('a'),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      expect(primaryFocusInEditableText(), isFalse);
    });

    testWidgets('is true while a TextField has focus', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Material(child: TextField(focusNode: node)),
        ),
      );
      node.requestFocus();
      await tester.pump();

      expect(primaryFocusInEditableText(), isTrue);
    });
  });
}
