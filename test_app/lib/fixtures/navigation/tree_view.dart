import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// Fixture for the tree view: a controlled tree of one folder with two files
/// and one file at the top, with the folder closed and nothing selected.
///
/// The folder row reads `Documents, level 1, 1 of 2, Collapsed`, then
/// `Expanded` once open. Opening or closing it, by the chevron, the right and
/// left arrows, or a screen reader's expand and collapse action, shows the
/// line `Open rows: <ids>`; selecting a row shows `Selected: <id>`. Each line
/// is its own semantics node.
class TreeViewFixture extends StatefulWidget {
  const TreeViewFixture({super.key});

  @override
  State<TreeViewFixture> createState() => _TreeViewFixtureState();
}

class _TreeViewFixtureState extends State<TreeViewFixture> {
  static const _nodes = [
    StratumTreeNode(
      id: 'docs',
      label: 'Documents',
      children: [
        StratumTreeNode(id: 'invoices', label: 'Invoices'),
        StratumTreeNode(id: 'receipts', label: 'Receipts'),
      ],
    ),
    StratumTreeNode(id: 'pics', label: 'Pictures'),
  ];

  Set<String> _open = const {};
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final open = (_open.toList()..sort()).join(',');
    return ColumnLayout(
      gap: 8,
      children: [
        SizedBox(
          height: 240,
          child: StratumTreeView(
            nodes: _nodes,
            expandedIds: _open,
            selectedId: _selected,
            onSelected: (id) => setState(() => _selected = id),
            onExpandChanged: (id, expanded) => setState(
              () =>
                  _open = expanded ? {..._open, id} : ({..._open}..remove(id)),
            ),
          ),
        ),
        _line('navigation.tree_view.open', 'Open rows: $open'),
        _line('navigation.tree_view.selected', 'Selected: ${_selected ?? ''}'),
      ],
    );
  }

  static Widget _line(String identifier, String text) =>
      Semantics(container: true, identifier: identifier, child: Text(text));
}
