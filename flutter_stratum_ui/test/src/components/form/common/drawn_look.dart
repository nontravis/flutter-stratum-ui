import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Every text, glyph, caret, and box under [subject]: its text or kind, its
/// ink or fill, and the product of every opacity above it.
List<(String, Color?, double)> drawnLook(Finder subject) {
  Iterable<Element> under(Type type) =>
      find.descendant(of: subject, matching: find.byType(type)).evaluate();
  return [
    for (final element in under(RichText))
      (
        (element.widget as RichText).text.toPlainText(),
        (element.widget as RichText).text.style?.color,
        _opacityAbove(element),
      ),
    for (final element in under(StratumCaret))
      (
        'caret',
        (element.widget as StratumCaret).customColor,
        _opacityAbove(element),
      ),
    for (final element in under(ContainerLayout))
      (
        'box',
        (element.widget as ContainerLayout).style?.backgroundColor,
        _opacityAbove(element),
      ),
  ];
}

/// [look] with every part's opacity scaled by [opacity].
List<(String, Color?, double)> fadedLook(
  List<(String, Color?, double)> look,
  double opacity,
) => [for (final (part, color, own) in look) (part, color, own * opacity)];

double _opacityAbove(Element element) {
  var product = 1.0;
  element.visitAncestorElements((ancestor) {
    product *= switch (ancestor.widget) {
      Opacity(:final opacity) => opacity,
      AnimatedOpacity(:final opacity) => opacity,
      _ => 1.0,
    };
    return true;
  });
  return product;
}
