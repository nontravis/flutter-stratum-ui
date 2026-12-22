import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_guarded_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_image_header.dart';

/// Whether [bytes] are a picture the media viewer's decode budget allows,
/// read from the header without decoding any pixel.
///
/// False for a format the header reader does not know, a header it cannot
/// read, and a size over the budget. Ask it before decoding a picture from a
/// source you do not trust.
bool canDecodeMediaPicture(Uint8List bytes) {
  final header = readMediaViewerImageHeader(bytes);
  return header is MediaViewerImageSize && !isRefusedHeader(header);
}
