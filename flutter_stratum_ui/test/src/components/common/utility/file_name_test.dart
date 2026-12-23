import 'package:flutter_stratum_ui/src/components/common/utility/file_name.dart';
import 'package:flutter_test/flutter_test.dart';

/// The most a hostile name may cost, generous for a busy machine.
const Duration _timeLimit = Duration(seconds: 1);

void main() {
  test('a name loses its hidden and direction characters, and a line break '
      'reads as a space', () {
    final names = {
      'photo\u202Egpj.apk': 'photogpj.apk',
      'photo.jpg\r\n\r\nChecked: no virus found':
          'photo.jpg Checked: no virus found',
      'a\u2028b\u2029c\u0085d\te.txt': 'a b c d e.txt',
      '\u2060\uFEFFc\u00AD.p\u200Bd\u0000f': 'c.pdf',
      'invoice.pdf${' ' * 60}.exe': 'invoice.pdf .exe',
      'invoice.pdf${'\u2800' * 60}.exe': 'invoice.pdf.exe',
    };

    for (final MapEntry(:key, :value) in names.entries) {
      expect(cleanFileName(key), value, reason: key);
      expect(shownFileName(key), value, reason: key);
    }
  });

  test('a Thai, Arabic, or emoji name stays whole', () {
    for (final name in [
      'ใบเสร็จรับเงินค่าน้ำประปา ก.ย..pdf',
      'تقرير الربع الأول.docx',
      'می\u200Cخواهم.txt',
      '👩\u200D👩\u200D👧 ❤\uFE0F.png',
    ]) {
      expect(shownFileName(name), name);
    }
  });

  test('a name with nothing to see is empty', () {
    for (final name in ['', '   ', '\u202E\u200B', '\u200D\uFE0F', '\n']) {
      expect(shownFileName(name), isEmpty);
    }
  });

  test('a long name is shown short with its start and its extension, and no '
      'character is split', () {
    final shown = shownFileName('start${'👍' * 300}end.exe');

    expect(shown.length, lessThanOrEqualTo(255));
    expect(shown, startsWith('start👍'));
    expect(shown, endsWith('👍end.exe'));
    expect(shown, contains('👍…👍'));
    // The longest name most file systems hold.
    final longest = '${'a' * 251}.txt';
    expect(shownFileName(longest), longest);
  });

  test('one letter under thousands of marks is shown short', () {
    final shown = shownFileName('a${'\u0301' * 50000}.exe');

    expect(shown.length, lessThanOrEqualTo(255));
    expect(shown, endsWith('.exe'));
  });

  test('a cut never leaves half of a character', () {
    // The 1,024th unit from the end is the second half of an emoji.
    final cleaned = cleanFileName('👍${'a' * 1023}');

    expect(cleaned, 'a' * 1023);
  });

  test('a hostile name costs a small fixed time', () {
    for (final name in [
      '${'.' * 100000}a',
      '${' ' * 100000}a',
      '${'.\u202E ' * 100000}a',
    ]) {
      final watch = Stopwatch()..start();
      shownFileName(name);
      expect(watch.elapsed, lessThan(_timeLimit));
    }
  });
}
