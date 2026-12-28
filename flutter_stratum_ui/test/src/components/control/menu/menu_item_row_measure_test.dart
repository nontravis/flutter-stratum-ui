import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _width = 220.0;
const _long =
    'A description long enough to wrap onto a second line and then to be cut '
    'short by the two line limit of the row, however wide it is drawn';

void _change(bool value) {}

void _press() {}

/// The default theme with spacing around the toggle wider than a text line.
final StratumThemeData _widerSpacing = fakeTheme.copyWith(
  space: {
    ...fakeTheme.space,
    for (final key in ['4xs', '5xs'])
      key: const StratumByWindowSize.all(StratumDimension.fixed(20)),
  },
);

final List<(String, StratumMenuItem)> _rows = [
  ('plain action', const StratumMenuItem.action(label: 'Copy')),
  (
    'radio with a short description',
    const StratumMenuItem.radio(
      label: 'Radio',
      description: 'Short',
      value: false,
      onChanged: _change,
    ),
  ),
  (
    'checkbox with a lead and a long description',
    const StratumMenuItem.checkbox(
      label: 'Checkbox',
      description: _long,
      lead: StratumIconContent.icon(IconData(0xe000)),
      value: true,
      onChanged: _change,
    ),
  ),
  (
    'toggle with a long description',
    const StratumMenuItem.toggle(
      label: 'Toggle',
      description: _long,
      value: false,
      onChanged: _change,
    ),
  ),
  (
    'toggle with a description only the toggle wraps',
    const StratumMenuItem.toggle(
      label: 'Toggle',
      description: 'Copies as text',
      value: false,
      onChanged: _change,
    ),
  ),
  (
    'a Thai label and description',
    const StratumMenuItem.radio(
      label: 'สวัสดีชาวโลก ภาษาไทยของฉัน',
      description:
          'คำอธิบายภาษาไทยที่ยาวพอจะขึ้นบรรทัดที่สอง '
          'และถูกตัดตามขีดจำกัดสองบรรทัด',
      value: false,
      onChanged: _change,
    ),
  ),
  (
    'a long label',
    const StratumMenuItem.radio(
      label: 'A label so long that it can only be cut short by the row edge',
      value: false,
      onChanged: _change,
    ),
  ),
];

void main() {
  group('MenuItemRow.measureHeight', () {
    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      for (final scale in [1.0, 2.0]) {
        for (final (name, item) in _rows) {
          testWidgets('$name at ${size.name} and text scale $scale matches '
              'the row it draws', (tester) async {
            late BuildContext inside;
            await tester.pumpWidget(
              themedHost(
                Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: TextScaler.linear(scale)),
                    child: SizedBox(
                      width: _width,
                      child: Builder(
                        builder: (context) {
                          inside = context;
                          return MenuItemRow(item: item, size: size);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            );

            // A list measures one line of label for every row.
            final labelHeight = MenuItemRow(
              item: _rows.first.$2,
              size: size,
            ).labelLineHeight(inside);
            final measured = MenuItemRow(
              item: item,
              size: size,
            ).measureHeight(inside, _width, labelHeight: labelHeight);

            expect(
              measured,
              moreOrLessEquals(tester.getSize(find.byType(MenuItemRow)).height),
            );
          });
        }
      }
    }

    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      for (final description in [null, 'Short']) {
        testWidgets('a ${size.name} toggle row under wider spacing keeps the '
            'toggle whole, ${description == null ? 'without' : 'with'} a '
            'description', (tester) async {
          final item = StratumMenuItem.toggle(
            label: 'Toggle',
            description: description,
            value: false,
            onChanged: _change,
          );
          late BuildContext inside;
          Widget host(StratumMenuItem item) => themedHost(
            theme: _widerSpacing,
            Builder(
              builder: (context) {
                inside = context;
                return SizedBox(
                  width: _width,
                  child: MenuItemRow(item: item, size: size),
                );
              },
            ),
          );
          final metrics = StratumToggleMetrics.of(size);
          final box = Size(metrics.width, metrics.height);

          await tester.pumpWidget(host(item));

          expect(tester.getSize(find.byType(StratumToggle)), box);
          expect(
            MenuItemRow(item: item, size: size).measureHeight(inside, _width),
            moreOrLessEquals(tester.getSize(find.byType(MenuItemRow)).height),
          );

          await tester.pumpWidget(
            host(
              StratumMenuItem.toggle(
                label: 'Toggle',
                description: description,
                value: false,
                loading: true,
                onChanged: _change,
              ),
            ),
          );

          expect(tester.getSize(find.byType(StratumOvalSkeleton)), box);
        });
      }
    }

    testWidgets('a row with a part it does not measure gives null', (
      tester,
    ) async {
      late BuildContext inside;
      await tester.pumpWidget(
        themedHost(
          Builder(
            builder: (context) {
              inside = context;
              return const SizedBox();
            },
          ),
        ),
      );

      for (final item in [
        const StratumMenuItem.action(label: 'Loading', loading: true),
        const StratumMenuItem.action(
          label: 'Badge',
          badge: StratumMenuItemBadge.count(3),
        ),
        const StratumMenuItem.groupHeading('Heading'),
        const StratumMenuItem.checkbox(
          label: 'Split',
          value: false,
          onChanged: _change,
          onContentPressed: _press,
        ),
      ]) {
        final row = MenuItemRow(item: item, size: WidgetSize.medium);

        expect(row.measureHeight(inside, _width), isNull, reason: '$item');
        expect(row.measureWidth(inside), isNull, reason: '$item');
      }
    });

    testWidgets('a row that starts or stops being split changes its measure '
        'key', (tester) async {
      late BuildContext inside;
      await tester.pumpWidget(
        themedHost(
          Builder(
            builder: (context) {
              inside = context;
              return const SizedBox();
            },
          ),
        ),
      );
      Object keyOf(VoidCallback? onContentPressed) => MenuItemRow(
        item: StratumMenuItem.toggle(
          label: 'Toggle',
          value: false,
          onChanged: _change,
          onContentPressed: onContentPressed,
        ),
        size: WidgetSize.medium,
      ).measureKey(inside);

      expect(keyOf(_press), isNot(keyOf(null)));
      expect(keyOf(_press), keyOf(() {}));
    });
  });

  group('MenuItemRow.measureWidth', () {
    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      testWidgets('the width of a ${size.name} toggle row keeps its '
          'description on one line beside the toggle', (tester) async {
        const description = 'Longer than the label it describes';
        const item = StratumMenuItem.toggle(
          label: 'Wrap',
          description: description,
          value: false,
          onChanged: _change,
        );
        late BuildContext inside;
        Widget host(double? width) => themedHost(
          Builder(
            builder: (context) {
              inside = context;
              return SizedBox(
                width: width,
                child: width == null
                    ? null
                    : MenuItemRow(item: item, size: size),
              );
            },
          ),
        );
        await tester.pumpWidget(host(null));
        final width = MenuItemRow(item: item, size: size).measureWidth(inside)!;

        await tester.pumpWidget(host(width));

        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(description),
        );
        expect(
          paragraph.size.height,
          paragraph.getMaxIntrinsicHeight(double.infinity),
        );
      });
    }
  });
}
