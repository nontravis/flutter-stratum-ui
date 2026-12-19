@TestOn('vm')
library;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/constant_bytes_loader.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_bank_logos.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_circle_flags.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_rectangle_flags.g.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('every artwork of each set loads a picture of its set size', (
    tester,
  ) async {
    final artworks = {
      for (final artwork in [
        ...StratumCircleFlags.all,
        ...StratumRectangleFlags.all,
      ])
        artwork: const Size(24, 24),
      for (final artwork in [...StratumBankLogos.all, StratumBankLogos.none])
        artwork: const Size(24, 24),
    };

    for (final MapEntry(key: artwork, value: size) in artworks.entries) {
      final info = await tester.runAsync(
        () => vg.loadPicture(ConstantBytesLoader(artwork), null),
      );

      expect(info!.size, size, reason: artwork.name);
      info.picture.dispose();
    }
  });

  test('each flag set holds the same names', () {
    final circle = [for (final flag in StratumCircleFlags.all) flag.name];
    final rectangle = [for (final flag in StratumRectangleFlags.all) flag.name];

    expect(rectangle, circle);
    expect(circle.toSet(), hasLength(circle.length));
  });

  test('a flag keeps its name, code, and both display names', () {
    const thailand = StratumCircleFlags.thailand;

    expect(thailand.name, 'thailand');
    expect(thailand.code, 'TH');
    expect(thailand.englishName, 'Thailand');
    expect(thailand.thaiName, 'ไทย');
    expect(StratumBankLogos.kbank.code, '004');
    expect(StratumBankLogos.none.code, isNull);
  });
}
