import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_outline_radius.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const _corner = Radius.circular(8);

BorderRadiusDirectional _radius(
  StratumTabsDirection direction,
  int index,
  int count,
) => outlineTabRadius(
  direction: direction,
  index: index,
  count: count,
  corner: _corner,
);

void main() {
  group('along a horizontal bar', () {
    test('the first tab rounds its start corners', () {
      expect(
        _radius(StratumTabsDirection.horizontal, 0, 4),
        const BorderRadiusDirectional.only(
          topStart: _corner,
          bottomStart: _corner,
        ),
      );
    });

    test('a middle tab rounds no corner', () {
      expect(
        _radius(StratumTabsDirection.horizontal, 2, 4),
        BorderRadiusDirectional.zero,
      );
    });

    test('the last tab rounds its end corners', () {
      expect(
        _radius(StratumTabsDirection.horizontal, 3, 4),
        const BorderRadiusDirectional.only(topEnd: _corner, bottomEnd: _corner),
      );
    });

    test('a lone tab rounds every corner', () {
      expect(
        _radius(StratumTabsDirection.horizontal, 0, 1),
        const BorderRadiusDirectional.all(_corner),
      );
    });

    for (final textDirection in TextDirection.values) {
      test('the start corners resolve to the ${textDirection.name} side of '
          'the first tab', () {
        final resolved = _radius(
          StratumTabsDirection.horizontal,
          0,
          3,
        ).resolve(textDirection);

        expect(
          resolved,
          textDirection == TextDirection.ltr
              ? const BorderRadius.horizontal(left: _corner)
              : const BorderRadius.horizontal(right: _corner),
        );
      });
    }
  });

  group('along a vertical bar', () {
    test('the first tab rounds its two top corners', () {
      expect(
        _radius(StratumTabsDirection.vertical, 0, 4),
        const BorderRadiusDirectional.vertical(top: _corner),
      );
    });

    test('a middle tab rounds no corner', () {
      expect(
        _radius(StratumTabsDirection.vertical, 1, 4),
        BorderRadiusDirectional.zero,
      );
    });

    test('the last tab rounds its two bottom corners', () {
      expect(
        _radius(StratumTabsDirection.vertical, 3, 4),
        const BorderRadiusDirectional.vertical(bottom: _corner),
      );
    });

    test('a lone tab rounds every corner', () {
      expect(
        _radius(StratumTabsDirection.vertical, 0, 1),
        const BorderRadiusDirectional.all(_corner),
      );
    });

    test('the two tabs of a pair split the top and bottom corners', () {
      expect(
        _radius(StratumTabsDirection.vertical, 0, 2),
        const BorderRadiusDirectional.vertical(top: _corner),
      );
      expect(
        _radius(StratumTabsDirection.vertical, 1, 2),
        const BorderRadiusDirectional.vertical(bottom: _corner),
      );
    });
  });
}
