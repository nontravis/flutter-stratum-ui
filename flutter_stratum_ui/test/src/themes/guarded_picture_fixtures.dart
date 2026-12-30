import 'dart:async';
import 'dart:convert' show base64Decode;
import 'dart:typed_data' show ByteData, Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_test/flutter_test.dart'
    show Finder, WidgetTester, createTestImage, find;

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = c & 1 == 1 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final byte in bytes) {
    c = _crcTable[(c ^ byte) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

List<int> _be32(int value) => [
  (value >> 24) & 0xFF,
  (value >> 16) & 0xFF,
  (value >> 8) & 0xFF,
  value & 0xFF,
];

List<int> _chunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  return [..._be32(data.length), ...body, ..._be32(_crc32(body))];
}

/// A zlib stream of 32 zero bytes, the data of a picture's one scanline.
const List<int> _scanlineData = [120, 156, 99, 96, 192, 15, 0, 0, 32, 0, 1];

Uint8List _png(int width, int height, List<int> data) => Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // signature
  ..._chunk('IHDR', [..._be32(width), ..._be32(height), 8, 6, 0, 0, 0]),
  ..._chunk('IDAT', data),
  ..._chunk('IEND', const []),
]);

/// A PNG whose header declares [width] by [height] pixels and whose data is a
/// few bytes of one scanline, never the full picture.
Uint8List hostilePng(int width, int height) =>
    _png(width, height, _scanlineData);

/// A PNG whose 64 by 48 header reads fine and whose picture data is garbage,
/// so only the decode fails.
Uint8List corruptPng() => _png(64, 48, List<int>.filled(40, 0xA5));

/// The region of one frame of an [animatedPng].
typedef PngFrame = ({int width, int height, int x, int y});

/// A frame that fills the 64 by 48 canvas of an [animatedPng].
const PngFrame wholeCanvas = (width: 64, height: 48, x: 0, y: 0);

List<int> _frameControl(int sequence, PngFrame frame) => _chunk('fcTL', [
  ..._be32(sequence),
  ..._be32(frame.width),
  ..._be32(frame.height),
  ..._be32(frame.x),
  ..._be32(frame.y),
  0, 1, 0, 10, 0, 0, // a tenth of a second, then kept, then drawn over
]);

/// An animated PNG of a 64 by 48 canvas whose [frames] declare their own
/// regions, each with a few bytes of data, never a full picture.
///
/// With [hidesDefault], the still picture is no part of the animation, so every
/// frame follows it; else the first frame is the still picture. [canvas] is the
/// region its header declares.
Uint8List animatedPng(
  List<PngFrame> frames, {
  bool hidesDefault = false,
  PngFrame canvas = wholeCanvas,
}) {
  var sequence = 0;
  return Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // signature
    ..._chunk('IHDR', [
      ..._be32(canvas.width),
      ..._be32(canvas.height),
      8,
      6,
      0,
      0,
      0,
    ]),
    ..._chunk('acTL', [..._be32(frames.length), ..._be32(0)]),
    if (hidesDefault) ..._chunk('IDAT', _scanlineData),
    for (final (index, frame) in frames.indexed) ...[
      ..._frameControl(sequence++, frame),
      if (index == 0 && !hidesDefault)
        ..._chunk('IDAT', _scanlineData)
      else
        ..._chunk('fdAT', [..._be32(sequence++), ..._scanlineData]),
    ],
    ..._chunk('IEND', const []),
  ]);
}

/// [frame] as a chunk of its own, to put where a test wants it.
List<int> pngFrameChunk(PngFrame frame) => _frameControl(0, frame);

List<int> _le16(int value) => [value & 0xFF, value >> 8];

/// One 1 by 1 frame of a GIF, with a graphic control extension before it.
const List<int> _gifFrame = [
  0x21, 0xF9, 4, 0, 10, 0, 0, 0, // graphic control
  0x2C, 0, 0, 0, 0, 1, 0, 1, 0, 0, // image descriptor
  2, 2, 0x44, 1, 0, // LZW data: one pixel
];

/// A GIF of two frames whose logical screen declares [width] by [height]
/// pixels, so a few bytes claim a big animation; with [loops], it plays
/// without end.
Uint8List animatedGif(int width, int height, {bool loops = false}) =>
    Uint8List.fromList([
      ...'GIF89a'.codeUnits,
      ..._le16(width),
      ..._le16(height),
      0x80, 0, 0, // two-color table, background, aspect
      0, 0, 0, 255, 255, 255, // the color table
      if (loops) ...[0x21, 0xFF, 11, ...'NETSCAPE2.0'.codeUnits, 3, 1, 0, 0, 0],
      ..._gifFrame,
      ..._gifFrame,
      0x3B,
    ]);

/// A 1 by 1 GIF whose graphic control block is 3 bytes, not 4: the engine
/// decodes it, and the header reader cannot say what each browser would read.
Uint8List oddGif() => Uint8List.fromList([
  ...'GIF89a'.codeUnits,
  ..._le16(1),
  ..._le16(1),
  0x80, 0, 0, // two-color table, background, aspect
  0, 0, 0, 255, 255, 255, // the color table
  0x21, 0xF9, 3, 0, 10, 0, 0, // graphic control, a byte short
  0x2C, 0, 0, 0, 0, 1, 0, 1, 0, 0, // image descriptor
  2, 2, 0x44, 1, 0, // LZW data: one pixel
  0x3B,
]);

/// A still HEIC with a movie box, a layout the header reader cannot read.
Uint8List movingHeic() =>
    Uint8List.fromList([...plainHeic(64, 48), ...isoBox('moov', const [])]);

/// A real AVIF of 8 by 8 red pixels, which the engine draws where the platform
/// reads AVIF, such as macOS.
Uint8List realAvif() => base64Decode(
  'AAAAIGZ0eXBhdmlmAAAAAE1pUHJhdmlmbWlhZm1pZjEAAAEhbWV0YQAAAAAAAAAhaGRscgAAAA'
  'AAAAAAcGljdAAAAAAAAAAAAAAAAAAAAAAkZGluZgAAABxkcmVmAAAAAAAAAAEAAAAMdXJsIAAA'
  'AAEAAAAOcGl0bQAAAAAAAQAAACNpaW5mAAAAAAABAAAAFWluZmUCAAAAAAEAAGF2MDEAAAAAgW'
  'lwcnAAAABgaXBjbwAAABNjb2xybmNseAACAAIABoAAAAAMY2xsaQDLAEAAAAAUaXNwZQAAAAAA'
  'AAAIAAAACAAAAAlpcm90AAAAABBwaXhpAAAAAAMICAgAAAAMYXYxQ4EADAAAAAAZaXBtYQAAAA'
  'AAAAABAAEGgQIDBYaEAAAAHmlsb2MAAAAARAAAAQABAAAAAQAAAVEAAAAmAAAAAW1kYXQAAAAA'
  'AAAANhIACgwAAAABF+f/wIEBA0IyFBABkgAIIIIgAGjTBoezviHWB364',
);

/// An AVIF image sequence: a movie box after a still.
Uint8List movingAvif() => Uint8List.fromList([
  ...isoFile(const [], brand: 'avis', compatible: const ['avif', 'avis']),
  ...plainAvif(64, 48).skip(_avifTypeLength),
  ...isoBox('moov', const []),
]);

/// The length of the file type box of a [plainAvif].
const int _avifTypeLength = 32;

List<int> _be16(int value) => [(value >> 8) & 0xFF, value & 0xFF];

/// A box of an ISO base media file: its length, [type], then [body].
List<int> isoBox(String type, List<int> body) => [
  ..._be32(8 + body.length),
  ...type.codeUnits,
  ...body,
];

/// An [isoBox] whose body opens with [version] and three zero flag bytes.
List<int> isoFullBox(String type, List<int> body, {int version = 0}) =>
    isoBox(type, [version, 0, 0, 0, ...body]);

/// The box that declares a picture of [width] by [height] pixels.
List<int> isoSizeBox(int width, int height) =>
    isoFullBox('ispe', [..._be32(width), ..._be32(height)]);

/// The boxes that hold [properties] of a file's pictures.
List<int> isoProperties(List<int> properties) => isoBox('iprp', [
  ...isoBox('ipco', properties),
  ...isoFullBox('ipma', _be32(0)),
]);

/// An ISO base media file of [brand] and [compatible] brands, then [boxes].
Uint8List isoFile(
  List<int> boxes, {
  String brand = 'heic',
  List<String> compatible = const ['mif1', 'heic'],
}) => Uint8List.fromList([
  ...isoBox('ftyp', [
    ...brand.codeUnits,
    ..._be32(0),
    for (final name in compatible) ...name.codeUnits,
  ]),
  ...boxes,
]);

/// An AVIF still of one picture that declares [width] by [height] pixels, laid
/// out as encoders write it, with no picture data a decoder would accept.
Uint8List plainAvif(int width, int height) => isoFile(
  brand: 'avif',
  compatible: const ['avif', 'mif1', 'miaf', 'MA1B'],
  _still(
    width,
    height,
    itemType: 'av01',
    settings: isoBox('av1C', [0x81, 0, 0x0C, 0]),
  ),
);

/// A HEIC still of one untiled picture that declares [width] by [height]
/// pixels, laid out as a desktop converter writes it, with no picture data a
/// decoder would accept.
///
/// Its one item is of [itemType], which a HEIC writes as `hvc1`.
Uint8List plainHeic(
  int width,
  int height, {
  String itemType = 'hvc1',
  List<String> compatible = const ['mif1', 'heic'],
}) => isoFile(
  compatible: compatible,
  _still(
    width,
    height,
    itemType: itemType,
    settings: isoBox('hvcC', List.filled(23, 1)),
  ),
);

List<int> _still(
  int width,
  int height, {
  required String itemType,
  required List<int> settings,
}) => [
  ...isoFullBox('meta', [
    ..._pictureHandler,
    ...isoBox('dinf', [
      ...isoFullBox('dref', [
        ..._be32(1),
        ...isoBox('url ', [0, 0, 0, 1]),
      ]),
    ]),
    ...isoFullBox('pitm', _be16(1)),
    ...isoFullBox('iloc', [
      0x44, 0, ..._be16(1), // 4 byte offsets and lengths, one item
      ..._be16(1), ..._be16(0), ..._be16(1), ..._be32(0), ..._be32(16),
    ]),
    ...isoItemInfos([isoItemInfo(1, itemType)]),
    ...isoProperties([
      ...isoSizeBox(width, height),
      ...isoFullBox('pixi', [3, 8, 8, 8]),
      ...settings,
    ]),
  ]),
  ...isoBox('mdat', List.filled(16, 0)),
];

/// A HEIC photo laid out as a phone writes it: 512 by 512 tiles, joined by a
/// grid that declares [width] by [height] pixels.
///
/// The grid's own data declares [gridWidth] by [gridHeight], in 32 bits with
/// [hasWideGrid]; it sits in the header boxes, or with [isGridInFile] in the
/// media data ahead of them.
Uint8List tiledHeic(
  int width,
  int height, {
  int? gridWidth,
  int? gridHeight,
  String derivedType = 'grid',
  bool hasWideGrid = false,
  bool isGridInFile = false,
  String brand = 'heic',
}) {
  const tileSide = 512;
  const gridItem = 49;
  const exifItem = 50;
  const fileTypeLength = 24;
  final sides = [gridWidth ?? width, gridHeight ?? height];
  final grid = [
    0, if (hasWideGrid) 1 else 0, // version, then the field size flag
    // Rows and columns less one, or the fill color of an overlay.
    if (derivedType == 'grid') ...[5, 7] else ...List.filled(8, 0),
    for (final side in sides) ...(hasWideGrid ? _be32(side) : _be16(side)),
  ];
  List<int> location(int item, int method, int offset, int length) => [
    ..._be16(item), ..._be16(method), ..._be16(0), //
    ..._be16(1), ..._be32(offset), ..._be32(length),
  ];
  return isoFile(brand: brand, [
    if (isGridInFile) ...isoBox('mdat', grid),
    ...isoFullBox('meta', [
      ..._pictureHandler,
      ...isoFullBox('pitm', _be16(gridItem)),
      ...isoItemInfos([
        isoItemInfo(1, 'hvc1'),
        isoItemInfo(2, 'hvc1'),
        isoItemInfo(gridItem, derivedType),
        isoItemInfo(exifItem, 'Exif'),
      ]),
      ...isoFullBox('iref', [
        ...isoBox('dimg', [
          ..._be16(gridItem), ..._be16(2), ..._be16(1), ..._be16(2), //
        ]),
      ]),
      ...isoProperties([
        ...isoBox('colr', 'prof'.codeUnits),
        ...isoBox('hvcC', List.filled(23, 1)),
        ...isoSizeBox(tileSide, tileSide),
        ...isoBox('irot', [3]),
        ...isoFullBox('pixi', [3, 8, 8, 8]),
        ...isoSizeBox(width, height),
      ]),
      ...isoBox('idat', isGridInFile ? const [] : grid),
      ...isoFullBox('iloc', version: 1, [
        0x44, 0, ..._be16(3), // 4 byte offsets and lengths, three items
        ...location(1, 0, 0, 16),
        ...location(2, 0, 0, 16),
        if (isGridInFile)
          ...location(gridItem, 0, fileTypeLength + 8, grid.length)
        else
          ...location(gridItem, 1, 0, grid.length),
      ]),
    ]),
    ...isoBox('mdat', List.filled(32, 0xA5)),
  ]);
}

final List<int> _pictureHandler = isoFullBox('hdlr', [
  ..._be32(0), ...'pict'.codeUnits, ...List.filled(13, 0), //
]);

/// The box that lists the pictures and metadata of a file, one per
/// [isoItemInfo] in [infos].
List<int> isoItemInfos(List<List<int>> infos) => isoFullBox('iinf', [
  ..._be16(infos.length),
  for (final info in infos) ...info,
]);

/// The box that names the [type] of [item].
List<int> isoItemInfo(int item, String type) => isoFullBox('infe', version: 2, [
  ..._be16(item), ..._be16(0), ...type.codeUnits, 0, //
]);

/// A picture that decodes [bytes] through the callback it is given, and is no
/// [MemoryImage], so no Dart header read sees it.
class BytesImage extends ImageProvider<BytesImage> {
  /// Creates a picture of [bytes].
  const new(this.bytes);

  /// The encoded picture.
  final Uint8List bytes;

  @override
  Future<BytesImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<BytesImage>(this);

  @override
  ImageStreamCompleter loadImage(BytesImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(
        codec: ui.ImmutableBuffer.fromUint8List(bytes).then(decode),
        scale: 1,
      );
}

/// [provider] without the guards and resizes wrapped around it.
ImageProvider sourceOf(ImageProvider provider) => switch (provider) {
  ResizeImage(:final imageProvider) => sourceOf(imageProvider),
  GuardedImage(:final inner) => sourceOf(inner),
  _ => provider,
};

/// A memory picture that calls [onGranted] each time its decode is granted a
/// codec, so a test sees a decode the guard let through.
class DecodeGrantedMemoryImage extends MemoryImage {
  /// Creates a picture of [bytes] that reports each granted decode.
  const new(super.bytes, {required this.onGranted});

  /// Runs once per codec the decode callback hands back.
  final VoidCallback onGranted;

  @override
  ImageStreamCompleter loadImage(
    MemoryImage key,
    ImageDecoderCallback decode,
  ) => super.loadImage(key, (buffer, {getTargetSize}) async {
    final codec = await decode(buffer, getTargetSize: getTargetSize);
    onGranted();
    return codec;
  });
}

/// A picture that declares more pixels than the decode budget in a few bytes,
/// and counts in [onGranted] each decode it is granted. It ends the load at
/// the grant, so an unguarded draw fails too and decodes no pixel.
MemoryImage overBudgetPicture({required VoidCallback onGranted}) =>
    DecodeGrantedMemoryImage(
      hostilePng(16000, 16000),
      onGranted: () {
        onGranted();
        throw const Decoded();
      },
    );

/// Lets the engine work between frames until no picture is still loading.
Future<void> letPicturesLoad(WidgetTester tester) async {
  final cache = PaintingBinding.instance.imageCache;
  for (
    var turn = 0;
    turn < 10 || (turn < 500 && cache.pendingImageCount > 0);
    turn++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
}

/// Thrown by a stub decode, so a test can tell a decode that ran from the
/// guard's own refusal.
class Decoded implements Exception {
  /// Creates the marker.
  const new();
}

/// A decode that ends in [Decoded] after it frees the buffer it was given, as
/// a real decode does, and a count of its calls.
(ImageDecoderCallback, int Function()) countingDecode() {
  var calls = 0;
  Future<ui.Codec> decode(
    ui.ImmutableBuffer buffer, {
    ui.TargetImageSizeCallback? getTargetSize,
  }) {
    calls++;
    buffer.dispose();
    throw const Decoded();
  }

  return (decode, () => calls);
}

/// What a load ended in: its error, or null when a picture arrived.
Future<Object?> loadOutcome(
  ImageProvider provider,
  ImageDecoderCallback decode, {
  void Function()? onStarted,
}) async {
  final key = await provider.obtainKey(ImageConfiguration.empty);
  final done = Completer<Object?>();
  // ignore: invalid_use_of_protected_member, the stub decode needs loadImage.
  final stream = provider.loadImage(key, decode);
  onStarted?.call();
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      info.image.dispose();
      if (!done.isCompleted) done.complete(null);
    },
    onError: (error, _) {
      if (!done.isCompleted) done.complete(error);
    },
  );
  stream.addListener(listener);
  final outcome = await done.future;
  stream.removeListener(listener);
  return outcome;
}

/// A real PNG of [width] by [height] pixels.
Future<Uint8List> realPng(int width, int height) async {
  final image = await createTestImage(
    width: width,
    height: height,
    cache: false,
  );
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return Uint8List.sublistView(data ?? ByteData(0));
}

/// The decoded pictures drawn from a source that [isWanted], never one that
/// stands in for it inside the same [Image].
Finder drawnFrom(bool Function(ImageProvider source) isWanted) =>
    find.byElementPredicate((element) {
      final widget = element.widget;
      if (widget is! RawImage || widget.image == null) return false;
      final image = element.findAncestorWidgetOfExactType<Image>();
      return image != null && isWanted(sourceOf(image.image));
    });
