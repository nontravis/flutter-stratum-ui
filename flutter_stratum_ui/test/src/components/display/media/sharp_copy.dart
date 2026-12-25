import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Expects the one blurred picture under [root] to have a sharp copy of it
/// painted first, in the same place.
void expectSharpCopyBelow(WidgetTester tester, Finder root) {
  final pictures = find
      .descendant(of: root, matching: find.byType(RawImage))
      .evaluate()
      .toList();
  final blurred = find
      .descendant(
        of: find.descendant(
          of: root,
          matching: find.byWidgetPredicate(
            (widget) => widget is ImageFiltered && widget.enabled,
          ),
        ),
        matching: find.byType(RawImage),
      )
      .evaluate()
      .toList();
  expect(blurred, hasLength(1));
  expect(pictures, hasLength(2));
  expect(pictures.last, blurred.single);
  final [sharp, soft] = [
    for (final element in pictures) element.widget as RawImage,
  ];
  expect(sharp.image!.isCloneOf(soft.image!), isTrue);
  Rect rectOf(Element element) {
    final box = element.renderObject! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  expect(rectOf(pictures.first), rectOf(pictures.last));
}
