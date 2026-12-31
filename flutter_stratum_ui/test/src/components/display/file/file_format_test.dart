import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every extension that has a mark, with the kind its format belongs to.
const _marks = <String, StratumFileKind>{
  'jpg': StratumFileKind.bitmap,
  'png': StratumFileKind.bitmap,
  'webp': StratumFileKind.bitmap,
  'tiff': StratumFileKind.bitmap,
  'heic': StratumFileKind.bitmap,
  'svg': StratumFileKind.vector,
  'eps': StratumFileKind.vector,
  'avi': StratumFileKind.video,
  'mp4': StratumFileKind.video,
  'mov': StratumFileKind.video,
  'mkv': StratumFileKind.video,
  'mp3': StratumFileKind.music,
  'wav': StratumFileKind.music,
  'm4a': StratumFileKind.music,
  'aiff': StratumFileKind.music,
  'pdf': StratumFileKind.docs,
  'docx': StratumFileKind.docs,
  'pptx': StratumFileKind.docs,
  'txt': StratumFileKind.docs,
  'xlsx': StratumFileKind.spreadsheet,
  'csv': StratumFileKind.spreadsheet,
  'html': StratumFileKind.code,
  'css': StratumFileKind.code,
  'js': StratumFileKind.code,
  'json': StratumFileKind.code,
  'rar': StratumFileKind.other,
  'zip': StratumFileKind.other,
};

/// The hue of every format's mark, grouped by hue.
const _hues = <ColorEnum, List<String>>{
  ColorEnum.amber: ['jpg', 'png', 'webp', 'tiff', 'heic', 'svg', 'eps'],
  ColorEnum.blue: ['avi', 'mp4', 'mov', 'mkv', 'docx'],
  ColorEnum.violet: ['mp3', 'wav', 'm4a', 'aiff'],
  ColorEnum.red: ['pdf', 'pptx'],
  ColorEnum.gray: ['txt', 'rar', 'zip'],
  ColorEnum.green: ['xlsx', 'csv'],
  ColorEnum.teal: ['html', 'css', 'js', 'json'],
};

/// [text] with its letters alternately upper and lower case.
String _mixedCase(String text) {
  final letters = text.split('');
  return [
    for (final (index, letter) in letters.indexed)
      if (index.isEven) letter.toUpperCase() else letter.toLowerCase(),
  ].join();
}

void main() {
  test('extension maps to its format', () {
    for (final extension in _marks.keys) {
      for (final name in [
        'report.$extension',
        'REPORT.${extension.toUpperCase()}',
        'archive.v2.${_mixedCase(extension)}',
        '.$extension',
      ]) {
        expect(fileFormatOf(name)?.name, extension, reason: name);
      }
    }
    expect(FileFormat.values, hasLength(_marks.length));
  });

  test('hidden characters do not change the ending that is read', () {
    expect(fileFormatOf('report.p\u202Edf'), FileFormat.pdf);
    expect(fileFormatOf('invoice_\u202Efdp.exe'), isNull);
  });

  test('each format belongs to its kind', () {
    for (final entry in _marks.entries) {
      expect(
        fileFormatOf('a.${entry.key}')?.kind,
        entry.value,
        reason: entry.key,
      );
    }
  });

  test('each format takes its own hue', () {
    for (final entry in _hues.entries) {
      for (final extension in entry.value) {
        expect(fileFormatOf('a.$extension')?.hue, entry.key, reason: extension);
      }
    }
    expect(_hues.values.expand((names) => names), hasLength(_marks.length));
  });

  test('unknown extension maps to none', () {
    for (final name in [
      '',
      'readme',
      'jpg',
      'photo.',
      '.',
      'photo.xyz',
      'photo.jpg.bak',
      'photo jpg',
    ]) {
      expect(fileFormatOf(name), isNull, reason: '"$name"');
    }
  });

  test('bare extension maps to its format without a dot', () {
    for (final extension in _marks.keys) {
      for (final bare in [extension, extension.toUpperCase()]) {
        expect(fileFormatOfExtension(bare)?.name, extension, reason: bare);
      }
    }
  });

  test('bare extension reads no name, no dot, and no unknown extension', () {
    for (final extension in ['', 'readme', 'xyz', '.pdf', 'a.pdf', 'pdf ']) {
      expect(fileFormatOfExtension(extension), isNull, reason: '"$extension"');
    }
    expect(fileFormatOf('pdf'), isNull);
  });
  test('a file icon draws accent as outline and keeps the other styles', () {
    expect(fileIconStyleOf(StratumFileStyle.accent), StratumFileStyle.outline);
    expect(fileIconStyleOf(StratumFileStyle.shaded), StratumFileStyle.shaded);
    expect(fileIconStyleOf(StratumFileStyle.outline), StratumFileStyle.outline);
  });
}
