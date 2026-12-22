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
/// Reads PNG (APNG too), JPEG, GIF, WebP (lossy, lossless, and extended), and
/// BMP. Every read is bounds-checked: bytes that run out, or a JPEG segment
/// shorter than its own length field, give [MediaViewerImageUnreadable]; any
/// other magic gives [MediaViewerImageUnknown]. Never throws.
MediaViewerImageHeader readMediaViewerImageHeader(Uint8List bytes) {
  final view = ByteData.sublistView(bytes);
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
