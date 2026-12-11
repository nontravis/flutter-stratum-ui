import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';

const double _space = 8;
const double _buttonSide = 40;
const Key _buttonKey = Key('button');

const List<StratumButtonStyle> _styles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
  StratumButtonStyle.destructive,
];

const List<({bool start, bool end})> _sides = [
  (start: false, end: false),
  (start: true, end: false),
  (start: false, end: true),
  (start: true, end: true),
];

Widget _spaced({
  required StratumButtonStyle style,
  required bool start,
  required bool end,
  Widget? button,
}) => Builder(
  builder: (context) => spacedButton(
    button:
        button ??
        const SizedBox(
          key: _buttonKey,
          width: _buttonSide,
          height: _buttonSide,
        ),
    style: style,
    theme: StratumTheme.of(context),
    start: start,
    end: end,
  ),
);

/// The spaces the helper draws beside the button, none from inside it.
Finder get _spaces => find.byType(ButtonSpace);

void main() {
  group('a boxed style draws an 8 px space on each side it asks and a ghost '
      'style none', () {
    for (final style in _styles) {
      for (final (:start, :end) in _sides) {
        testWidgets('${style.name}, start $start, end $end', (tester) async {
          await tester.pumpWidget(
            themedHost(_spaced(style: style, start: start, end: end)),
          );
          final boxed = style != StratumButtonStyle.ghost;
          final button = tester.getRect(find.byKey(_buttonKey));
          final spaces = boxed ? [if (start) true, if (end) true].length : 0;
          expect(_spaces, findsNWidgets(spaces));
          expect(button.size, const Size(_buttonSide, _buttonSide));
          if (!boxed || !(start || end)) return;
          final rects = [
            for (var i = 0; i < spaces; i++) tester.getRect(_spaces.at(i)),
          ];
          for (final rect in rects) {
            expect(rect.width, _space);
          }
          if (start) {
            expect(rects.any((rect) => rect.right == button.left), isTrue);
          }
          if (end) {
            expect(rects.any((rect) => rect.left == button.right), isTrue);
          }
        });
      }
    }
  });

  testWidgets('the space sits on the other side under right-to-left text', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themedHost(
          _spaced(style: StratumButtonStyle.outline, start: true, end: false),
          textDirection: direction,
        ),
      );
      final button = tester.getRect(find.byKey(_buttonKey));
      final space = tester.getRect(_spaces);
      if (direction == TextDirection.ltr) {
        expect(space.right, button.left);
      } else {
        expect(space.left, button.right);
      }
    }
  });

  group('a tap on the space runs nothing', () {
    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      testWidgets('on ${platform.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        var taps = 0;
        await tester.pumpWidget(
          themedHost(
            _spaced(
              style: StratumButtonStyle.outline,
              start: true,
              end: true,
              button: StratumIconButton(
                icon: PhosphorIconsRegular.trash,
                semanticLabel: 'Delete comment',
                style: StratumButtonStyle.outline,
                size: WidgetSize.medium,
                onPressed: () => taps++,
              ),
            ),
          ),
        );
        for (var i = 0; i < 2; i++) {
          await tester.tapAt(tester.getCenter(_spaces.at(i)));
        }
        await tester.pump();
        expect(taps, 0);
        await tester.tap(find.byType(StratumIconButton));
        await tester.pump();
        expect(taps, 1);
      });
    }
  });
}
