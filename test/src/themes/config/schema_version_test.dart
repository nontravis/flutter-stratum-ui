import 'package:flutter_stratum_ui/src/themes/config/schema_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumSchemaVersion.tryParse', () {
    test('reads stratum-theme/v<major>.<minor>.<patch>', () {
      expect(
        StratumSchemaVersion.tryParse('stratum-theme/v2.10.0'),
        StratumSchemaVersion.current,
      );
      expect(
        StratumSchemaVersion.tryParse('stratum-theme/v2.0.7'),
        const StratumSchemaVersion(2, 0, 7),
      );
    });

    test('gives null for any other form', () {
      for (final value in [
        'stratum-theme/1.0.0',
        'stratum-theme/v2.0',
        'stratum/v1.0.0',
      ]) {
        expect(StratumSchemaVersion.tryParse(value), isNull, reason: value);
      }
    });
  });

  group('StratumSchemaVersion.isSupported', () {
    test('every v1 version is unsupported', () {
      expect(const StratumSchemaVersion(1, 0, 0).isSupported, isFalse);
      expect(const StratumSchemaVersion(1, 5, 0).isSupported, isFalse);
      expect(const StratumSchemaVersion(1, 5, 9).isSupported, isFalse);
      expect(const StratumSchemaVersion(2, 0, 7).isSupported, isTrue);
      expect(StratumSchemaVersion.current.isSupported, isTrue);
      expect(const StratumSchemaVersion(2, 2, 3).isSupported, isTrue);
      expect(const StratumSchemaVersion(2, 11, 0).isSupported, isFalse);
      expect(const StratumSchemaVersion(3, 0, 0).isSupported, isFalse);
    });
  });

  test('the current version is stratum-theme/v2.10.0', () {
    expect('${StratumSchemaVersion.current}', 'stratum-theme/v2.10.0');
  });

  test('a v2.10.x file is supported and a v2.11.0 file is not', () {
    expect(
      StratumSchemaVersion.tryParse('stratum-theme/v2.10.3')!.isSupported,
      isTrue,
    );
    expect(
      StratumSchemaVersion.tryParse('stratum-theme/v2.11.0')!.isSupported,
      isFalse,
    );
  });
}
