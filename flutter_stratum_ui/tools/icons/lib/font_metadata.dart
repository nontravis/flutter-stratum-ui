/// Rewrites the metadata the icon encoder stamps into a font: the clock in
/// `head`, its own name in `name` and the CFF notice, the glyph names of
/// `post`, and every checksum.
///
/// The encoder takes no timestamp or copyright, so this runs on its output
/// and works from the OpenType spec alone; one input always gives one set of
/// bytes.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'cff_notice.dart';
import 'sfnt.dart';

/// The date every icon font carries: the fonts are committed source, so their
/// bytes depend on the glyph files and this constant alone, never the clock or
/// the environment.
final fontTimestamp = DateTime.utc(2026);

const _vendor = 'Stratum UI';
const _description = '$_vendor icon font';

final _longDateTimeEpoch = DateTime.utc(1904);

const _headTag = 'head';
const _nameTag = 'name';
const _cffTag = 'CFF ';
const _postTag = 'post';
const _postHeaderSize = 32;
const _postFormat3 = 0x00030000;
const _headCreatedOffset = 20;
const _headModifiedOffset = 28;

// OpenType name ids: copyright, manufacturer, description, vendor URL.
const _copyrightId = 0;
const _manufacturerId = 8;
const _descriptionId = 10;
const _vendorUrlId = 11;
const _macPlatform = 1;
const _nameHeaderSize = 6;
const _nameRecordSize = 12;

/// Returns [font] with its dates set to [timestamp], its copyright, vendor,
/// and description naming Stratum UI, and every checksum valid.
///
/// [font] is an OpenType font with CFF outlines, as the encoder writes it.
/// The vendor URL record is dropped, since no URL belongs to Stratum UI.
Uint8List stampFontMetadata(Uint8List font, {required DateTime timestamp}) {
  final copyright = 'Copyright $_vendor ${timestamp.toUtc().year}';
  final sfnt = SfntFont.parse(font);
  sfnt.tables
    ..[_headTag] = _stampHead(_table(sfnt, _headTag), timestamp)
    ..[_nameTag] = _stampNames(_table(sfnt, _nameTag), copyright)
    ..[_cffTag] = replaceCffNotice(_table(sfnt, _cffTag), copyright)
    ..[_postTag] = _dropGlyphNames(_table(sfnt, _postTag));
  return sfnt.toBytes();
}

Uint8List _table(SfntFont sfnt, String tag) =>
    sfnt.tables[tag] ?? (throw FormatException('The font has no $tag table.'));

/// Returns [post] as format 3: its header alone, with no glyph names, which a
/// CFF font already holds in its charset.
Uint8List _dropGlyphNames(Uint8List post) {
  if (post.length < _postHeaderSize) {
    throw FormatException('The post table of ${post.length} bytes is cut.');
  }
  return Uint8List.fromList(post.sublist(0, _postHeaderSize))
    ..buffer.asByteData().setUint32(0, _postFormat3);
}

Uint8List _stampHead(Uint8List head, DateTime timestamp) {
  if (head.length < _headModifiedOffset + 8) {
    throw FormatException('The head table of ${head.length} bytes is cut.');
  }
  final seconds = timestamp.difference(_longDateTimeEpoch).inSeconds;
  return Uint8List.fromList(head)
    ..buffer.asByteData().setInt64(_headCreatedOffset, seconds)
    ..buffer.asByteData().setInt64(_headModifiedOffset, seconds);
}

/// One `name` record with its string as stored bytes.
final class _NameRecord {
  const _NameRecord(
    this.platform,
    this.encoding,
    this.language,
    this.id,
    this.bytes,
  );

  final int platform;
  final int encoding;
  final int language;
  final int id;
  final Uint8List bytes;

  int compareTo(_NameRecord other) {
    for (final order in [
      platform.compareTo(other.platform),
      encoding.compareTo(other.encoding),
      language.compareTo(other.language),
      id.compareTo(other.id),
    ]) {
      if (order != 0) return order;
    }
    return 0;
  }
}

Uint8List _stampNames(Uint8List name, String copyright) {
  final data = ByteData.sublistView(name);
  if (data.getUint16(0) != 0) {
    throw const FormatException('Only a name table of format 0 is read.');
  }
  final replacements = {
    _copyrightId: copyright,
    _manufacturerId: _vendor,
    _descriptionId: _description,
  };
  final storage = data.getUint16(4);
  final records = <_NameRecord>[];
  for (var i = 0; i < data.getUint16(2); i++) {
    final at = _nameHeaderSize + i * _nameRecordSize;
    final platform = data.getUint16(at);
    final id = data.getUint16(at + 6);
    if (id == _vendorUrlId) continue;
    final start = storage + data.getUint16(at + 10);
    final text = replacements[id];
    records.add(
      _NameRecord(
        platform,
        data.getUint16(at + 2),
        data.getUint16(at + 4),
        id,
        text == null
            ? name.sublist(start, start + data.getUint16(at + 8))
            : _stored(text, platform),
      ),
    );
  }
  records.sort((a, b) => a.compareTo(b));

  final out = BytesBuilder(copy: false);
  final header = ByteData(_nameHeaderSize)
    ..setUint16(2, records.length)
    ..setUint16(4, _nameHeaderSize + records.length * _nameRecordSize);
  out.add(header.buffer.asUint8List());
  var offset = 0;
  for (final record in records) {
    final row = ByteData(_nameRecordSize)
      ..setUint16(0, record.platform)
      ..setUint16(2, record.encoding)
      ..setUint16(4, record.language)
      ..setUint16(6, record.id)
      ..setUint16(8, record.bytes.length)
      ..setUint16(10, offset);
    out.add(row.buffer.asUint8List());
    offset += record.bytes.length;
  }
  for (final record in records) {
    out.add(record.bytes);
  }
  return out.toBytes();
}

/// [text] as the platform stores it: ASCII on Macintosh, UTF-16BE elsewhere.
Uint8List _stored(String text, int platform) {
  if (platform == _macPlatform) return Uint8List.fromList(ascii.encode(text));
  final out = ByteData(text.length * 2);
  for (var i = 0; i < text.length; i++) {
    out.setUint16(i * 2, text.codeUnitAt(i));
  }
  return out.buffer.asUint8List();
}
