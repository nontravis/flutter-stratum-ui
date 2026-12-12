import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_feedback_link.freezed.dart';

/// The link on a message widget: a tap runs [onPressed].
@valueModel
class StratumFeedbackLink with _$StratumFeedbackLink {
  const new({
    required this.label,
    required this.onPressed,
    this.isExternal = true,
    this.externalLabel,
  }) : assert(label != '', 'StratumFeedbackLink.label must not be empty.'),
       assert(
         externalLabel != '',
         'StratumFeedbackLink.externalLabel must not be empty; pass null for '
         'the built-in label.',
       );

  /// The link's words; an empty string asserts in debug builds.
  final String label;

  final VoidCallback onPressed;

  /// Whether the link leaves the product: it draws the external mark and
  /// speaks the new-tab label. Set false for a link inside the product.
  final bool isExternal;

  /// The words a screen reader adds to an external link; null takes the
  /// built-in new-tab label in the app's language.
  final String? externalLabel;
}
