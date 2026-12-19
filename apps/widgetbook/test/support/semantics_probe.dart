import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// Whether the semantics node of [finder]'s widget, or any node under it,
/// takes a tap.
bool hasTapAction(WidgetTester tester, Finder finder) {
  var found = false;
  bool visit(SemanticsNode node) {
    if (node.getSemanticsData().hasAction(SemanticsAction.tap)) found = true;
    node.visitChildren(visit);
    return true;
  }

  visit(tester.getSemantics(finder));
  return found;
}
