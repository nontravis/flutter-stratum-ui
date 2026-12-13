import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_upload.freezed.dart';

/// One file a user attaches to a chat message that has not been sent yet.
///
/// The app uploads the file and reports how far it got through [uploading];
/// the composer draws one chip for each.
@valueModel
abstract class StratumChatUpload with _$StratumChatUpload {
  const factory({
    /// What tells this upload from the others in the same composer.
    required String id,

    /// The file name, which names the chip for a screen reader.
    required String name,

    /// The picture the chip shows; null shows the file's name under an icon.
    ImageProvider? preview,

    /// Whether the file is still on its way; send stays off until every upload
    /// ends.
    @Default(false) bool uploading,
  }) = _StratumChatUpload;
}
