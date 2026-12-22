import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chat_attachment.freezed.dart';

/// One thing attached to a chat message: a picture or a file.
///
/// A message lists both in one field and reads each with an exhaustive
/// `switch`: pictures go to the media attachment, files to the file
/// attachment.
@valueModel
sealed class StratumChatAttachment with _$StratumChatAttachment {
  /// A picture the message shows as a thumbnail.
  ///
  /// A debug build asserts that [aspectRatio] is finite and above 0.
  @Assert(
    'aspectRatio > 0 && aspectRatio < double.infinity',
    'StratumChatAttachment.media aspectRatio must be finite and above 0.',
  )
  const factory media({
    /// What tells this attachment from the others of the same message.
    required String id,

    /// The picture to draw. Build the provider once and keep it: one without
    /// value equality, such as a fresh `MemoryImage` on each build, makes the
    /// chat list update every message on each rebuild.
    required ImageProvider image,

    /// The width of the picture divided by its height. A single picture keeps
    /// its box from this ratio before it loads, and a wrong ratio crops the
    /// picture rather than overflowing; two or more pictures show as equal
    /// squares and ignore it.
    required double aspectRatio,

    /// The words that describe the picture; null gives none.
    String? caption,

    /// The file name of the picture, such as `beach.jpg`.
    String? name,

    /// The shared element tag that pairs this picture with the same picture on
    /// a pushed page, such as the media viewer; null joins no flight. The tag
    /// must be unique among the pictures the screen shows.
    Object? tag,
  }) = StratumChatAttachmentMedia;

  /// A file the message lists by name.
  const factory file({
    /// What tells this attachment from the others of the same message.
    required String id,

    /// The file name with its extension, such as `Report.pdf`. The list shows
    /// it whole and a screen reader reads it first.
    required String name,

    /// The family of the file when its extension names none; null reads the
    /// plain file word.
    StratumFileKind? kind,
  }) = StratumChatAttachmentFile;

  const new _();

  /// What tells this attachment from the others of the same message.
  @override
  String get id;
}
