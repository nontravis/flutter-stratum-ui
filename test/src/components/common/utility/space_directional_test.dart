import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

void main() {
  group('SpaceDirectional', () {
    test(
      'every Figma spacing step builds its seven directional inset kinds',
      () {
        final insetAll = <int, EdgeInsetsGeometry>{
          0: SpaceDirectional.insetZero,
          2: SpaceDirectional.insetAll2,
          4: SpaceDirectional.insetAll4,
          6: SpaceDirectional.insetAll6,
          8: SpaceDirectional.insetAll8,
          10: SpaceDirectional.insetAll10,
          12: SpaceDirectional.insetAll12,
          16: SpaceDirectional.insetAll16,
          20: SpaceDirectional.insetAll20,
          24: SpaceDirectional.insetAll24,
          28: SpaceDirectional.insetAll28,
          32: SpaceDirectional.insetAll32,
          40: SpaceDirectional.insetAll40,
          48: SpaceDirectional.insetAll48,
          56: SpaceDirectional.insetAll56,
          64: SpaceDirectional.insetAll64,
          80: SpaceDirectional.insetAll80,
          96: SpaceDirectional.insetAll96,
          128: SpaceDirectional.insetAll128,
          160: SpaceDirectional.insetAll160,
          192: SpaceDirectional.insetAll192,
          224: SpaceDirectional.insetAll224,
          256: SpaceDirectional.insetAll256,
        };
        final insetVertical = <int, EdgeInsetsGeometry>{
          0: SpaceDirectional.insetVerticalZero,
          2: SpaceDirectional.insetVertical2,
          4: SpaceDirectional.insetVertical4,
          6: SpaceDirectional.insetVertical6,
          8: SpaceDirectional.insetVertical8,
          10: SpaceDirectional.insetVertical10,
          12: SpaceDirectional.insetVertical12,
          16: SpaceDirectional.insetVertical16,
          20: SpaceDirectional.insetVertical20,
          24: SpaceDirectional.insetVertical24,
          28: SpaceDirectional.insetVertical28,
          32: SpaceDirectional.insetVertical32,
          40: SpaceDirectional.insetVertical40,
          48: SpaceDirectional.insetVertical48,
          56: SpaceDirectional.insetVertical56,
          64: SpaceDirectional.insetVertical64,
          80: SpaceDirectional.insetVertical80,
          96: SpaceDirectional.insetVertical96,
          128: SpaceDirectional.insetVertical128,
          160: SpaceDirectional.insetVertical160,
          192: SpaceDirectional.insetVertical192,
          224: SpaceDirectional.insetVertical224,
          256: SpaceDirectional.insetVertical256,
        };
        final insetHorizontal = <int, EdgeInsetsGeometry>{
          0: SpaceDirectional.insetHorizontalZero,
          2: SpaceDirectional.insetHorizontal2,
          4: SpaceDirectional.insetHorizontal4,
          6: SpaceDirectional.insetHorizontal6,
          8: SpaceDirectional.insetHorizontal8,
          10: SpaceDirectional.insetHorizontal10,
          12: SpaceDirectional.insetHorizontal12,
          16: SpaceDirectional.insetHorizontal16,
          20: SpaceDirectional.insetHorizontal20,
          24: SpaceDirectional.insetHorizontal24,
          28: SpaceDirectional.insetHorizontal28,
          32: SpaceDirectional.insetHorizontal32,
          40: SpaceDirectional.insetHorizontal40,
          48: SpaceDirectional.insetHorizontal48,
          56: SpaceDirectional.insetHorizontal56,
          64: SpaceDirectional.insetHorizontal64,
          80: SpaceDirectional.insetHorizontal80,
          96: SpaceDirectional.insetHorizontal96,
          128: SpaceDirectional.insetHorizontal128,
          160: SpaceDirectional.insetHorizontal160,
          192: SpaceDirectional.insetHorizontal192,
          224: SpaceDirectional.insetHorizontal224,
          256: SpaceDirectional.insetHorizontal256,
        };
        final insetStart = <int, EdgeInsetsGeometry>{
          0: SpaceDirectional.insetStartZero,
          2: SpaceDirectional.insetStart2,
          4: SpaceDirectional.insetStart4,
          6: SpaceDirectional.insetStart6,
          8: SpaceDirectional.insetStart8,
          10: SpaceDirectional.insetStart10,
          12: SpaceDirectional.insetStart12,
          16: SpaceDirectional.insetStart16,
          20: SpaceDirectional.insetStart20,
          24: SpaceDirectional.insetStart24,
          28: SpaceDirectional.insetStart28,
          32: SpaceDirectional.insetStart32,
          40: SpaceDirectional.insetStart40,
          48: SpaceDirectional.insetStart48,
          56: SpaceDirectional.insetStart56,
          64: SpaceDirectional.insetStart64,
          80: SpaceDirectional.insetStart80,
          96: SpaceDirectional.insetStart96,
          128: SpaceDirectional.insetStart128,
          160: SpaceDirectional.insetStart160,
          192: SpaceDirectional.insetStart192,
          224: SpaceDirectional.insetStart224,
          256: SpaceDirectional.insetStart256,
        };
        final insetEnd = <int, EdgeInsetsGeometry>{
          0: SpaceDirectional.insetEndZero,
          2: SpaceDirectional.insetEnd2,
          4: SpaceDirectional.insetEnd4,
          6: SpaceDirectional.insetEnd6,
          8: SpaceDirectional.insetEnd8,
          10: SpaceDirectional.insetEnd10,
          12: SpaceDirectional.insetEnd12,
          16: SpaceDirectional.insetEnd16,
          20: SpaceDirectional.insetEnd20,
          24: SpaceDirectional.insetEnd24,
          28: SpaceDirectional.insetEnd28,
          32: SpaceDirectional.insetEnd32,
          40: SpaceDirectional.insetEnd40,
          48: SpaceDirectional.insetEnd48,
          56: SpaceDirectional.insetEnd56,
          64: SpaceDirectional.insetEnd64,
          80: SpaceDirectional.insetEnd80,
          96: SpaceDirectional.insetEnd96,
          128: SpaceDirectional.insetEnd128,
          160: SpaceDirectional.insetEnd160,
          192: SpaceDirectional.insetEnd192,
          224: SpaceDirectional.insetEnd224,
          256: SpaceDirectional.insetEnd256,
        };
        final insetTop = <int, EdgeInsetsGeometry>{
          0: SpaceDirectional.insetTopZero,
          2: SpaceDirectional.insetTop2,
          4: SpaceDirectional.insetTop4,
          6: SpaceDirectional.insetTop6,
          8: SpaceDirectional.insetTop8,
          10: SpaceDirectional.insetTop10,
          12: SpaceDirectional.insetTop12,
          16: SpaceDirectional.insetTop16,
          20: SpaceDirectional.insetTop20,
          24: SpaceDirectional.insetTop24,
          28: SpaceDirectional.insetTop28,
          32: SpaceDirectional.insetTop32,
          40: SpaceDirectional.insetTop40,
          48: SpaceDirectional.insetTop48,
          56: SpaceDirectional.insetTop56,
          64: SpaceDirectional.insetTop64,
          80: SpaceDirectional.insetTop80,
          96: SpaceDirectional.insetTop96,
          128: SpaceDirectional.insetTop128,
          160: SpaceDirectional.insetTop160,
          192: SpaceDirectional.insetTop192,
          224: SpaceDirectional.insetTop224,
          256: SpaceDirectional.insetTop256,
        };
        final insetBottom = <int, EdgeInsetsGeometry>{
          0: SpaceDirectional.insetBottomZero,
          2: SpaceDirectional.insetBottom2,
          4: SpaceDirectional.insetBottom4,
          6: SpaceDirectional.insetBottom6,
          8: SpaceDirectional.insetBottom8,
          10: SpaceDirectional.insetBottom10,
          12: SpaceDirectional.insetBottom12,
          16: SpaceDirectional.insetBottom16,
          20: SpaceDirectional.insetBottom20,
          24: SpaceDirectional.insetBottom24,
          28: SpaceDirectional.insetBottom28,
          32: SpaceDirectional.insetBottom32,
          40: SpaceDirectional.insetBottom40,
          48: SpaceDirectional.insetBottom48,
          56: SpaceDirectional.insetBottom56,
          64: SpaceDirectional.insetBottom64,
          80: SpaceDirectional.insetBottom80,
          96: SpaceDirectional.insetBottom96,
          128: SpaceDirectional.insetBottom128,
          160: SpaceDirectional.insetBottom160,
          192: SpaceDirectional.insetBottom192,
          224: SpaceDirectional.insetBottom224,
          256: SpaceDirectional.insetBottom256,
        };

        for (final step in [
          0,
          2,
          4,
          6,
          8,
          10,
          12,
          16,
          20,
          24,
          28,
          32,
          40,
          48,
          56,
          64,
          80,
          96,
          128,
          160,
          192,
          224,
          256,
        ]) {
          final value = step.toDouble();
          expect(
            insetAll[step],
            EdgeInsetsDirectional.all(value),
            reason: 'all $step',
          );
          expect(
            insetVertical[step],
            EdgeInsetsDirectional.symmetric(vertical: value),
            reason: 'vertical $step',
          );
          expect(
            insetHorizontal[step],
            EdgeInsetsDirectional.symmetric(horizontal: value),
            reason: 'horizontal $step',
          );
          expect(
            insetStart[step],
            EdgeInsetsDirectional.only(start: value),
            reason: 'start $step',
          );
          expect(
            insetEnd[step],
            EdgeInsetsDirectional.only(end: value),
            reason: 'end $step',
          );
          expect(
            insetTop[step],
            EdgeInsetsDirectional.only(top: value),
            reason: 'top $step',
          );
          expect(
            insetBottom[step],
            EdgeInsetsDirectional.only(bottom: value),
            reason: 'bottom $step',
          );
        }
      },
    );

    test('insetStart16 resolves to the right under '
        'right-to-left text and to the left under left-to-right text', () {
      final start = SpaceDirectional.insetStart16;

      expect(
        start.resolve(TextDirection.rtl),
        const EdgeInsets.only(right: 16),
      );
      expect(start.resolve(TextDirection.ltr), const EdgeInsets.only(left: 16));
    });
  });
}
