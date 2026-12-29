import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/components/common/model/web_view/redacted_url.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_source.freezed.dart';

/// What a playback controller plays.
///
/// An engine may not take every kind: request headers for audio, on the web,
/// or on Windows for any address but an `https` one on port 443, and a file
/// path on the web. The controller then fails; load the file
/// in the app and pass [MediaSource.bytes].
@valueModel
sealed class MediaSource with _$MediaSource {
  /// A clip at a web address, asked for with [headers].
  ///
  /// The engines of `flutter_stratum_ui_media` play `http`, `https`, `data`,
  /// and `blob` addresses, in a browser one with no scheme, beside the page,
  /// and a video on Android also `content` and `rtsp`.
  ///
  /// An Android engine sends [headers] with every request it makes for the
  /// clip, also to another host that a playlist names. Send a token only with
  /// a playlist you trust.
  ///
  /// [isLive] says that the address is a live stream: a player then shows no
  /// length and no times and takes no seek, on every platform. Set it for each
  /// stream that goes on as it is made. Without it, some engines state the part
  /// of the stream they hold as its length, as Android's does. On Windows a
  /// broken address marked live reads ready and never fails, since a video
  /// with no length is how Windows tells a file it cannot play.
  const factory network(
    Uri uri, {
    @Default(<String, String>{}) Map<String, String> headers,
    @Default(false) bool isLive,
  }) = MediaNetworkSource;

  /// A file on the device.
  const factory file(String path) = MediaFileSource;

  /// An asset of the app, or of [package].
  const factory asset(String name, {String? package}) = MediaAssetSource;

  /// A clip already in memory.
  const factory bytes(Uint8List bytes, {required String mimeType}) =
      MediaBytesSource;

  const new _();

  /// Cuts a web address to its origin, and leaves out each header's value and
  /// the bytes: any of them may hold a secret.
  @override
  String toString() => switch (this) {
    MediaNetworkSource(:final uri, :final headers, :final isLive) =>
      'MediaSource.network(${redactedUrl(uri)}, '
          'headers: ${headers.keys.join(', ')}'
          '${isLive ? ', isLive: true' : ''})',
    MediaFileSource(:final path) => 'MediaSource.file($path)',
    MediaAssetSource(:final name, :final package) =>
      'MediaSource.asset($name, package: $package)',
    MediaBytesSource(:final bytes, :final mimeType) =>
      'MediaSource.bytes(${bytes.length} bytes, $mimeType)',
  };
}
