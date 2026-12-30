import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_close_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_part.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_indicator.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _short = StratumTabItem(label: 'A');
const _middle = StratumTabItem(label: 'Gallery');
const _long = StratumTabItem(label: 'Attachments');
const List<StratumTabItem> _items = [_short, _middle, _long];

Finder get _parts => find.byType(TabPart);

Rect _painted(WidgetTester tester, int index) => tester.getRect(
  find.descendant(of: _parts.at(index), matching: find.byType(TabPainted)),
);

List<double> _widths(WidgetTester tester) => [
  for (var i = 0; i < _parts.evaluate().length; i++) _painted(tester, i).width,
];

Rect _bar(WidgetTester tester) => tester.getRect(find.byType(StratumTabs));

ScrollPosition _scroll(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byType(StratumTabs),
        matching: find.byType(Scrollable),
      ),
    )
    .position;

Widget _tabs({
  List<StratumTabItem> items = _items,
  int selected = 0,
  bool equalWidth = true,
  StratumTabsStyle style = StratumTabsStyle.filled,
  StratumTabsDirection direction = StratumTabsDirection.horizontal,
  StratumTabIconPosition iconPosition = StratumTabIconPosition.start,
  double? width,
  ValueChanged<int>? onSelected,
}) => StratumTabs(
  items: items,
  selectedIndex: selected,
  equalWidth: equalWidth,
  style: style,
  direction: direction,
  iconPosition: iconPosition,
  customWidth: width,
  onSelected: onSelected,
  onClose: (_) {},
);

/// [bar] at the top start of a wide parent, [row] wide when set.
Widget _host(
  Widget bar, {
  double? row,
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Align(
      alignment: Alignment.topLeft,
      child: row == null ? bar : SizedBox(width: row, child: bar),
    ),
  ),
  textDirection: textDirection,
);

void _expectEqual(List<double> widths, double width) {
  for (final each in widths) {
    expect(each, moreOrLessEquals(width));
  }
}

/// The width of the widest tab of [items] in a bar that hugs.
Future<double> _widestHugging(
  WidgetTester tester, {
  List<StratumTabItem> items = _items,
  StratumTabIconPosition iconPosition = StratumTabIconPosition.start,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    _host(
      _tabs(items: items, equalWidth: false, iconPosition: iconPosition),
      textScale: textScale,
    ),
  );
  return _widths(tester).reduce((a, b) => a > b ? a : b);
}

void main() {
  const icon = Icon(PhosphorIconsRegular.gear);

  for (final (name, items, iconPosition) in const [
    ('label', _items, StratumTabIconPosition.start),
    (
      'badge',
      [StratumTabItem(label: 'A', badge: SizedBox(width: 200)), _long],
      StratumTabIconPosition.start,
    ),
    (
      'close button',
      [StratumTabItem(label: 'Attachments', closable: true), _long],
      StratumTabIconPosition.start,
    ),
    (
      'icon before the label',
      [StratumTabItem(label: 'Attachments', icon: icon), _long],
      StratumTabIconPosition.start,
    ),
    (
      'icon above the label',
      [
        StratumTabItem(label: 'A', icon: icon),
        StratumTabItem(label: 'Attachments', icon: icon),
      ],
      StratumTabIconPosition.top,
    ),
  ]) {
    testWidgets('every tab takes the width of the widest, counting its $name', (
      tester,
    ) async {
      final widest = await _widestHugging(
        tester,
        items: items,
        iconPosition: iconPosition,
      );

      await tester.pumpWidget(
        _host(_tabs(items: items, iconPosition: iconPosition)),
      );

      _expectEqual(_widths(tester), widest);
    });
  }

  testWidgets('a bar with no custom width hugs its equal tabs', (tester) async {
    await tester.pumpWidget(_host(_tabs()));

    final first = _painted(tester, 0);
    final inset = first.left - _bar(tester).left;
    expect(
      _bar(tester).right,
      moreOrLessEquals(_painted(tester, 2).right + inset),
    );
    expect(_bar(tester).width, lessThan(700));
  });

  for (final style in StratumTabsStyle.values) {
    testWidgets('a ${style.name} bar with a custom width shares it equally, '
        'and its mark takes the wider tab', (tester) async {
      await tester.pumpWidget(
        _host(_tabs(style: style, width: 601, selected: 1)),
      );

      final inset = _painted(tester, 0).left - _bar(tester).left;
      final widths = _widths(tester);
      _expectEqual(widths, widths.first);
      expect(_bar(tester).width, 601);
      expect(
        _painted(tester, 2).right,
        moreOrLessEquals(_bar(tester).right - inset, epsilon: 1e-9),
      );
      expect(_scroll(tester).maxScrollExtent, 0);
      expect(tester.getRect(find.byType(TabsIndicator)), _painted(tester, 1));
    });
  }

  testWidgets('a row narrower than the custom width is what the tabs share', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_tabs(width: 700), row: 600));

    expect(_painted(tester, 2).right, lessThanOrEqualTo(600));
    expect(_scroll(tester).maxScrollExtent, 0);
  });

  testWidgets('equal tabs wider than the custom width keep the widest width '
      'and scroll the selected tab to the middle', (tester) async {
    final widest = await _widestHugging(tester);

    await tester.pumpWidget(_host(_tabs(width: 240, selected: 1)));
    await tester.pumpAndSettle();

    _expectEqual(_widths(tester), widest);
    expect(_scroll(tester).maxScrollExtent, greaterThan(0));
    expect(
      _painted(tester, 1).center.dx,
      moreOrLessEquals(_bar(tester).center.dx, epsilon: 0.5),
    );
  });

  testWidgets('a bar in a tight parent without a custom width fills it and '
      'leaves its tabs at the widest width', (tester) async {
    final widest = await _widestHugging(tester);

    await tester.pumpWidget(_host(Row(children: [Expanded(child: _tabs())])));

    expect(_bar(tester).width, 800);
    _expectEqual(_widths(tester), widest);
  });

  testWidgets('the label sits in the middle of the wider tab and the close '
      'button stays beside it', (tester) async {
    const items = [StratumTabItem(label: 'A', closable: true), _long];
    double gapToClose() =>
        tester.getRect(find.byType(TabCloseButton)).left -
        tester.getRect(find.text('A').first).right;
    await tester.pumpWidget(_host(_tabs(items: items, equalWidth: false)));
    final gap = gapToClose();

    await tester.pumpWidget(_host(_tabs(items: items)));

    expect(gapToClose(), moreOrLessEquals(gap));
    final content = tester
        .getRect(find.text('A').first)
        .expandToInclude(tester.getRect(find.byType(TabCloseButton)));
    final label = tester.getRect(find.text(_long.label).first);
    expect(label.center.dx, moreOrLessEquals(_painted(tester, 1).center.dx));
    expect(
      content.left - _painted(tester, 0).left,
      moreOrLessEquals(_painted(tester, 0).right - content.right, epsilon: 6),
    );
  });

  testWidgets('pointer: a tap near the edge of a widened tab selects it, and '
      'the focus ring takes the wider box', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      _host(_tabs(width: 600, onSelected: (index) => tapped = index)),
    );

    await tester.tapAt(_painted(tester, 1).centerLeft + const Offset(2, 0));
    await tester.pumpAndSettle();

    expect(tapped, 1);
    expect(
      tester.getRect(
        find.descendant(
          of: find.descendant(
            of: _parts.at(0),
            matching: find.byType(TabPainted),
          ),
          matching: find.byType(StratumFocusBorder),
        ),
      ),
      _painted(tester, 0),
    );
  });

  testWidgets('a vertical bar ignores the option', (tester) async {
    List<Rect> rects() => [for (var i = 0; i < 3; i++) _painted(tester, i)];
    Widget bar(bool equalWidth) => _host(
      _tabs(
        equalWidth: equalWidth,
        direction: StratumTabsDirection.vertical,
        width: 300,
      ),
    );
    await tester.pumpWidget(bar(false));
    final before = rects();

    await tester.pumpWidget(bar(true));

    expect(rects(), before);
  });

  testWidgets('right to left, the equal tabs run from the right edge', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(_tabs(width: 600), textDirection: TextDirection.rtl),
    );

    final widths = _widths(tester);
    _expectEqual(widths, widths.first);
    expect(_painted(tester, 0).left, greaterThan(_painted(tester, 2).left));
  });

  testWidgets('text scale: the equal width follows the widest tab at the new '
      'scale', (tester) async {
    final widest = await _widestHugging(tester, textScale: 2);
    await tester.pumpWidget(_host(_tabs()));

    await tester.pumpWidget(_host(_tabs(), textScale: 2));

    _expectEqual(_widths(tester), widest);
  });

  testWidgets('a list that grows and a label that changes measure again', (
    tester,
  ) async {
    const longer = StratumTabItem(label: 'Attached files');
    final grown = await _widestHugging(tester, items: const [_short, _long]);
    final renamed = await _widestHugging(tester, items: const [_short, longer]);
    await tester.pumpWidget(_host(_tabs(items: const [_short, _middle])));

    await tester.pumpWidget(_host(_tabs(items: const [_short, _long])));
    _expectEqual(_widths(tester), grown);

    await tester.pumpWidget(_host(_tabs(items: const [_short, longer])));
    _expectEqual(_widths(tester), renamed);

    await tester.pumpWidget(_host(_tabs(items: const [_short, _middle])));
    expect(_widths(tester).first, lessThan(grown));
  });

  testWidgets('a custom width that changes or clears is shared again', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_tabs(width: 600)));
    final narrow = _widths(tester).first;

    await tester.pumpWidget(_host(_tabs(width: 700)));
    final wide = _widths(tester);

    expect(wide.first, moreOrLessEquals(narrow + 100 / 3));
    _expectEqual(wide, wide.first);

    await tester.pumpWidget(_host(_tabs()));

    expect(_widths(tester).first, lessThan(narrow));
  });

  testWidgets('the strip reports the same size dry, intrinsic, and laid out', (
    tester,
  ) async {
    for (final width in [null, 600.0]) {
      await tester.pumpWidget(_host(_tabs(width: width)));
      final strip = tester.renderObject<RenderTabsStrip>(
        find.byType(TabsStrip),
      );

      expect(strip.getDryLayout(strip.constraints), strip.size);
      if (width == null) {
        expect(strip.getMaxIntrinsicWidth(double.infinity), strip.size.width);
      }
    }
  });
}
