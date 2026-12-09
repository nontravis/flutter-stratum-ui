import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the caps default to 20 MB and 200 entries', () {
    final theme = StratumRemoteTheme(
      id: 'brand',
      bytes: Uint8List(0),
      checksum: 'sha256:x',
    );

    expect(theme.maxBytes, 20 * 1024 * 1024);
    expect(theme.maxEntries, 200);
  });

  test('the app raises the caps for one theme', () {
    final theme = StratumRemoteTheme(
      id: 'brand',
      bytes: Uint8List(0),
      checksum: 'sha256:x',
      maxBytes: 64 * 1024 * 1024,
      maxEntries: 500,
    );

    expect(theme.maxBytes, 64 * 1024 * 1024);
    expect(theme.maxEntries, 500);
  });

  test('the exception names its code and id', () {
    const error = StratumRemoteThemeException(
      code: StratumRemoteThemeErrorCode.missingEntry,
      id: 'brand',
      message: 'gone',
      path: 'fonts/a.ttf',
    );

    expect(error.path, 'fonts/a.ttf');
    expect(
      error.toString(),
      'StratumRemoteThemeException(missing_entry) "brand": gone',
    );
  });

  test('toString escapes the id, so a control character never '
      'reaches a log or crash sink raw', () {
    const error = StratumRemoteThemeException(
      code: StratumRemoteThemeErrorCode.invalidId,
      id: 'bra\u0007nd',
      message: 'gone',
    );

    expect(error.toString(), contains(r'bra\u0007nd'));
    expect(error.toString(), isNot(contains('\u0007')));
  });

  test('theme_format wraps the theme format report', () {
    const report = StratumThemeFormatException([]);
    const error = StratumRemoteThemeException(
      code: StratumRemoteThemeErrorCode.themeFormat,
      id: 'brand',
      message: 'the theme file has problems',
      formatException: report,
    );

    expect(error.formatException, same(report));
  });

  group('StratumRemoteTheme as a freezed value', () {
    // A new Uint8List per call, so equal themes never share their bytes.
    StratumRemoteTheme theme(int last) => StratumRemoteTheme(
      id: 'brand',
      bytes: Uint8List.fromList([1, 2, last]),
      checksum: 'sha256:${'0' * 64}',
    );

    test('bytes compare by content', () {
      expect(theme(3), theme(3));
      expect(theme(3).hashCode, theme(3).hashCode);
      expect(theme(3), isNot(theme(4)));
    });

    test('copyWith changes one field and keeps the bytes', () {
      final copy = theme(3).copyWith(maxEntries: 10);

      expect(copy.maxEntries, 10);
      expect(copy.maxBytes, StratumRemoteTheme.defaultMaxBytes);
      expect(copy.bytes, [1, 2, 3]);
    });

    test('toString prints the id and the byte count, never a byte', () {
      expect(theme(3).toString(), 'StratumRemoteTheme(brand, 3 bytes)');
    });
  });
}
