import 'package:flutter_stratum_ui/src/components/common/utility/space.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

void main() {
  group('Space', () {
    test('every Figma spacing step builds its box, gap, and seven inset '
        'kinds', () {
      final boxes = <int, Widget>{
        0: Space.boxZero,
        2: Space.box2,
        4: Space.box4,
        6: Space.box6,
        8: Space.box8,
        10: Space.box10,
        12: Space.box12,
        16: Space.box16,
        20: Space.box20,
        24: Space.box24,
        28: Space.box28,
        32: Space.box32,
        40: Space.box40,
        48: Space.box48,
        56: Space.box56,
        64: Space.box64,
        80: Space.box80,
        96: Space.box96,
        128: Space.box128,
        160: Space.box160,
        192: Space.box192,
        224: Space.box224,
        256: Space.box256,
      };
      final gaps = <int, Widget>{
        0: Space.gapZero,
        2: Space.gap2,
        4: Space.gap4,
        6: Space.gap6,
        8: Space.gap8,
        10: Space.gap10,
        12: Space.gap12,
        16: Space.gap16,
        20: Space.gap20,
        24: Space.gap24,
        28: Space.gap28,
        32: Space.gap32,
        40: Space.gap40,
        48: Space.gap48,
        56: Space.gap56,
        64: Space.gap64,
        80: Space.gap80,
        96: Space.gap96,
        128: Space.gap128,
        160: Space.gap160,
        192: Space.gap192,
        224: Space.gap224,
        256: Space.gap256,
      };
      final insetAll = <int, EdgeInsets>{
        0: Space.insetZero,
        2: Space.insetAll2,
        4: Space.insetAll4,
        6: Space.insetAll6,
        8: Space.insetAll8,
        10: Space.insetAll10,
        12: Space.insetAll12,
        16: Space.insetAll16,
        20: Space.insetAll20,
        24: Space.insetAll24,
        28: Space.insetAll28,
        32: Space.insetAll32,
        40: Space.insetAll40,
        48: Space.insetAll48,
        56: Space.insetAll56,
        64: Space.insetAll64,
        80: Space.insetAll80,
        96: Space.insetAll96,
        128: Space.insetAll128,
        160: Space.insetAll160,
        192: Space.insetAll192,
        224: Space.insetAll224,
        256: Space.insetAll256,
      };
      final insetVertical = <int, EdgeInsets>{
        0: Space.insetVerticalZero,
        2: Space.insetVertical2,
        4: Space.insetVertical4,
        6: Space.insetVertical6,
        8: Space.insetVertical8,
        10: Space.insetVertical10,
        12: Space.insetVertical12,
        16: Space.insetVertical16,
        20: Space.insetVertical20,
        24: Space.insetVertical24,
        28: Space.insetVertical28,
        32: Space.insetVertical32,
        40: Space.insetVertical40,
        48: Space.insetVertical48,
        56: Space.insetVertical56,
        64: Space.insetVertical64,
        80: Space.insetVertical80,
        96: Space.insetVertical96,
        128: Space.insetVertical128,
        160: Space.insetVertical160,
        192: Space.insetVertical192,
        224: Space.insetVertical224,
        256: Space.insetVertical256,
      };
      final insetHorizontal = <int, EdgeInsets>{
        0: Space.insetHorizontalZero,
        2: Space.insetHorizontal2,
        4: Space.insetHorizontal4,
        6: Space.insetHorizontal6,
        8: Space.insetHorizontal8,
        10: Space.insetHorizontal10,
        12: Space.insetHorizontal12,
        16: Space.insetHorizontal16,
        20: Space.insetHorizontal20,
        24: Space.insetHorizontal24,
        28: Space.insetHorizontal28,
        32: Space.insetHorizontal32,
        40: Space.insetHorizontal40,
        48: Space.insetHorizontal48,
        56: Space.insetHorizontal56,
        64: Space.insetHorizontal64,
        80: Space.insetHorizontal80,
        96: Space.insetHorizontal96,
        128: Space.insetHorizontal128,
        160: Space.insetHorizontal160,
        192: Space.insetHorizontal192,
        224: Space.insetHorizontal224,
        256: Space.insetHorizontal256,
      };
      final insetLeft = <int, EdgeInsets>{
        0: Space.insetLeftZero,
        2: Space.insetLeft2,
        4: Space.insetLeft4,
        6: Space.insetLeft6,
        8: Space.insetLeft8,
        10: Space.insetLeft10,
        12: Space.insetLeft12,
        16: Space.insetLeft16,
        20: Space.insetLeft20,
        24: Space.insetLeft24,
        28: Space.insetLeft28,
        32: Space.insetLeft32,
        40: Space.insetLeft40,
        48: Space.insetLeft48,
        56: Space.insetLeft56,
        64: Space.insetLeft64,
        80: Space.insetLeft80,
        96: Space.insetLeft96,
        128: Space.insetLeft128,
        160: Space.insetLeft160,
        192: Space.insetLeft192,
        224: Space.insetLeft224,
        256: Space.insetLeft256,
      };
      final insetRight = <int, EdgeInsets>{
        0: Space.insetRightZero,
        2: Space.insetRight2,
        4: Space.insetRight4,
        6: Space.insetRight6,
        8: Space.insetRight8,
        10: Space.insetRight10,
        12: Space.insetRight12,
        16: Space.insetRight16,
        20: Space.insetRight20,
        24: Space.insetRight24,
        28: Space.insetRight28,
        32: Space.insetRight32,
        40: Space.insetRight40,
        48: Space.insetRight48,
        56: Space.insetRight56,
        64: Space.insetRight64,
        80: Space.insetRight80,
        96: Space.insetRight96,
        128: Space.insetRight128,
        160: Space.insetRight160,
        192: Space.insetRight192,
        224: Space.insetRight224,
        256: Space.insetRight256,
      };
      final insetTop = <int, EdgeInsets>{
        0: Space.insetTopZero,
        2: Space.insetTop2,
        4: Space.insetTop4,
        6: Space.insetTop6,
        8: Space.insetTop8,
        10: Space.insetTop10,
        12: Space.insetTop12,
        16: Space.insetTop16,
        20: Space.insetTop20,
        24: Space.insetTop24,
        28: Space.insetTop28,
        32: Space.insetTop32,
        40: Space.insetTop40,
        48: Space.insetTop48,
        56: Space.insetTop56,
        64: Space.insetTop64,
        80: Space.insetTop80,
        96: Space.insetTop96,
        128: Space.insetTop128,
        160: Space.insetTop160,
        192: Space.insetTop192,
        224: Space.insetTop224,
        256: Space.insetTop256,
      };
      final insetBottom = <int, EdgeInsets>{
        0: Space.insetBottomZero,
        2: Space.insetBottom2,
        4: Space.insetBottom4,
        6: Space.insetBottom6,
        8: Space.insetBottom8,
        10: Space.insetBottom10,
        12: Space.insetBottom12,
        16: Space.insetBottom16,
        20: Space.insetBottom20,
        24: Space.insetBottom24,
        28: Space.insetBottom28,
        32: Space.insetBottom32,
        40: Space.insetBottom40,
        48: Space.insetBottom48,
        56: Space.insetBottom56,
        64: Space.insetBottom64,
        80: Space.insetBottom80,
        96: Space.insetBottom96,
        128: Space.insetBottom128,
        160: Space.insetBottom160,
        192: Space.insetBottom192,
        224: Space.insetBottom224,
        256: Space.insetBottom256,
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
        final box = boxes[step]! as SizedBox;
        expect(box.width, value, reason: 'box width at $step');
        expect(box.height, value, reason: 'box height at $step');
        expect((gaps[step]! as Gap).mainAxisExtent, value, reason: 'gap $step');
        expect(insetAll[step], EdgeInsets.all(value), reason: 'all $step');
        expect(
          insetVertical[step],
          EdgeInsets.symmetric(vertical: value),
          reason: 'vertical $step',
        );
        expect(
          insetHorizontal[step],
          EdgeInsets.symmetric(horizontal: value),
          reason: 'horizontal $step',
        );
        expect(
          insetLeft[step],
          EdgeInsets.only(left: value),
          reason: 'left $step',
        );
        expect(
          insetRight[step],
          EdgeInsets.only(right: value),
          reason: 'right $step',
        );
        expect(
          insetTop[step],
          EdgeInsets.only(top: value),
          reason: 'top $step',
        );
        expect(
          insetBottom[step],
          EdgeInsets.only(bottom: value),
          reason: 'bottom $step',
        );
      }
    });

    test('the any-value constructors keep 30, which is no step', () {
      final box = Space.box(30) as SizedBox;
      expect(box.width, 30.0);
      expect(box.height, 30.0);
      expect((Space.gap(30) as Gap).mainAxisExtent, 30.0);
      expect(Space.insetAll(30), const EdgeInsets.all(30));
      expect(Space.insetOnly(left: 30), const EdgeInsets.only(left: 30));
      expect(
        Space.insetSymmetric(horizontal: 30),
        const EdgeInsets.symmetric(horizontal: 30),
      );
      expect(
        SpaceDirectional.insetAll(30),
        const EdgeInsetsDirectional.all(30),
      );
      expect(
        SpaceDirectional.insetOnly(start: 30),
        const EdgeInsetsDirectional.only(start: 30),
      );
      expect(
        SpaceDirectional.insetSymmetric(horizontal: 30),
        const EdgeInsetsDirectional.symmetric(horizontal: 30),
      );
    });
  });
}
