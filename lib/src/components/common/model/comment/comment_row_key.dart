import 'package:flutter_stratum_ui/src/components/common/model/comment/comment_row_kind.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/comment_row_key.freezed.dart';

/// Tells one row of the comments thread from the others, by value.
///
/// [ids] run from the page down to the row's comment, which keeps rows apart
/// when two parents hold a child of the same id.
@internal
@valueModel
class CommentRowKey with _$CommentRowKey {
  const new({required this.kind, required this.ids});

  final CommentRowKind kind;
  final List<String> ids;
}
