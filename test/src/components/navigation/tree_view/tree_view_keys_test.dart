import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_keys.dart';
import 'package:flutter_test/flutter_test.dart';

/// docs (open) > [invoices, locked (disabled), receipts (closed, expandable)],
/// then pics (leaf), then archive (closed, expandable, disabled).
const _rows = [
  VisibleRow(id: 'docs', depth: 0, expandable: true, expanded: true),
  VisibleRow(id: 'invoices', depth: 1, parentId: 'docs'),
  VisibleRow(id: 'locked', depth: 1, parentId: 'docs', disabled: true),
  VisibleRow(id: 'receipts', depth: 1, parentId: 'docs', expandable: true),
  VisibleRow(id: 'pics', depth: 0),
  VisibleRow(id: 'archive', depth: 0, expandable: true, disabled: true),
];

TreeKeyAction? _press(
  TreeKey key,
  String from, {
  bool rtl = false,
  List<VisibleRow> rows = _rows,
}) => treeKeyAction(rows, from, key, rtl: rtl);

void main() {
  group('up and down', () {
    test('down moves to the next enabled row, past a disabled one', () {
      expect(_press(TreeKey.down, 'invoices'), const TreeFocusMove('receipts'));
    });

    test('up moves to the previous enabled row, past a disabled one', () {
      expect(_press(TreeKey.up, 'receipts'), const TreeFocusMove('invoices'));
    });

    test('down at the last enabled row does nothing', () {
      expect(_press(TreeKey.down, 'pics'), isNull);
    });

    test('up at the first row does nothing', () {
      expect(_press(TreeKey.up, 'docs'), isNull);
    });
  });

  group('inward and outward', () {
    test('inward on a closed expandable row asks it to open', () {
      expect(
        _press(TreeKey.inward, 'receipts'),
        const TreeExpandChange('receipts', expand: true),
      );
    });

    test('inward on an open row moves to its first enabled child', () {
      expect(_press(TreeKey.inward, 'docs'), const TreeFocusMove('invoices'));
    });

    test('inward on an open row with no enabled child does nothing', () {
      const rows = [
        VisibleRow(id: 'a', depth: 0, expandable: true, expanded: true),
        VisibleRow(id: 'b', depth: 1, parentId: 'a', disabled: true),
        VisibleRow(id: 'c', depth: 0),
      ];

      expect(_press(TreeKey.inward, 'a', rows: rows), isNull);
    });

    test('inward on a leaf does nothing', () {
      expect(_press(TreeKey.inward, 'pics'), isNull);
    });

    test('outward on an open row asks it to close', () {
      expect(
        _press(TreeKey.outward, 'docs'),
        const TreeExpandChange('docs', expand: false),
      );
    });

    test('outward on a closed child moves to its parent', () {
      expect(_press(TreeKey.outward, 'receipts'), const TreeFocusMove('docs'));
    });

    test('outward on a leaf child moves to its parent', () {
      expect(_press(TreeKey.outward, 'invoices'), const TreeFocusMove('docs'));
    });

    test('outward from a child of a disabled parent moves to the nearest '
        'enabled ancestor', () {
      const rows = [
        VisibleRow(id: 'top', depth: 0, expandable: true, expanded: true),
        VisibleRow(
          id: 'mid',
          depth: 1,
          parentId: 'top',
          expandable: true,
          expanded: true,
          disabled: true,
        ),
        VisibleRow(id: 'leaf', depth: 2, parentId: 'mid'),
      ];

      expect(
        _press(TreeKey.outward, 'leaf', rows: rows),
        const TreeFocusMove('top'),
      );
    });

    test('outward with every ancestor disabled does nothing', () {
      const rows = [
        VisibleRow(
          id: 'top',
          depth: 0,
          expandable: true,
          expanded: true,
          disabled: true,
        ),
        VisibleRow(id: 'leaf', depth: 1, parentId: 'top'),
      ];

      expect(_press(TreeKey.outward, 'leaf', rows: rows), isNull);
    });

    test('outward on a top-level closed or leaf row does nothing', () {
      expect(_press(TreeKey.outward, 'pics'), isNull);
    });

    test('right-to-left swaps inward and outward', () {
      expect(
        _press(TreeKey.outward, 'receipts', rtl: true),
        const TreeExpandChange('receipts', expand: true),
      );
      expect(
        _press(TreeKey.inward, 'docs', rtl: true),
        const TreeExpandChange('docs', expand: false),
      );
      expect(
        _press(TreeKey.inward, 'receipts', rtl: true),
        const TreeFocusMove('docs'),
      );
    });
  });

  group('select and unknown rows', () {
    test('select returns a selection of the focused row', () {
      expect(_press(TreeKey.select, 'pics'), const TreeSelect('pics'));
    });

    test('a focused id that names no visible row does nothing', () {
      expect(_press(TreeKey.down, 'gone'), isNull);
      expect(_press(TreeKey.select, 'gone'), isNull);
    });
  });

  group('entry', () {
    test('focus enters on the selected row when it is visible and enabled', () {
      expect(treeEntryId(_rows, 'pics'), 'pics');
    });

    test('focus enters on the first enabled row for a disabled selection', () {
      expect(treeEntryId(_rows, 'locked'), 'docs');
    });

    test('focus enters on the first enabled row for a hidden or no row', () {
      expect(treeEntryId(_rows, 'hidden'), 'docs');
      expect(treeEntryId(_rows, null), 'docs');
    });

    test('focus enters on the first enabled row past a disabled first row', () {
      const rows = [
        VisibleRow(id: 'a', depth: 0, disabled: true),
        VisibleRow(id: 'b', depth: 0),
      ];

      expect(treeEntryId(rows, null), 'b');
    });

    test('a tree of disabled rows has no entry', () {
      const rows = [VisibleRow(id: 'a', depth: 0, disabled: true)];

      expect(treeEntryId(rows, null), isNull);
    });
  });
}
