import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_stratum_theme.dart';

/// The number of semantics nodes in the tree after [subject] is placed
/// beside a labelled sibling in the same parent.
Future<int> semanticsNodeCountBeside(
  WidgetTester tester,
  Widget subject,
) async {
  await tester.pumpWidget(
    themedHost(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [const Text('anchor'), subject],
      ),
    ),
  );
  var count = 0;
  void visit(SemanticsNode node) {
    count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return count;
}
