import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Expects every drawn copy of the picture under [root] to sit under its one
/// blur, so no sharp copy shows.
void expectBlurredAlone(WidgetTester tester, Finder root) {
  final blur = find.descendant(
    of: root,
    matching: find.byWidgetPredicate(
      (widget) => widget is ImageFiltered && widget.enabled,
    ),
  );
  Finder pictures(Finder of) =>
      find.descendant(of: of, matching: find.byType(RawImage));
  final blurred = pictures(blur).evaluate().toSet();
  expect(blurred, isNotEmpty);
  expect(pictures(root).evaluate().toSet(), blurred);
}
