import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/link_run.freezed.dart';

/// One piece of running text: plain text, or a link with its label.
@valueModel
sealed class LinkRun with _$LinkRun {
  /// Plain [text] shown as written.
  const factory text(String text) = LinkTextRun;

  /// A link shown as [label] that opens [uri].
  const factory link({required String label, required Uri uri}) =
      LinkAddressRun;
}
