import 'dart:convert';
import 'dart:typed_data';

import 'remote/remote_test_zip.dart';

List<int> lottieFile(List<Map<String, Object>> assets) => utf8.encode(
  jsonEncode({
    'v': '5.7.4',
    'fr': 30,
    'ip': 0,
    'op': 1,
    'w': 4,
    'h': 4,
    'assets': assets,
    'layers': <Object>[],
  }),
);

/// An image asset of a lottie animation, the file [name] under [folder].
Map<String, Object> lottieImage(String name, {String folder = ''}) => {
  'id': 'i0',
  'w': 4,
  'h': 4,
  'u': folder,
  'p': name,
};

String dataUri(List<int> bytes, {String type = 'image/png'}) =>
    'data:$type;base64,${base64Encode(bytes)}';

/// A real MP3 of three silent frames after its tag.
final Uint8List silentMp3 = base64Decode(
  'SUQzBAAAAAAAIlRTU0UAAAAOAAADTGF2ZjYzLjEuMTAyAAAAAAAAAAAAAAD/4xjEAAAAA0gAAA'
  'AATEFNRTQuMFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV'
  'VVVVVVX/4xjEOwAAA0gAAAAAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV'
  'VVVVVVVVVVVVVVVVVVVVVVVVVVVVX/4xjEdgAAA0gAAAAAVVVVVVVVVVVVVVVVVVVVVVVVVVVV'
  'VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVU=',
);

/// A PICT of [side] by [side] pixels, which macOS draws. No reader looks at its
/// first 512 bytes, so they start with [signature].
Uint8List pict(int side, List<int> signature) {
  final sides = [side >> 8, side & 0xFF, side >> 8, side & 0xFF];
  return Uint8List.fromList([
    ...signature, ...List.filled(512 - signature.length, 0), //
    0, 0, 0, 0, 0, 0, ...sides, // length, then the frame
    0, 0x11, 2, 0xFF, 0x0C, 0, 0xFF, 0xFE, 0, 0, // version 2 and its header
    0, 72, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, ...sides, 0, 0, 0, 0, //
    0, 0x31, 0, 0, 0, 0, ...sides, // a painted rectangle
    0, 0xFF, // the end
  ]);
}

/// A `.lottie` zip of [files].
List<int> dotLottie(Map<String, List<int>> files) => buildZip([
  for (final MapEntry(:key, :value) in files.entries)
    ZipEntryFixture(key, value),
]);

/// A `data:` name that holds [picture] and normalizes to `big.png`, the
/// form the player matches a packed file by.
String traversingDataUri(List<int> picture) {
  final bytes = [
    for (final byte in picture) '%${byte.toRadixString(16).padLeft(2, '0')}',
  ].join();
  return 'data:,$bytes/../big.png';
}
