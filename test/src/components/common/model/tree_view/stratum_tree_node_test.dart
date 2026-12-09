import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/assertion_matchers.dart';

void main() {
  test('two nodes with equal fields are equal', () {
    expect(
      const StratumTreeNode(
        id: 'a',
        label: 'A',
        children: [StratumTreeNode(id: 'b', label: 'B')],
      ),
      const StratumTreeNode(
        id: 'a',
        label: 'A',
        children: [StratumTreeNode(id: 'b', label: 'B')],
      ),
    );
  });

  test('a node has no children unless given some', () {
    expect(const StratumTreeNode(id: 'a', label: 'A').children, isEmpty);
  });

  test('an empty label asserts in debug, naming the model', () {
    expect(
      () => StratumTreeNode(id: 'a', label: ''),
      throwsAssertionNaming('StratumTreeNode.label'),
    );
  });
}
