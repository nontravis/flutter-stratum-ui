import 'dart:math' as math;
import 'dart:typed_data';

/// What the header of an encoded picture says.
sealed class PictureHeader {
  const new();
}

/// A header that declares a picture of [width] by [height] pixels.
final class PictureSize extends PictureHeader {
  /// Creates a declared size.
  const new(this.width, this.height, {this.framePixels = 0});

  /// The declared width in pixels.
  final int width;

  /// The declared height in pixels.
  final int height;

  /// The pixels of every frame together, where the engine keeps them all; 0
  /// for a still picture and for a format it keeps one frame of.
  final int framePixels;

  /// The most pixels the decoded picture takes at once.
  int get decodedPixels => math.max(width * height, framePixels);
}

/// An AVIF still that declares [size], or a HEIC still that names the AVIF
/// brand.
///
/// Apart from a [PictureSize], since few places can draw one: only a size over
/// the budget settles it, and a caller that shows no AVIF refuses the rest.
final class PictureAvif extends PictureHeader {
  /// Creates the verdict on an AVIF of [size].
  const new(this.size);

  /// The declared size.
  final PictureSize size;
}

/// Bytes of a format this reader does not know.
final class PictureUnknown extends PictureHeader {
  /// Creates the unknown verdict.
  const new();
}

/// A picture the reader reads and refuses for what it declares besides its
/// size.
final class PictureRejected extends PictureHeader {
  /// Creates the refused verdict.
  const new();
}

/// Bytes of a known format whose header is cut short or malformed.
final class PictureUnreadable extends PictureHeader {
  /// Creates the unreadable verdict.
  const new();
}

/// Whether a picture of [header] decodes over the budget, is refused for what
/// else it declares, or cannot be read, so the guard refuses it. An unknown
/// format, or an AVIF within the budget, is not refused here; the guard itself
/// refuses both for held bytes.
bool isRefusedHeader(PictureHeader header) => switch (header) {
  // A side over the budget alone settles it before the product can overflow.
  PictureSize(:final width, :final height) =>
    width > kMaxDecodedPicturePixels ||
        height > kMaxDecodedPicturePixels ||
        width * height > kMaxDecodedPicturePixels,
  PictureAvif(:final size) => isRefusedHeader(size),
  PictureRejected() || PictureUnreadable() => true,
  PictureUnknown() => false,
};

/// Whether the header of [bytes] declares a picture the decode budget allows:
/// false for an AVIF and for an unknown format too.
bool isDecodablePicture(Uint8List bytes) {
  final header = readPictureHeader(bytes);
  return header is PictureSize && !isRefusedHeader(header);
}

/// Whether [bytes] are an ISO base media file, the container of HEIF and AVIF.
bool isIsoMediaFile(Uint8List bytes) => _startsWith(bytes, _isoFileType, 4);

/// Reads the pixel size [bytes] declare, without decoding any pixel.
///
/// Reads PNG (APNG too), JPEG, GIF, WebP (lossy, lossless, and extended), BMP,
/// and HEIF; an AVIF gives [PictureAvif], and any other format
/// [PictureUnknown]. Every read is bounds-checked: bytes that run out,
/// or a length field that does not fit, give [PictureUnreadable], as
/// do a HEIF file of any but the plain still layout. An AVIF of any other
/// layout, an image sequence among them, is unknown. An animated PNG with a
/// frame outside its canvas, or whose frames together pass
/// [kMaxDecodedPicturePixels], gives [PictureRejected]. Never throws.
PictureHeader readPictureHeader(Uint8List bytes) {
  final view = ByteData.sublistView(bytes);
  if (isIsoMediaFile(bytes)) return _readHeif(view);
  if (_startsWith(bytes, _pngSignature)) return _readPng(view);
  if (_startsWith(bytes, _jpegSignature)) return _readJpeg(view);
  if (_startsWith(bytes, _gifSignature)) return _readGif(view);
  if (_isWebP(bytes)) return _readWebP(view);
  if (_startsWith(bytes, _bmpSignature)) return _readBmp(view);
  return const PictureUnknown();
}

/// The most bytes a picture may decode to: width x height x 4.
const int kMaxDecodedPictureBytes = 256 * 1024 * 1024;

const int _bytesPerPixel = 4;

/// The most pixels a picture may hold: [kMaxDecodedPictureBytes] as RGBA.
const int kMaxDecodedPicturePixels = kMaxDecodedPictureBytes ~/ _bytesPerPixel;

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
PictureHeader _sizeOf(int width, int height, {int framePixels = 0}) =>
    width > 0 && height > 0
    ? PictureSize(width, height, framePixels: framePixels)
    : const PictureUnreadable();

PictureHeader _readPng(ByteData view) {
  // Signature, chunk length, 'IHDR', then width and height.
  const needed = 24;
  if (view.lengthInBytes < needed) return const PictureUnreadable();
  final isHeaderChunk = view.getUint32(12) == 0x49484452; // 'IHDR'
  if (!isHeaderChunk) return const PictureUnreadable();
  final width = view.getUint32(16);
  final height = view.getUint32(20);
  return _walkPngFrames(view, width, height);
}

/// Walks the animation frames of a PNG of a [width] by [height] canvas: its
/// size when the walk finds nothing against them, [PictureRejected] for a frame
/// outside the canvas or for the one whose pixels take the frames together past
/// [kMaxDecodedPicturePixels], and [PictureUnreadable] for a chunk that runs
/// past the bytes or a frame chunk cut short.
///
/// The engine sizes each frame's pixels from that frame's own region, takes
/// them before it checks the region, keeps those of every frame while the codec
/// lives, and takes a frame that comes before the animation chunk too. Chunks
/// are skipped by their length, and a still picture is walked no further than
/// its data.
PictureHeader _walkPngFrames(ByteData view, int width, int height) {
  const imageData = 0x49444154; // IDAT
  const animation = 0x6163544C; // acTL
  const frameControl = 0x6663544C; // fcTL
  const end = 0x49454E44; // IEND
  const frameControlLength = 26;
  // The length and type before a chunk's data, and the checksum after it.
  const overhead = 12;
  // The signature and the header chunk.
  var offset = 8 + overhead + 13;
  var isAnimated = false;
  var hasImage = false;
  var framePixels = 0;
  while (offset + 8 <= view.lengthInBytes) {
    final length = view.getUint32(offset);
    final type = view.getUint32(offset + 4);
    if (type == imageData && !isAnimated) break;
    if (type == end && hasImage) break;
    if (length > view.lengthInBytes - offset - overhead) {
      return const PictureUnreadable();
    }
    if (type == animation) isAnimated = true;
    if (type == imageData) hasImage = true;
    if (type == frameControl) {
      if (length < frameControlLength) return const PictureUnreadable();
      // A sequence number, then the frame's size and its place.
      final data = offset + 8;
      final frameWidth = view.getUint32(data + 4);
      final frameHeight = view.getUint32(data + 8);
      final isOutside =
          view.getUint32(data + 12) + frameWidth > width ||
          view.getUint32(data + 16) + frameHeight > height;
      // A side over the budget alone settles it before the product can
      // overflow.
      if (isOutside ||
          frameWidth > kMaxDecodedPicturePixels ||
          frameHeight > kMaxDecodedPicturePixels ||
          frameWidth * frameHeight > kMaxDecodedPicturePixels - framePixels) {
        return const PictureRejected();
      }
      framePixels += frameWidth * frameHeight;
      hasImage = true;
    }
    offset += overhead + length;
  }
  return _sizeOf(width, height, framePixels: framePixels);
}

PictureHeader _readGif(ByteData view) {
  const screenEnd = 13;
  final length = view.lengthInBytes;
  if (length < screenEnd) return const PictureUnreadable();
  final packed = view.getUint8(10);
  final hasColorTable = packed & 0x80 != 0;
  var offset = screenEnd + (hasColorTable ? 3 * (1 << ((packed & 7) + 1)) : 0);
  // Each step moves forward, so the walk ends.
  while (offset < length) {
    switch (view.getUint8(offset)) {
      case 0x21:
        final next = _skipGifExtension(view, offset);
        if (next == null) return const PictureUnreadable();
        offset = next;
      case 0x2C: // image descriptor: left, top, width, height
        if (offset + 10 > length) return const PictureUnreadable();
        final left = view.getUint16(offset + 1, Endian.little);
        final top = view.getUint16(offset + 3, Endian.little);
        final width = view.getUint16(offset + 5, Endian.little);
        final height = view.getUint16(offset + 7, Endian.little);
        return _sizeOf(
          math.max(view.getUint16(6, Endian.little), left + width),
          math.max(view.getUint16(8, Endian.little), top + height),
        );
      default: // a trailer, or bytes that are no block
        return const PictureUnreadable();
    }
  }
  return const PictureUnreadable();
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

PictureHeader _readBmp(ByteData view) {
  const coreHeaderSize = 12;
  if (view.lengthInBytes < 18) return const PictureUnreadable();
  final headerSize = view.getUint32(14, Endian.little);
  if (headerSize == coreHeaderSize) {
    if (view.lengthInBytes < 22) return const PictureUnreadable();
    return _sizeOf(
      view.getUint16(18, Endian.little),
      view.getUint16(20, Endian.little),
    );
  }
  if (view.lengthInBytes < 26) return const PictureUnreadable();
  final width = view.getInt32(18, Endian.little);
  final height = view.getInt32(22, Endian.little);
  // A negative height marks a top-down bitmap.
  return _sizeOf(width, height.abs());
}

PictureHeader _readWebP(ByteData view) {
  if (view.lengthInBytes < 16) return const PictureUnreadable();
  final format = view.getUint32(12);
  switch (format) {
    case 0x56503820: // 'VP8 '
      if (view.lengthInBytes < 30) return const PictureUnreadable();
      final hasStartCode =
          view.getUint8(23) == 0x9D &&
          view.getUint8(24) == 0x01 &&
          view.getUint8(25) == 0x2A;
      if (!hasStartCode) return const PictureUnreadable();
      return _sizeOf(
        view.getUint16(26, Endian.little) & 0x3FFF,
        view.getUint16(28, Endian.little) & 0x3FFF,
      );
    case 0x5650384C: // 'VP8L'
      if (view.lengthInBytes < 25 || view.getUint8(20) != 0x2F) {
        return const PictureUnreadable();
      }
      final bits = view.getUint32(21, Endian.little);
      return _sizeOf((bits & 0x3FFF) + 1, ((bits >> 14) & 0x3FFF) + 1);
    case 0x56503858: // 'VP8X'
      if (view.lengthInBytes < 30) return const PictureUnreadable();
      return _sizeOf(_uint24(view, 24) + 1, _uint24(view, 27) + 1);
  }
  return const PictureUnreadable();
}

int _uint24(ByteData view, int offset) =>
    view.getUint8(offset) |
    (view.getUint8(offset + 1) << 8) |
    (view.getUint8(offset + 2) << 16);

/// Finds the first frame header the way a decoder does: skips bytes that
/// are no marker, runs of `FF`, and stuffed `FF 00` pairs, then reads a
/// marker and jumps over its segment.
PictureHeader _readJpeg(ByteData view) {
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
    if (offset >= length) return const PictureUnreadable();
    final marker = view.getUint8(offset++);
    final isStandalone =
        marker == 0x00 || marker == 0x01 || (marker >= 0xD0 && marker <= 0xD8);
    if (isStandalone) continue;
    // End of image, or start of the scan, before any frame header.
    if (marker == 0xD9 || marker == 0xDA) {
      return const PictureUnreadable();
    }
    if (offset + 2 > length) return const PictureUnreadable();
    final segmentLength = view.getUint16(offset);
    if (segmentLength < 2) return const PictureUnreadable();
    final isFrameHeader =
        marker >= 0xC0 &&
        marker <= 0xCF &&
        marker != 0xC4 &&
        marker != 0xC8 &&
        marker != 0xCC;
    if (isFrameHeader) {
      // Length, precision, height, width.
      if (segmentLength < 8 || offset + 7 > length) {
        return const PictureUnreadable();
      }
      return _sizeOf(view.getUint16(offset + 5), view.getUint16(offset + 3));
    }
    offset += segmentLength;
  }
}

PictureHeader _readHeif(ByteData view) {
  final reader = _HeifReader(view);
  PictureHeader header;
  try {
    header = reader.read();
  } on _RefusedHeif {
    header = const PictureUnreadable();
  }
  if (!reader.isAvif) return header;
  return header is PictureSize ? PictureAvif(header) : const PictureUnknown();
}

// The names of brands, boxes, and items, as the number their 4 letters make.
const _heic = 0x68656963;
const _heix = 0x68656978;
const _heim = 0x6865696D;
const _heis = 0x68656973;
const _hevc = 0x68657663;
const _hevx = 0x68657678;
const _mif1 = 0x6D696631;
const _msf1 = 0x6D736631;
const _avif = 0x61766966;
const _avis = 0x61766973;

const _meta = 0x6D657461;
const _mdat = 0x6D646174;
const _free = 0x66726565;
const _skip = 0x736B6970;
const _uuid = 0x75756964;
const _mpvd = 0x6D707664; // the motion clip of a Samsung photo
const _sefd = 0x73656664; // the trailer of a Samsung photo

const _hdlr = 0x68646C72;
const _pitm = 0x7069746D;
const _iinf = 0x69696E66;
const _infe = 0x696E6665;
const _iloc = 0x696C6F63;
const _iref = 0x69726566;
const _idat = 0x69646174;
const _grpl = 0x6772706C;
const _dinf = 0x64696E66;
const _dref = 0x64726566;
const _iprp = 0x69707270;
const _ipco = 0x6970636F;
const _ipma = 0x69706D61;
const _ispe = 0x69737065;
const _iscl = 0x6973636C;

const _hvc1 = 0x68766331;
const _av01 = 0x61763031;
const _grid = 0x67726964;
const _iovl = 0x696F766C;
const _iden = 0x6964656E;
const _tmap = 0x746D6170;
const _exif = 0x45786966;
const _mime = 0x6D696D65;
const _uri = 0x75726920;

/// A file outside the one layout [_HeifReader] reads.
class _RefusedHeif implements Exception {
  const new();
}

/// Where the body of a box lies.
class _BoxBody {
  const new(this.start, this.end);

  final int start;
  final int end;
}

/// Reads the size of a HEIF or AVIF still from its boxes.
///
/// Decoders walk a file each in their own way, so this reads the one plain
/// layout that phones and encoders write and refuses every other box, rather
/// than guess where some decoder finds a size. No box it leaves unread is one
/// that Android's extractor opens for boxes. The size is the largest width and
/// height over the size boxes and the grid and overlay canvases.
///
/// Limit: the size coded in the codec settings (`hvcC`, `av1C`) and picture
/// data is not read, so one larger than its size box passes as the smaller.
class _HeifReader {
  new(this._view);

  final ByteData _view;

  /// Whether a brand or a picture read so far is of AVIF.
  bool isAvif = false;

  int _width = 0;
  int _height = 0;

  int _boxCount = 0;

  // The box [_openBox] opened last.
  int _type = 0;
  int _bodyStart = 0;
  int _boxEnd = 0;

  /// Far over the few hundred boxes of a 48 megapixel photo in tiles.
  static const _maxBoxes = 16384;

  static const _boxHeaderLength = 8;
  static const _longBoxHeaderLength = 16;
  static const _versionLength = 4;

  PictureHeader read() {
    final length = _view.lengthInBytes;
    _openBox(0, length, isTopLevel: true);
    if (!_isPicture(_bodyStart, _boxEnd)) return const PictureUnknown();
    _BoxBody? meta;
    // Too few bytes for a box header end the file.
    for (var at = _boxEnd; length - at >= _boxHeaderLength; at = _boxEnd) {
      _openBox(at, length, isTopLevel: true);
      switch (_type) {
        case _meta when meta == null:
          meta = _BoxBody(_bodyStart, _boxEnd);
        case _mdat || _free || _skip || _uuid || _mpvd || _sefd:
          break;
        default:
          throw const _RefusedHeif();
      }
    }
    if (meta == null) throw const _RefusedHeif();
    return _readMeta(meta);
  }

  /// Whether the brands from [start] to [end] name a HEIF or AVIF picture.
  bool _isPicture(int start, int end) {
    const minorVersionOffset = 4;
    // Writers list about 10 brands of 4 bytes.
    const maxLength = 4096;
    if (end - start > maxLength) throw const _RefusedHeif();
    var isPicture = false;
    for (var at = start; at + 4 <= end; at += 4) {
      if (at == start + minorVersionOffset) continue;
      switch (_view.getUint32(at)) {
        case _avif || _avis:
          isPicture = isAvif = true;
        case _heic || _heix || _heim || _heis || _hevc || _hevx:
        case _mif1 || _msf1:
          isPicture = true;
      }
    }
    return isPicture;
  }

  // MARK: - Boxes

  /// Reads the header of the box at [offset], which must fit before [end].
  void _openBox(int offset, int end, {bool isTopLevel = false}) {
    if (++_boxCount > _maxBoxes) throw const _RefusedHeif();
    _checkRoom(offset, _boxHeaderLength, end);
    final declared = _view.getUint32(offset);
    var length = declared;
    var headerLength = _boxHeaderLength;
    if (declared == 0 && isTopLevel) {
      length = end - offset;
    } else if (declared == 1) {
      headerLength = _longBoxHeaderLength;
      length = _uint(offset + _boxHeaderLength, 8, end);
    }
    if (length < headerLength || length > end - offset) {
      throw const _RefusedHeif();
    }
    _type = _view.getUint32(offset + 4);
    _bodyStart = offset + headerLength;
    _boxEnd = offset + length;
  }

  PictureHeader _readMeta(_BoxBody meta) {
    // Decoders disagree on whether one with flags holds plain boxes.
    if (_uint(meta.start, _versionLength, meta.end) != 0) {
      throw const _RefusedHeif();
    }
    _BoxBody? infos;
    _BoxBody? locations;
    _BoxBody? data;
    final seen = <int>{};
    var at = meta.start + _versionLength;
    while (at < meta.end) {
      _openBox(at, meta.end);
      at = _boxEnd;
      if (!seen.add(_type)) throw const _RefusedHeif();
      final body = _BoxBody(_bodyStart, _boxEnd);
      switch (_type) {
        case _hdlr || _pitm:
          break;
        case _iinf:
          infos = body;
        case _iloc:
          locations = body;
        case _idat:
          data = body;
        case _iref:
          _checkBoxes(body.start + _versionLength, body.end);
        case _grpl:
          _checkBoxes(body.start, body.end);
        case _dinf:
          _checkBoxes(body.start, body.end, only: _dref);
        case _iprp:
          _readProperties(body);
        default:
          throw const _RefusedHeif();
      }
    }
    if (infos != null) _readCanvases(_readItems(infos), locations, data);
    return _sizeOf(_width, _height);
  }

  /// Refuses boxes that do not fill [start] to [end] exactly, and with [only]
  /// any of another type.
  void _checkBoxes(int start, int end, {int? only}) {
    for (var at = start; at < end; at = _boxEnd) {
      _openBox(at, end);
      if (only != null && _type != only) throw const _RefusedHeif();
    }
  }

  void _readProperties(_BoxBody properties) {
    var hasContainer = false;
    var at = properties.start;
    while (at < properties.end) {
      _openBox(at, properties.end);
      at = _boxEnd;
      switch (_type) {
        case _ipco when !hasContainer:
          hasContainer = true;
          _readSizes(_bodyStart, _boxEnd);
        case _ipma:
          break;
        default:
          throw const _RefusedHeif();
      }
    }
  }

  void _readSizes(int start, int end) {
    for (var at = start; at < end; at = _boxEnd) {
      _openBox(at, end);
      switch (_type) {
        case _ispe:
          _growBySides(_bodyStart + _versionLength, 4, _boxEnd);
        case _iscl:
          // Scales a picture, maybe past its size box.
          throw const _RefusedHeif();
      }
    }
  }

  // MARK: - Items

  /// How far into its data each grid and overlay in [infos] holds its canvas,
  /// by item.
  ///
  /// Refuses an item of a type that may hold a size this reader does not know.
  Map<int, int> _readItems(_BoxBody infos) {
    const gridCanvasOffset = 4;
    const overlayCanvasOffset = 10;
    final end = infos.end;
    final countLength = _uint(infos.start, 1, end) == 0 ? 2 : 4;
    final canvasOffsets = <int, int>{};
    var hasAv1 = false;
    for (
      var at = infos.start + _versionLength + countLength;
      at < end;
      at = _boxEnd
    ) {
      _openBox(at, end);
      if (_type != _infe) throw const _RefusedHeif();
      final idLength = switch (_uint(_bodyStart, 1, _boxEnd)) {
        2 => 2,
        3 => 4,
        // The first two versions name no item type.
        _ => throw const _RefusedHeif(),
      };
      final idStart = _bodyStart + _versionLength;
      final id = _uint(idStart, idLength, _boxEnd);
      switch (_uint(idStart + idLength + 2, 4, _boxEnd)) {
        case _hvc1 || _iden || _tmap || _exif || _mime || _uri:
          break;
        case _av01:
          hasAv1 = true;
        // One item of two types would hold its canvas at either offset.
        case _grid when !canvasOffsets.containsKey(id):
          canvasOffsets[id] = gridCanvasOffset;
        case _iovl when !canvasOffsets.containsKey(id):
          canvasOffsets[id] = overlayCanvasOffset;
        default:
          throw const _RefusedHeif();
      }
    }
    // Last, so a HEIC whose list cannot be read stays unreadable.
    if (hasAv1) isAvif = true;
    return canvasOffsets;
  }

  /// Reads the canvas of every item in [canvasOffsets]: its data declares it
  /// apart from its size box, and a decoder may allocate by either.
  void _readCanvases(
    Map<int, int> canvasOffsets,
    _BoxBody? locations,
    _BoxBody? data,
  ) {
    if (canvasOffsets.isEmpty) return;
    if (locations == null) throw const _RefusedHeif();
    final located = _readLocations(locations, data, canvasOffsets);
    if (located.length < canvasOffsets.length) throw const _RefusedHeif();
  }

  /// Reads the canvas of every item in [canvasOffsets] that [box] locates, and
  /// returns those items. [data] is the box that holds data beside it.
  Set<int> _readLocations(
    _BoxBody box,
    _BoxBody? data,
    Map<int, int> canvasOffsets,
  ) {
    final end = box.end;
    final version = _uint(box.start, 1, end);
    if (version > 2) throw const _RefusedHeif();
    var at = box.start + _versionLength;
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
    final count = next(idLength);
    // Each item has a box of its own in the item list.
    if (count > _maxBoxes) throw const _RefusedHeif();
    for (var left = count; left > 0; left--) {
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
      if (extents != 1) throw const _RefusedHeif();
      next(indexLength);
      final offset = base + next(offsetLength);
      next(lengthLength);
      final source = switch (method) {
        0 => _BoxBody(0, _view.lengthInBytes),
        1 when data != null => data,
        _ => throw const _RefusedHeif(),
      };
      _readCanvas(source.start + offset, canvasOffset, source.end);
      located.add(item);
    }
    return located;
  }

  void _readCanvas(int start, int canvasOffset, int end) {
    if (_uint(start, 1, end) != 0) throw const _RefusedHeif();
    final hasWideSides = _uint(start + 1, 1, end) & 1 != 0;
    _growBySides(start + canvasOffset, hasWideSides ? 4 : 2, end);
  }

  // MARK: - Reads

  /// Grows the size by a width and a height of [length] bytes each at
  /// [offset].
  void _growBySides(int offset, int length, int end) {
    _width = math.max(_width, _uint(offset, length, end));
    _height = math.max(_height, _uint(offset + length, length, end));
  }

  /// The number in the [length] bytes at [offset], 0 for no bytes.
  int _uint(int offset, int length, int end) {
    // More than the bytes of any file, and still exact on the web.
    const limit = 0x10000000000;
    _checkRoom(offset, length, end);
    var value = 0;
    for (var i = 0; i < length; i++) {
      value = value * 256 + _view.getUint8(offset + i);
      if (value > limit) throw const _RefusedHeif();
    }
    return value;
  }

  void _checkRoom(int offset, int length, int end) {
    if (offset + length > end) throw const _RefusedHeif();
  }
}
