import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui/src/themes/picture_header.dart';

/// Whether [bytes] are a picture the media viewer's decode budget allows,
/// read from the header without decoding any pixel.
///
/// False for an AVIF, a format the header reader does not know, a header it
/// cannot read, a size over the budget, and an animated PNG with a frame
/// outside its canvas or frames that together pass the budget. A system decoder
/// can find a bigger picture behind a small header, so check the size it gives
/// too, before decoding a picture from a source you do not trust.
bool canDecodeMediaPicture(Uint8List bytes) => isDecodablePicture(bytes);
