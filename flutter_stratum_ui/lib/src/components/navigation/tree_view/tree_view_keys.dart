import 'package:flutter/foundation.dart' show immutable;

/// A key the tree reads.
///
/// [inward] is the right arrow and [outward] the left arrow in a
/// left-to-right tree; [treeKeyAction] swaps them for right-to-left.
///
/// Library-internal: the barrel never exports it; tests read it.
enum TreeKey { up, down, inward, outward, select }

/// One row on screen as the keys see it, in tree order.
///
/// Library-internal: the barrel never exports it; tests read it.
class VisibleRow {
  const new({
    required this.id,
    required this.depth,
    this.parentId,
    this.expandable = false,
    this.expanded = false,
    this.disabled = false,
  });

  /// The id of the row's node.
  final String id;

  /// How many levels the row sits below the top of the tree.
  final int depth;

  /// The id of the row's parent, or null at the top level.
  final String? parentId;

  /// Whether the row shows a chevron.
  final bool expandable;

  /// Whether the row is open.
  final bool expanded;

  /// Whether the row takes no focus and fires nothing.
  final bool disabled;
}

/// What one key does to the tree.
///
/// Library-internal: the barrel never exports it; tests read it.
@immutable
sealed class TreeKeyAction {
  const new();
}

/// Moves the tracked row, and its focus ring, to [id].
class TreeFocusMove extends TreeKeyAction {
  const new(this.id);

  /// The row that takes the tracked place.
  final String id;

  @override
  bool operator ==(Object other) => other is TreeFocusMove && other.id == id;

  @override
  int get hashCode => Object.hash(TreeFocusMove, id);
}

/// Asks the row [id] to open or close.
class TreeExpandChange extends TreeKeyAction {
  const new(this.id, {required this.expand});

  /// The row to open or close.
  final String id;

  /// Whether the row is asked to open.
  final bool expand;

  @override
  bool operator ==(Object other) =>
      other is TreeExpandChange && other.id == id && other.expand == expand;

  @override
  int get hashCode => Object.hash(TreeExpandChange, id, expand);
}

/// Selects the row [id].
class TreeSelect extends TreeKeyAction {
  const new(this.id);

  /// The row to select.
  final String id;

  @override
  bool operator ==(Object other) => other is TreeSelect && other.id == id;

  @override
  int get hashCode => Object.hash(TreeSelect, id);
}

/// Decides what [key] does when the row [focusedId] is tracked among [rows];
/// null when nothing happens.
///
/// A disabled row is never a move target; [TreeKey.outward] skips a disabled
/// parent for the nearest enabled ancestor. With [rtl], [TreeKey.inward] and
/// [TreeKey.outward] swap.
TreeKeyAction? treeKeyAction(
  List<VisibleRow> rows,
  String focusedId,
  TreeKey key, {
  required bool rtl,
}) {
  final index = rows.indexWhere((row) => row.id == focusedId);
  if (index < 0) return null;
  final row = rows[index];
  return switch (_resolved(key, rtl: rtl)) {
    TreeKey.up => _moveTo(_enabledFrom(rows, index, -1)),
    TreeKey.down => _moveTo(_enabledFrom(rows, index, 1)),
    TreeKey.inward => _inward(rows, index),
    TreeKey.outward =>
      row.expandable && row.expanded
          ? TreeExpandChange(row.id, expand: false)
          : _moveTo(_enabledAncestor(rows, row.parentId)),
    TreeKey.select => TreeSelect(row.id),
  };
}

/// The row focus enters the tree on: [selectedId] when it is visible and
/// enabled, else the first enabled row; null when every row is disabled.
String? treeEntryId(List<VisibleRow> rows, String? selectedId) {
  for (final row in rows) {
    if (row.id == selectedId && !row.disabled) return row.id;
  }
  for (final row in rows) {
    if (!row.disabled) return row.id;
  }
  return null;
}

TreeKey _resolved(TreeKey key, {required bool rtl}) {
  if (!rtl) return key;
  return switch (key) {
    TreeKey.inward => TreeKey.outward,
    TreeKey.outward => TreeKey.inward,
    _ => key,
  };
}

TreeKeyAction? _inward(List<VisibleRow> rows, int index) {
  final row = rows[index];
  if (!row.expandable) return null;
  if (!row.expanded) return TreeExpandChange(row.id, expand: true);
  for (var next = index + 1; next < rows.length; next++) {
    if (rows[next].depth <= row.depth) return null;
    if (rows[next].parentId == row.id && !rows[next].disabled) {
      return TreeFocusMove(rows[next].id);
    }
  }
  return null;
}

TreeKeyAction? _moveTo(VisibleRow? row) =>
    row == null ? null : TreeFocusMove(row.id);

/// The first enabled row from [index] in [step] direction, or null.
VisibleRow? _enabledFrom(List<VisibleRow> rows, int index, int step) {
  for (var at = index + step; at >= 0 && at < rows.length; at += step) {
    if (!rows[at].disabled) return rows[at];
  }
  return null;
}

/// The nearest row from [parentId] upward that is not disabled, or null.
VisibleRow? _enabledAncestor(List<VisibleRow> rows, String? parentId) {
  var id = parentId;
  while (id != null) {
    final at = rows.indexWhere((row) => row.id == id);
    if (at < 0) return null;
    if (!rows[at].disabled) return rows[at];
    id = rows[at].parentId;
  }
  return null;
}
