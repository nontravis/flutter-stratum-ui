@TestOn('vm')
library;

import 'package:flutter_stratum_ui/src/components/display/icon_logo/constant_bytes_loader.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_circle_flags.g.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one artwork gives equal cache keys and two artworks unequal keys', () {
    const first = ConstantBytesLoader(StratumCircleFlags.thailand);
    const again = ConstantBytesLoader(StratumCircleFlags.thailand);
    const other = ConstantBytesLoader(StratumCircleFlags.japan);

    expect(first.cacheKey(null), again.cacheKey(null));
    expect(first.cacheKey(null).hashCode, again.cacheKey(null).hashCode);
    expect(first.cacheKey(null), isNot(other.cacheKey(null)));
  });

  test(
    'loadBytes decodes once and returns the identical ByteData twice',
    () async {
      const loader = ConstantBytesLoader(StratumCircleFlags.thailand);

      final first = await loader.loadBytes(null);
      final second = await const ConstantBytesLoader(
        StratumCircleFlags.thailand,
      ).loadBytes(null);

      expect(first.lengthInBytes, greaterThan(0));
      expect(identical(first, second), isTrue);
    },
  );
}
