import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/picture_header.dart';

/// Whether [bytes] are a picture the media viewer's decode budget allows,
/// read from the header without decoding any pixel.
///
/// False for a format the header reader does not know, a header it cannot
/// read, and a size over the budget. Ask it before decoding a picture from a
/// source you do not trust.
bool canDecodeMediaPicture(Uint8List bytes) {
  final header = readPictureHeader(bytes);
  return header is PictureSize && !isRefusedHeader(header);
}
