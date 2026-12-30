import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/card_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/card_layout/card_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

void _noop() {}

Widget _card({
  Widget? top,
  Widget? tab,
  Widget body = const Text('Body'),
  CardLayoutStyle? type,
  WidgetStyle? style,
}) => type == null
    ? CardLayout(top: top, tab: tab, body: body, customStyle: style)
    : CardLayout(
        top: top,
        tab: tab,
        body: body,
        style: type,
        customStyle: style,
      );

/// A slot 40 px tall that shows [name].
Widget _slot(String name) =>
    SizedBox(key: Key(name), height: 40, child: Text(name));

/// A focusable box labeled [label], standing in for an app's control.
Widget _button(String label) => ContainerLayout(
  style: const WidgetStyle(width: 48, height: 48),
  interaction: const Interaction(onTap: _noop),
  semantics: SemanticsProperties(label: label),
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// The box the card paints its fill and border in.
Finder get _box => find
    .descendant(
      of: find.byType(CardLayout),
      matching: find.byType(DecoratedBox),
    )
    .first;

/// Every canvas call the card's box makes with a rounded or plain rect, as
/// the method and its arguments.
List<({Symbol method, List<dynamic> arguments})> _calls(WidgetTester tester) {
  final calls = <({Symbol method, List<dynamic> arguments})>[];
  expect(
    tester.renderObject(_box),
    paints..everything((method, arguments) {
      calls.add((method: method, arguments: arguments));
      return true;
    }),
  );
  return calls;
}

/// The fill color the card paints: the filled paint of its first rect.
Color _fill(WidgetTester tester) {
  for (final call in _calls(tester)) {
    if (call.method != #drawRRect && call.method != #drawRect) continue;
    final paint = call.arguments.whereType<Paint>().single;
    if (paint.style == PaintingStyle.fill) return paint.color;
  }
  throw StateError('The card painted no fill.');
}

/// The shape of the card's fill: a rounded rect, or a plain one when square.
Object _fillShape(WidgetTester tester) {
  for (final call in _calls(tester)) {
    if (call.method == #drawRRect || call.method == #drawRect) {
      return call.arguments.first as Object;
    }
  }
  throw StateError('The card painted no fill.');
}

/// The corner radius of the fill's shape, or null for square corners.
Radius? _fillRadius(WidgetTester tester) => switch (_fillShape(tester)) {
  final RRect shape => shape.tlRadius,
  _ => null,
};

/// The shape the card clips its content to, or null when it clips none.
Object? _clipShape(WidgetTester tester) {
  for (final call in _calls(tester)) {
    if (call.method == #clipRRect || call.method == #clipRect) {
      return call.arguments.first as Object;
    }
  }
  return null;
}

/// The ring the card paints around its fill, or null when it paints none.
({RRect outer, RRect inner, Color color})? _border(WidgetTester tester) {
  for (final call in _calls(tester)) {
    if (call.method != #drawDRRect) continue;
    return (
      outer: call.arguments[0] as RRect,
      inner: call.arguments[1] as RRect,
      color: call.arguments.whereType<Paint>().single.color,
    );
  }
  return null;
}

/// The color of the border the card paints, or null when it paints none.
Color? _borderColor(WidgetTester tester) => _border(tester)?.color;

/// The card-medium corner radius the card's own theme resolves.
Radius _cardRadius(WidgetTester tester) => Radius.circular(
  tester.element(find.byType(CardLayout)).theme.radius.cardMedium,
);

bool _focused(WidgetTester tester, String label) => isSemantics(isFocused: true)
    .matches(
      tester.getSemantics(find.bySemanticsLabel(label)),
      <dynamic, dynamic>{},
    );

/// A text body on the card's fill, over the page fill of [theme], in the
/// theme's own text color.
Widget _textHost(StratumThemeData theme) => themedHost(
  SizedBox.expand(
    child: ColoredBox(
      color: theme.color.background.defaults.normal,
      child: Center(
        child: _card(
          body: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Card body',
              style: TextStyle(
                fontSize: 16,
                color: theme.color.text.defaults.primary,
              ),
            ),
          ),
        ),
      ),
    ),
  ),
  theme: theme,
);

void main() {
  group('CardLayout', () {
    testWidgets(
      'paints a round card with its fill, outside border, and card corners',
      (tester) async {
        final theme = defaultThemeSet.light;
        await tester.pumpWidget(
          themedHost(_card(type: CardLayoutStyle.round), theme: theme),
        );
        expect(
          _fill(tester),
          isSameColorAs(theme.color.background.defaults.normal),
        );
        expect(_fillRadius(tester), _cardRadius(tester));
        expect(
          _borderColor(tester),
          isSameColorAs(theme.color.border.defaults.normal),
        );
        final fill = _fillShape(tester) as RRect;
        expect(_clipShape(tester), fill);
        final border = _border(tester)!;
        expect(border.inner, fill);
        expect(border.outer, fill.inflate(1));
      },
    );

    testWidgets('a rectangle card draws no border and square corners', (
      tester,
    ) async {
      final theme = defaultThemeSet.light;
      await tester.pumpWidget(
        themedHost(_card(type: CardLayoutStyle.rectangle), theme: theme),
      );
      expect(
        _fill(tester),
        isSameColorAs(theme.color.background.defaults.normal),
      );
      expect(_fillRadius(tester), isNull);
      expect(_clipShape(tester), _fillShape(tester));
      expect(_border(tester), isNull);
    });

    testWidgets('a card with no type draws the round look', (tester) async {
      final theme = defaultThemeSet.light;
      await tester.pumpWidget(themedHost(_card(), theme: theme));
      expect(_fillRadius(tester), _cardRadius(tester));
      expect(
        _borderColor(tester),
        isSameColorAs(theme.color.border.defaults.normal),
      );
    });

    testWidgets(
      'lays out the top slot first, the tab slot next, and the body last',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            _card(top: _slot('Top'), tab: _slot('Tab'), body: _slot('Body')),
          ),
        );
        final top = tester.getRect(find.byKey(const Key('Top')));
        final tab = tester.getRect(find.byKey(const Key('Tab')));
        final body = tester.getRect(find.byKey(const Key('Body')));
        expect(top.bottom, tab.top);
        expect(tab.bottom, body.top);
      },
    );

    testWidgets('a null top or tab takes no space', (tester) async {
      await tester.pumpWidget(themedHost(_card(body: _slot('Body'))));
      final card = tester.getRect(find.byType(CardLayout));
      final body = tester.getRect(find.byKey(const Key('Body')));
      expect(body.top, card.top);
      expect(card.height, body.height);

      await tester.pumpWidget(
        themedHost(_card(top: _slot('Top'), body: _slot('Body'))),
      );
      expect(
        tester.getRect(find.byKey(const Key('Top'))).bottom,
        tester.getRect(find.byKey(const Key('Body'))).top,
      );
    });

    testWidgets("the tab slot fills the card's width", (tester) async {
      await tester.pumpWidget(
        themedHost(
          _card(
            tab: const SizedBox(key: Key('Tab'), height: 40),
            body: const SizedBox(width: 120, height: 40),
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(const Key('Tab'))).width,
        tester.getSize(find.byType(CardLayout)).width,
      );
    });

    testWidgets(
      'screen reader: the card forms one unlabeled group node around its '
      "slots' nodes",
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _card(
              top: _button('Top'),
              tab: _button('Tab'),
              body: _button('Body'),
            ),
          ),
        );
        final group = tester.getSemantics(find.byType(CardLayout));
        expect(group.label, isEmpty);
        expect(group.rect.size, tester.getSize(find.byType(CardLayout)));
        final inside = <String>[];
        group.visitChildren((child) {
          inside.add(child.label);
          return true;
        });
        expect(inside, ['Top', 'Tab', 'Body']);
        handle.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: Tab visits the slot controls top to bottom and '
      'never stops on the card',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _keyboardHost(
            _card(
              top: _button('Top'),
              tab: _button('Tab'),
              body: _button('Body'),
            ),
          ),
        );
        for (final label in ['Top', 'Tab', 'Body']) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_focused(tester, label), isTrue, reason: label);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focused(tester, 'Body'), isFalse);
        handle.dispose();
      },
    );

    testWidgets('reduced motion: the card runs no animation, '
        'so nothing waits on motion settings', (tester) async {
      await tester.pumpWidget(
        themedHost(_card(top: _slot('Top'), body: _slot('Body'))),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets(
      "custom style: a set fill replaces the card's fill and the border "
      "keeps the theme's",
      (tester) async {
        const fill = Color(0xFF123456);
        final theme = defaultThemeSet.light;
        await tester.pumpWidget(
          themedHost(
            _card(style: const WidgetStyle(backgroundColor: fill)),
            theme: theme,
          ),
        );
        expect(_fill(tester), isSameColorAs(fill));
        expect(
          _borderColor(tester),
          isSameColorAs(theme.color.border.defaults.normal),
        );
        expect(_fillRadius(tester), _cardRadius(tester));
      },
    );

    testWidgets(
      'text scale: the card grows with its content at twice the text size '
      'with no overflow',
      (tester) async {
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themedHost(
            _card(top: const Text('Title'), body: const Text('A long body')),
          ),
        );
        await tester.pumpWidget(host(1));
        final normal = tester.getSize(find.byType(CardLayout)).height;
        await tester.pumpWidget(host(2));
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(CardLayout)).height,
          greaterThan(normal),
        );
      },
    );

    testWidgets(
      "contrast and labels: a text child on the card's fill passes text "
      'contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_textHost(defaultThemeSet.light));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      "contrast in every theme: a text child on the card's fill passes in "
      'every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final theme in [
          defaultThemeSet.light,
          defaultThemeSet.dark!,
          defaultThemeSet.highContrastLight!,
          defaultThemeSet.highContrastDark!,
        ]) {
          await tester.pumpWidget(_textHost(theme));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(
        themedHost(_card(), theme: defaultThemeSet.light),
      );
      final light = _fill(tester);
      await tester.pumpWidget(themedHost(_card(), theme: defaultThemeSet.dark));
      expect(_fill(tester), isNot(isSameColorAs(light)));
    });

    testWidgets(
      'right to left: the slots keep their order and the card mirrors its '
      'insets',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            _card(
              top: _slot('Top'),
              body: _slot('Body'),
              style: const WidgetStyle(
                padding: EdgeInsetsDirectional.only(start: 10),
              ),
            ),
            textDirection: TextDirection.rtl,
          ),
        );
        final card = tester.getRect(find.byType(CardLayout));
        final top = tester.getRect(find.byKey(const Key('Top')));
        final body = tester.getRect(find.byKey(const Key('Body')));
        expect(top.bottom, body.top);
        expect(top.right, card.right - 10);
      },
    );

    testWidgets(
      'a card in a scrolling list lays out with no exception and hugs its '
      'content',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            ListView(
              children: [
                _card(body: _slot('First')),
                _card(top: _slot('Top'), body: _slot('Second')),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final cards = find.byType(CardLayout);
        expect(tester.getSize(cards.at(0)).height, 40);
        expect(tester.getSize(cards.at(1)).height, 80);
      },
    );

    testWidgets('a card under an unbounded width lays out with no exception', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _card(top: _slot('Top'), body: _slot('Body')),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CardLayout)).height, 80);
    });

    testWidgets('a card with a set width under an unbounded width keeps its '
        'slots filling it', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _card(
              top: _slot('Top'),
              body: _slot('Body'),
              style: const WidgetStyle(width: 240),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byKey(const Key('Top'))).width, 240);
    });

    testWidgets('a card inside IntrinsicHeight lays out with no exception and '
        'reports its content height', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Center(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _card(top: _slot('Top'), body: _slot('A')),
                  ),
                  Expanded(child: _card(body: _slot('B'))),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final cards = find.byType(CardLayout);
      expect(tester.getSize(cards.at(0)).height, 80);
      expect(tester.getSize(cards.at(1)).height, 80);
    });

    testWidgets("a card in a dialog's intrinsic-width content lays out with "
        'no exception', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Center(
            child: IntrinsicWidth(
              child: _card(top: _slot('Top'), body: _slot('Body')),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CardLayout)).height, 80);
    });

    testWidgets("under an unbounded width the tab slot fills the card's "
        'width', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _card(
              top: const SizedBox(width: 200, height: 40),
              tab: _slot('Tab'),
              body: _slot('Body'),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(const Key('Tab'))).width,
        tester.getSize(find.byType(CardLayout)).width,
      );
    });
  });
}
