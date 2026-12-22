import 'dart:math' as math;
import 'dart:typed_data';

/// What the header of an encoded picture says.
sealed class MediaViewerImageHeader {
  const new();
}

/// A header that declares a picture of [width] by [height] pixels.
final class MediaViewerImageSize extends MediaViewerImageHeader {
  /// Creates a declared size.
  const new(this.width, this.height);

  /// The declared width in pixels.
  final int width;

  /// The declared height in pixels.
  final int height;
}

/// Bytes of a format this reader does not know.
final class MediaViewerImageUnknown extends MediaViewerImageHeader {
  /// Creates the unknown verdict.
  const new();
}

/// Bytes of a known format whose header is cut short or malformed.
final class MediaViewerImageUnreadable extends MediaViewerImageHeader {
  /// Creates the unreadable verdict.
  const new();
}

/// Reads the pixel size [bytes] declare, without decoding any pixel.
///
/// Reads PNG (APNG too), JPEG, GIF, WebP (lossy, lossless, and extended), BMP,
/// HEIF, and AVIF; any other magic gives [MediaViewerImageUnknown]. Every read
/// is bounds-checked: bytes that run out, or a length field that does not fit,
/// give [MediaViewerImageUnreadable]. A HEIF or AVIF file reads as the largest
/// width and the largest height it declares anywhere. Never throws.
MediaViewerImageHeader readMediaViewerImageHeader(Uint8List bytes) {
  final view = ByteData.sublistView(bytes);
  if (_startsWith(bytes, _isoFileType, 4)) return _readIsoFile(view);
  if (_startsWith(bytes, _pngSignature)) return _readPng(view);
  if (_startsWith(bytes, _jpegSignature)) return _readJpeg(view);
  if (_startsWith(bytes, _gifSignature)) return _readGif(view);
  if (_isWebP(bytes)) return _readWebP(view);
  if (_startsWith(bytes, _bmpSignature)) return _readBmp(view);
  return const MediaViewerImageUnknown();
}

const List<int> _pngSignature = [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
];
const List<int> _jpegSignature = [0xFF, 0xD8];
const List<int> _gifSignature = [0x47, 0x49, 0x46, 0x38]; // GIF8
const List<int> _bmpSignature = [0x42, 0x4D]; // BM
const List<int> _isoFileType = [0x66, 0x74, 0x79, 0x70]; // ftyp

bool _startsWith(Uint8List bytes, List<int> prefix, [int offset = 0]) {
  if (bytes.length < offset + prefix.length) return false;
  for (var i = 0; i < prefix.length; i++) {
    if (bytes[offset + i] != prefix[i]) return false;
  }
  return true;
}

bool _isWebP(Uint8List bytes) =>
    _startsWith(bytes, 'RIFF'.codeUnits) &&
    _startsWith(bytes, 'WEBP'.codeUnits, 8);

/// The size of [width] by [height], or unreadable when either is not above 0.
MediaViewerImageHeader _sizeOf(int width, int height) => width > 0 && height > 0
    ? MediaViewerImageSize(width, height)
    : const MediaViewerImageUnreadable();

MediaViewerImageHeader _readPng(ByteData view) {
  // Signature, chunk length, 'IHDR', then width and height.
  const needed = 24;
  if (view.lengthInBytes < needed) return const MediaViewerImageUnreadable();
  final isHeaderChunk = view.getUint32(12) == 0x49484452; // 'IHDR'
  if (!isHeaderChunk) return const MediaViewerImageUnreadable();
  return _sizeOf(view.getUint32(16), view.getUint32(20));
}

/// The canvas the first frame of a GIF needs: the logical screen, grown to
/// hold the frame at its offset, as the decoders size it.
MediaViewerImageHeader _readGif(ByteData view) {
  const screenEnd = 13;
  final length = view.lengthInBytes;
  if (length < screenEnd) return const MediaViewerImageUnreadable();
  final packed = view.getUint8(10);
  final hasColorTable = packed & 0x80 != 0;
  var offset = screenEnd + (hasColorTable ? 3 * (1 << ((packed & 7) + 1)) : 0);
  // Each step moves forward, so the walk ends.
  while (offset < length) {
    switch (view.getUint8(offset)) {
      case 0x21:
        final next = _skipGifExtension(view, offset);
        if (next == null) return const MediaViewerImageUnreadable();
        offset = next;
      case 0x2C: // image descriptor: left, top, width, height
        if (offset + 10 > length) return const MediaViewerImageUnreadable();
        final left = view.getUint16(offset + 1, Endian.little);
        final top = view.getUint16(offset + 3, Endian.little);
        final width = view.getUint16(offset + 5, Endian.little);
        final height = view.getUint16(offset + 7, Endian.little);
        return _sizeOf(
          math.max(view.getUint16(6, Endian.little), left + width),
          math.max(view.getUint16(8, Endian.little), top + height),
        );
      default: // a trailer, or bytes that are no block
        return const MediaViewerImageUnreadable();
    }
  }
  return const MediaViewerImageUnreadable();
}

const _gifGraphicControlLabel = 0xF9;
const _gifApplicationLabel = 0xFF;
const _gifGraphicControlLength = 4;
const _gifLoopIdentifiers = ['NETSCAPE2.0', 'ANIMEXTS1.0'];

/// The offset past the extension at [start]: a label, then data sub-blocks up
/// to a 0 length. Null when it is cut short, or when decoders read its
/// sub-blocks apart: Gecko reads a graphic control block of any length as at
/// least 4 bytes and a loop count block as at least 3, where others read each
/// length as written, so the first frame each finds can differ.
int? _skipGifExtension(ByteData view, int start) {
  final length = view.lengthInBytes;
  final firstBlock = start + 2;
  if (firstBlock >= length) return null;
  final label = view.getUint8(start + 1);
  final firstLength = view.getUint8(firstBlock);
  final isGraphicControl = label == _gifGraphicControlLabel;
  if (isGraphicControl && firstLength != _gifGraphicControlLength) return null;
  final isLoopCount =
      label == _gifApplicationLabel &&
      _gifLoopIdentifiers.any((id) => _hasAsciiAt(view, firstBlock + 1, id));
  var offset = firstBlock;
  var isFirst = true;
  while (offset < length) {
    final blockLength = view.getUint8(offset);
    final isShortBlock = blockLength == 1 || blockLength == 2;
    final isShortLoopBlock = isLoopCount && !isFirst && isShortBlock;
    if (isShortLoopBlock) return null;
    offset += 1 + blockLength;
    if (blockLength == 0) return offset;
    isFirst = false;
  }
  return null;
}

bool _hasAsciiAt(ByteData view, int offset, String text) {
  if (view.lengthInBytes < offset + text.length) return false;
  for (var i = 0; i < text.length; i++) {
    if (view.getUint8(offset + i) != text.codeUnitAt(i)) return false;
  }
  return true;
}

MediaViewerImageHeader _readBmp(ByteData view) {
  const coreHeaderSize = 12;
  if (view.lengthInBytes < 18) return const MediaViewerImageUnreadable();
  final headerSize = view.getUint32(14, Endian.little);
  if (headerSize == coreHeaderSize) {
    if (view.lengthInBytes < 22) return const MediaViewerImageUnreadable();
    return _sizeOf(
      view.getUint16(18, Endian.little),
      view.getUint16(20, Endian.little),
    );
  }
  if (view.lengthInBytes < 26) return const MediaViewerImageUnreadable();
  final width = view.getInt32(18, Endian.little);
  final height = view.getInt32(22, Endian.little);
  // A negative height marks a top-down bitmap.
  return _sizeOf(width, height.abs());
}

MediaViewerImageHeader _readWebP(ByteData view) {
  if (view.lengthInBytes < 16) return const MediaViewerImageUnreadable();
  final format = view.getUint32(12);
  switch (format) {
    case 0x56503820: // 'VP8 '
      if (view.lengthInBytes < 30) return const MediaViewerImageUnreadable();
      final hasStartCode =
          view.getUint8(23) == 0x9D &&
          view.getUint8(24) == 0x01 &&
          view.getUint8(25) == 0x2A;
      if (!hasStartCode) return const MediaViewerImageUnreadable();
      return _sizeOf(
        view.getUint16(26, Endian.little) & 0x3FFF,
        view.getUint16(28, Endian.little) & 0x3FFF,
      );
    case 0x5650384C: // 'VP8L'
      if (view.lengthInBytes < 25 || view.getUint8(20) != 0x2F) {
        return const MediaViewerImageUnreadable();
      }
      final bits = view.getUint32(21, Endian.little);
      return _sizeOf((bits & 0x3FFF) + 1, ((bits >> 14) & 0x3FFF) + 1);
    case 0x56503858: // 'VP8X'
      if (view.lengthInBytes < 30) return const MediaViewerImageUnreadable();
      return _sizeOf(_uint24(view, 24) + 1, _uint24(view, 27) + 1);
  }
  return const MediaViewerImageUnreadable();
}

int _uint24(ByteData view, int offset) =>
    view.getUint8(offset) |
    (view.getUint8(offset + 1) << 8) |
    (view.getUint8(offset + 2) << 16);

/// Finds the first frame header the way a decoder does: skips bytes that
/// are no marker, runs of `FF`, and stuffed `FF 00` pairs, then reads a
/// marker and jumps over its segment.
MediaViewerImageHeader _readJpeg(ByteData view) {
  final length = view.lengthInBytes;
  var offset = 2;
  // Each step moves forward at least one byte, so the walk ends.
  while (true) {
    while (offset < length && view.getUint8(offset) != 0xFF) {
      offset++;
    }
    while (offset < length && view.getUint8(offset) == 0xFF) {
      offset++;
    }
    if (offset >= length) return const MediaViewerImageUnreadable();
    final marker = view.getUint8(offset++);
    final isStandalone =
        marker == 0x00 || marker == 0x01 || (marker >= 0xD0 && marker <= 0xD8);
    if (isStandalone) continue;
    // End of image, or start of the scan, before any frame header.
    if (marker == 0xD9 || marker == 0xDA) {
      return const MediaViewerImageUnreadable();
    }
    if (offset + 2 > length) return const MediaViewerImageUnreadable();
    final segmentLength = view.getUint16(offset);
    if (segmentLength < 2) return const MediaViewerImageUnreadable();
    final isFrameHeader =
        marker >= 0xC0 &&
        marker <= 0xCF &&
        marker != 0xC4 &&
        marker != 0xC8 &&
        marker != 0xCC;
    if (isFrameHeader) {
      // Length, precision, height, width.
      if (segmentLength < 8 || offset + 7 > length) {
        return const MediaViewerImageUnreadable();
      }
      return _sizeOf(view.getUint16(offset + 5), view.getUint16(offset + 3));
    }
    offset += segmentLength;
  }
}

/// The brands that mark an ISO base media file as a HEIF or AVIF picture.
const _isoPictureBrands = {
  'heic', 'heix', 'heim', 'heis', 'hevc', 'hevx', //
  'mif1', 'msf1', 'avif', 'avis',
};

MediaViewerImageHeader _readIsoFile(ByteData view) {
  try {
    return _IsoFileReader(view).read();
  } on _MalformedIsoFile {
    return const MediaViewerImageUnreadable();
  }
}

/// A box whose length, version, or place decoders could read apart.
class _MalformedIsoFile implements Exception {
  const new();
}

/// One box of an ISO base media file: its type and where its body lies.
class _IsoBox {
  const new(this.type, this.start, this.end);

  final String type;
  final int start;
  final int end;
}

/// Reads the size of a HEIF or AVIF file from its boxes.
///
/// Decoders pick the size from different boxes, so this takes the largest
/// width and height over all of them: it can refuse a picture, never pass one
/// as smaller than it is.
class _IsoFileReader {
  new(this._view);

  final ByteData _view;

  int _width = 0;
  int _height = 0;

  /// The deepest nesting a size sits at: a sample entry inside a track.
  static const _maxDepth = 8;

  static const _sizeBoxType = 'ispe';
  static const _boxHeaderLength = 8;
  static const _longBoxHeaderLength = 16;
  static const _fullBoxHeaderLength = 4;

  MediaViewerImageHeader read() {
    final fileType = _boxAt(0, _view.lengthInBytes, isTopLevel: true);
    if (!_isPicture(fileType)) return const MediaViewerImageUnknown();
    _readBoxes(fileType.end, _view.lengthInBytes, 0);
    return _sizeOf(_width, _height);
  }

  bool _isPicture(_IsoBox fileType) {
    const minorVersionOffset = 4;
    for (var at = fileType.start; at + 4 <= fileType.end; at += 4) {
      final isMinorVersion = at == fileType.start + minorVersionOffset;
      if (isMinorVersion) continue;
      if (_isoPictureBrands.contains(_type(at, fileType.end))) return true;
    }
    return false;
  }

  // MARK: - Boxes

  void _readBoxes(int start, int end, int depth) {
    if (depth > _maxDepth) throw const _MalformedIsoFile();
    for (final box in _boxes(start, end, isTopLevel: depth == 0)) {
      switch (box.type) {
        case 'moov' || 'trak' || 'mdia' || 'minf' || 'stbl' || 'iprp' || 'ipco':
          _readBoxes(box.start, box.end, depth + 1);
        case 'meta':
          // Decoders disagree on whether one with flags holds plain boxes.
          if (_uint(box.start, 4, box.end) != 0) {
            throw const _MalformedIsoFile();
          }
          final children = box.start + _fullBoxHeaderLength;
          _readBoxes(children, box.end, depth + 1);
          _readDerivedPictures(children, box.end);
        case _sizeBoxType:
          _growBySides(box.start + _fullBoxHeaderLength, 4, box.end);
        case 'tkhd':
          _readTrackHeader(box);
        case 'stsd':
          _readSampleEntries(box);
        case 'mdat' || 'free' || 'skip' || 'uuid':
          // No decoder looks for boxes in here.
          break;
        case 'mini':
          // A header with no boxes, which holds a size of its own.
          throw const _MalformedIsoFile();
        default:
          _refuseHiddenSize(box);
      }
    }
  }

  /// The boxes from [start] to [end], which they must fill exactly.
  Iterable<_IsoBox> _boxes(
    int start,
    int end, {
    bool isTopLevel = false,
  }) sync* {
    var offset = start;
    // Each box is at least its own header long, so the walk ends.
    while (offset < end) {
      final box = _boxAt(offset, end, isTopLevel: isTopLevel);
      yield box;
      offset = box.end;
    }
  }

  _IsoBox _boxAt(int offset, int end, {required bool isTopLevel}) {
    final declared = _uint(offset, 4, end);
    final type = _type(offset + 4, end);
    final (length, headerLength) = switch (declared) {
      // To the end of the file. Inside a parent decoders read it apart.
      0 when isTopLevel => (end - offset, _boxHeaderLength),
      1 => (_uint(offset + _boxHeaderLength, 8, end), _longBoxHeaderLength),
      _ => (declared, _boxHeaderLength),
    };
    if (length < headerLength || length > end - offset) {
      throw const _MalformedIsoFile();
    }
    return _IsoBox(type, offset + headerLength, offset + length);
  }

  /// Refuses a [box] this reader does not open when it holds a size box, since
  /// some decoder may open it.
  void _refuseHiddenSize(_IsoBox box) {
    const sizeBoxLength = 20;
    final type = _sizeBoxType.codeUnits;
    for (var at = box.start + 4; at + type.length <= box.end; at++) {
      if (_view.getUint8(at) != type.first) continue;
      if (!_hasAsciiAt(_view, at, _sizeBoxType)) continue;
      final length = _uint(at - 4, 4, box.end);
      final fits = length >= sizeBoxLength && length <= box.end - (at - 4);
      if (fits || length == 1) throw const _MalformedIsoFile();
    }
  }

  // MARK: - Tracks

  void _readTrackHeader(_IsoBox box) {
    final sides = switch (_uint(box.start, 1, box.end)) {
      0 => box.start + 76,
      1 => box.start + 88,
      _ => throw const _MalformedIsoFile(),
    };
    // 16.16 fixed point numbers, whose whole part comes first.
    _grow(_uint(sides, 2, box.end), _uint(sides + 4, 2, box.end));
  }

  void _readSampleEntries(_IsoBox box) {
    const entriesOffset = 8;
    const sidesOffset = 24;
    const sidesLength = 4;
    for (final entry in _boxes(box.start + entriesOffset, box.end)) {
      final sides = entry.start + sidesOffset;
      if (sides + sidesLength > entry.end) continue;
      final width = _uint(sides, 2, entry.end);
      final height = _uint(sides + 2, 2, entry.end);
      // A sound entry holds its sample rate here, whose second half is 0.
      if (width > 0 && height > 0) _grow(width, height);
    }
    _refuseHiddenSize(box);
  }

  // MARK: - Derived pictures

  /// Reads the canvas of each grid and overlay the header boxes from [start]
  /// to [end] list: their data declares it apart from their size box, and a
  /// decoder may allocate by either.
  void _readDerivedPictures(int start, int end) {
    _IsoBox? infos;
    _IsoBox? locations;
    _IsoBox? data;
    for (final box in _boxes(start, end)) {
      switch (box.type) {
        case 'iinf' when infos == null:
          infos = box;
        case 'iloc' when locations == null:
          locations = box;
        case 'idat' when data == null:
          data = box;
        case 'iinf' || 'iloc' || 'idat':
          throw const _MalformedIsoFile();
      }
    }
    if (infos == null) return;
    // The length of the fields ahead of the canvas, by item.
    final canvasOffsets = _derivedItems(infos);
    if (canvasOffsets.isEmpty) return;
    if (locations == null) throw const _MalformedIsoFile();
    final located = _readLocations(locations, data, canvasOffsets);
    if (located.length < canvasOffsets.length) throw const _MalformedIsoFile();
  }

  /// How far into its data each grid and overlay in [infos] holds its canvas.
  Map<int, int> _derivedItems(_IsoBox infos) {
    const gridCanvasOffset = 4;
    const overlayCanvasOffset = 10;
    final countLength = _uint(infos.start, 1, infos.end) == 0 ? 2 : 4;
    final entries = infos.start + _fullBoxHeaderLength + countLength;
    final items = <int, int>{};
    for (final entry in _boxes(entries, infos.end)) {
      final version = _uint(entry.start, 1, entry.end);
      // Entries of the first two versions name no item type.
      if (entry.type != 'infe' || version < 2) continue;
      final idLength = version == 2 ? 2 : 4;
      final id = entry.start + _fullBoxHeaderLength;
      final type = _type(id + idLength + 2, entry.end);
      if (type != 'grid' && type != 'iovl') continue;
      items[_uint(id, idLength, entry.end)] = type == 'grid'
          ? gridCanvasOffset
          : overlayCanvasOffset;
    }
    return items;
  }

  /// Reads the canvas of every item in [canvasOffsets] that [box] locates, and
  /// returns those items. [data] is the box that holds data beside it.
  Set<int> _readLocations(
    _IsoBox box,
    _IsoBox? data,
    Map<int, int> canvasOffsets,
  ) {
    final end = box.end;
    final version = _uint(box.start, 1, end);
    if (version > 2) throw const _MalformedIsoFile();
    var at = box.start + _fullBoxHeaderLength;
    int next(int length) {
      final value = _uint(at, length, end);
      at += length;
      return value;
    }

    final lengths = next(1);
    final moreLengths = next(1);
    final offsetLength = lengths >> 4;
    final lengthLength = lengths & 0xF;
    final baseLength = moreLengths >> 4;
    final indexLength = version == 0 ? 0 : moreLengths & 0xF;
    final idLength = version == 2 ? 4 : 2;
    final located = <int>{};
    // Each item takes at least 6 bytes, so the reads run out before a forged
    // count does.
    for (var left = next(idLength); left > 0; left--) {
      final item = next(idLength);
      final method = version == 0 ? 0 : next(2) & 0xF;
      next(2); // the file the data lies in
      final base = next(baseLength);
      final extents = next(2);
      final canvasOffset = canvasOffsets[item];
      if (canvasOffset == null) {
        at += extents * (indexLength + offsetLength + lengthLength);
        continue;
      }
      if (extents != 1) throw const _MalformedIsoFile();
      next(indexLength);
      final offset = base + next(offsetLength);
      next(lengthLength);
      final source = switch (method) {
        0 => _IsoBox('', 0, _view.lengthInBytes),
        1 when data != null => data,
        _ => throw const _MalformedIsoFile(),
      };
      _readCanvas(source.start + offset, canvasOffset, source.end);
      located.add(item);
    }
    return located;
  }

  void _readCanvas(int start, int canvasOffset, int end) {
    if (_uint(start, 1, end) != 0) throw const _MalformedIsoFile();
    final hasWideSides = _uint(start + 1, 1, end) & 1 != 0;
    _growBySides(start + canvasOffset, hasWideSides ? 4 : 2, end);
  }

  // MARK: - Reads

  /// Grows the size by a width and a height of [length] bytes each at
  /// [offset].
  void _growBySides(int offset, int length, int end) =>
      _grow(_uint(offset, length, end), _uint(offset + length, length, end));

  void _grow(int width, int height) {
    _width = math.max(_width, width);
    _height = math.max(_height, height);
  }

  String _type(int offset, int end) {
    _checkRoom(offset, 4, end);
    return String.fromCharCodes([
      for (var i = 0; i < 4; i++) _view.getUint8(offset + i),
    ]);
  }

  /// The number in the [length] bytes at [offset], 0 for no bytes.
  int _uint(int offset, int length, int end) {
    // More than the bytes of any file, and still exact on the web.
    const limit = 0x10000000000;
    _checkRoom(offset, length, end);
    var value = 0;
    for (var i = 0; i < length; i++) {
      value = value * 256 + _view.getUint8(offset + i);
      if (value > limit) throw const _MalformedIsoFile();
    }
    return value;
  }

  void _checkRoom(int offset, int length, int end) {
    if (offset + length > end) throw const _MalformedIsoFile();
  }
}
