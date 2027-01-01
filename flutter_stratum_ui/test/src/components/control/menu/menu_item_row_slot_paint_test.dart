import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';

const _boundary = Key('boundary');

/// A slot row that holds [content], on its own or at the top corner of a
/// centered modal layout.
Widget _host(Widget content, {required bool isInModal}) {
  final row = SizedBox(
    width: 300,
    child: MenuItemRow(
      item: StratumMenuItem.slot(child: content),
      size: WidgetSize.medium,
    ),
  );
  return RepaintBoundary(
    key: _boundary,
    child: themedHost(
      // A slider's handle takes hits past its box through this region.
      HitOnlyRegion(
        child: isInModal
            ? ModalLayout(
                style: ModalLayoutStyle.modal,
                showClose: false,
                scrollBody: false,
                borderRadius: BorderRadius.circular(40),
                customStyle: const ModalLayoutCustomStyle(
                  surface: WidgetStyle(padding: EdgeInsets.all(12)),
                ),
                body: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: row,
                ),
              )
            : row,
      ),
    ),
  );
}

/// The painted RGBA of each of [points].
Future<List<List<int>>> _paintedAt(
  WidgetTester tester,
  List<Offset> points,
) async {
  final pixels = await pixelsOf(tester, find.byKey(_boundary));
  return [
    for (final point in points)
      pixels.rgba.sublist(
        (point.dy.floor() * pixels.width + point.dx.floor()) * 4,
        (point.dy.floor() * pixels.width + point.dx.floor()) * 4 + 4,
      ),
  ];
}

/// The middle of each side of [rect], [outset] px outside it, or inside it
/// when [outset] is negative.
Map<String, Offset> _sidesOf(Rect rect, double outset) {
  final edge = rect.inflate(outset);
  return {
    'left': edge.centerLeft,
    'top': edge.topCenter,
    'right': edge.centerRight - const Offset(1, 0),
    'bottom': edge.bottomCenter - const Offset(0, 1),
  };
}

void main() {
  for (final isInModal in [false, true]) {
    final where = isInModal ? 'inside a modal layout' : 'on its own';

    testWidgets(
      'a slot row $where shows the focus ring of its button on all four sides',
      (tester) async {
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        addTearDown(
          () => FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.automatic,
        );
        FocusVisibility.resetForTesting();
        final node = FocusNode();
        addTearDown(node.dispose);
        await tester.pumpWidget(
          _host(
            ButtonFocusNode(
              focusNode: node,
              child: StratumButton(label: 'Book a demo', onPressed: () {}),
            ),
            isInModal: isInModal,
          ),
        );
        await tester.pumpAndSettle();
        final drawn = find.descendant(
          of: find.byType(StratumButton),
          matching: find.byType(StratumFocusBorder),
        );
        final focus = fakeTheme.focus;
        final sides = _sidesOf(
          tester.getRect(drawn),
          focus.outsideGap + focus.outsideWidth / 2,
        );
        final atRest = await _paintedAt(tester, [...sides.values]);

        node.requestFocus();
        await tester.pumpAndSettle();

        final focused = await _paintedAt(tester, [...sides.values]);
        for (final (index, side) in sides.keys.indexed) {
          expect(focused[index], isNot(atRest[index]), reason: '$side side');
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'a slot row $where shows both handles of its range slider whole',
      (tester) async {
        Widget slider({required bool isShown}) => Visibility(
          visible: isShown,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: StratumHorizontalSlider.range(
            semanticLabel: 'Departure time',
            startValue: 0,
            endValue: 100,
            size: WidgetSize.small,
            onChanged: (_) {},
          ),
        );
        await tester.pumpWidget(
          _host(slider(isShown: false), isInModal: isInModal),
        );
        await tester.pumpAndSettle();
        final points = <String, Offset>{};
        for (final handle in ['start', 'end']) {
          final rect = tester.getRect(
            find.byKey(Key('slider_track.handle.$handle'), skipOffstage: false),
          );
          for (final MapEntry(:key, :value) in _sidesOf(rect, -1).entries) {
            points['$handle handle, $key side'] = value;
          }
        }
        final without = await _paintedAt(tester, [...points.values]);

        await tester.pumpWidget(
          _host(slider(isShown: true), isInModal: isInModal),
        );
        await tester.pumpAndSettle();

        final painted = await _paintedAt(tester, [...points.values]);
        for (final (index, point) in points.keys.indexed) {
          expect(painted[index], isNot(without[index]), reason: point);
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }
}
