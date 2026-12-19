import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The outermost semantics node of the chart: the first one down from the
/// root that carries a label.
SemanticsNode chartReadingNode(WidgetTester tester) {
  var node = tester
      .binding
      .renderViews
      .first
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  while (node.label.isEmpty && node.childrenCount > 0) {
    node.visitChildren((child) {
      node = child;
      return false;
    });
  }
  return node;
}

/// The summary the chart reads.
String chartReadingLabel(WidgetTester tester) => chartReadingNode(tester).label;

/// The labels of the point nodes under the chart's summary node, in the order
/// a screen reader reaches them.
List<String> chartReadingPoints(WidgetTester tester) {
  return [
    for (final child in chartReadingNode(
      tester,
    ).debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder))
      child.label,
  ];
}

/// [child] read in [language]'s built-in words and digits.
Widget chartInLocale(String language, Widget child) => Localizations(
  locale: Locale(language),
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

/// The rect on screen of the point node labeled [label].
Rect chartReadingRect(WidgetTester tester, String label) =>
    tester.getRect(find.bySemanticsLabel(label));
