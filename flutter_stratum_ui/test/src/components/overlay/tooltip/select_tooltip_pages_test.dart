import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart'
    show StratumHighContrastMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart' show defaultThemeSet;

/// The side of the touch target the More button keeps.
const _touchTarget = 48.0;

/// The least contrast an icon keeps against its fill.
const _nonTextContrast = 3.0;

/// The four built-in actions in their order.
const _labels = ['Cut', 'Copy', 'Paste', 'Select all'];

Widget _widget({String? moreLabel, List<String>? presses}) =>
    StratumSelectTooltip(
      onCutPressed: () => presses?.add('cut'),
      onCopyPressed: () => presses?.add('copy'),
      onPastePressed: () => presses?.add('paste'),
      onSelectAllPressed: () => presses?.add('selectAll'),
      moreLabel: moreLabel,
    );

/// A row of one item per label in [labels], each a custom item that adds
/// its label to [presses] when pressed.
Widget _itemsWidget(List<String> labels, {List<String>? presses}) =>
    StratumSelectTooltip.items(
      items: [
        for (final label in labels)
          StratumSelectTooltipItem(
            action: StratumSelectTooltipAction.custom,
            label: label,
            onPressed: () => presses?.add(label),
          ),
      ],
    );

/// [child] under the default themes, at most [maxWidth] wide, in [direction]
/// and [locale], and at [scale] text size.
Widget _host(
  Widget child, {
  double? maxWidth,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
}) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
    child: StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: mode,
      highContrast: highContrast,
      child: Directionality(
        textDirection: direction,
        child: Center(
          child: maxWidth == null
              ? child
              : OverflowBox(maxWidth: maxWidth, child: child),
        ),
      ),
    ),
  ),
);

Finder get _bar => find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      widget.decoration is ShapeDecoration &&
      (widget.decoration as ShapeDecoration).shape is OverlayBubbleBorder,
);

/// The drawn button of [label]; only one on the visible page is hit-testable.
Finder _button(String label) => find
    .ancestor(
      of: find.text(label, skipOffstage: false),
      matching: find.byType(StratumButton, skipOffstage: false),
    )
    .hitTestable();

Finder get _more => find.byType(StratumIconButton).hitTestable();

/// The labels of the buttons on the visible page, in the order read.
List<String> _page(WidgetTester tester, [List<String> labels = _labels]) => [
  for (final label in labels)
    if (_button(label).evaluate().isNotEmpty) label,
];

/// Presses More until the first page shows again, checking on each page that
/// every shown button and More sit inside the bar; returns every label seen.
Future<Set<String>> _everyPageInsideTheBar(
  WidgetTester tester,
  List<String> labels,
) async {
  final seen = <String>{};
  for (var guard = 0; guard <= labels.length; guard++) {
    final page = _page(tester, labels);
    if (page.isNotEmpty && seen.contains(page.first)) break;
    seen.addAll(page);
    final bar = tester.getRect(_bar).inflate(0.5);
    for (final label in page) {
      final button = tester.getRect(_button(label));
      expect(bar.contains(button.topLeft), isTrue, reason: label);
      expect(bar.contains(button.bottomRight), isTrue, reason: label);
    }
    expect(_more, findsOneWidget);
    final more = tester.getRect(_more);
    expect(
      bar.contains(more.topLeft) && bar.contains(more.bottomRight),
      isTrue,
    );
    await tester.tap(_more);
    await tester.pump();
  }
  return seen;
}

/// The width the whole row takes when nothing limits it.
Future<double> _fullWidth(WidgetTester tester) async {
  await tester.pumpWidget(_host(_widget()));
  return tester.getSize(_bar).width;
}

/// Draws the row at one px less than its full width, so it must page.
Future<double> _pumpNarrow(
  WidgetTester tester, {
  TextDirection direction = TextDirection.ltr,
  String? moreLabel,
}) async {
  final cap = await _fullWidth(tester) - 1;
  await tester.pumpWidget(
    _host(
      _widget(moreLabel: moreLabel),
      maxWidth: cap,
      direction: direction,
    ),
  );
  return cap;
}

void main() {
  group('StratumSelectTooltip pages', () {
    testWidgets('narrow row pages: the first actions fill page one inside the '
        'cap, with More last', (tester) async {
      final cap = await _pumpNarrow(tester);
      expect(tester.takeException(), isNull);
      final page = _page(tester);
      expect(page, isNotEmpty);
      expect(page.length, lessThan(_labels.length));
      expect(page, _labels.take(page.length).toList());
      expect(_button(_labels.last), findsNothing);
      expect(_more, findsOneWidget);
      expect(tester.getSize(_bar).width, lessThanOrEqualTo(cap));
      final last = tester.getRect(_button(page.last));
      expect(tester.getRect(_more).left, greaterThan(last.right));
    });

    testWidgets(
      'More cycles the pages and the last page returns to the first',
      (tester) async {
        await _pumpNarrow(tester);
        final first = _page(tester);
        await tester.tap(_more);
        await tester.pump();
        final second = _page(tester);
        expect(second, isNotEmpty);
        expect(second.first, _labels[first.length]);
        expect(second, isNot(contains(first.first)));
        expect(_more, findsOneWidget);
        var guard = 0;
        while (_page(tester).first != first.first && guard++ < _labels.length) {
          await tester.tap(_more);
          await tester.pump();
        }
        expect(_page(tester), first);
      },
    );

    testWidgets('text scale paging: a larger text size pages a row that fit', (
      tester,
    ) async {
      final fit = await _fullWidth(tester);
      await tester.pumpWidget(_host(_widget(), maxWidth: fit));
      expect(_page(tester), _labels);
      expect(_more, findsNothing);
      await tester.pumpWidget(_host(_widget(), maxWidth: fit, scale: 2));
      expect(tester.takeException(), isNull);
      expect(_page(tester).length, lessThan(_labels.length));
      expect(_more, findsOneWidget);
    });

    testWidgets('More is last in right-to-left text: it sits left of every '
        'button', (tester) async {
      await _pumpNarrow(tester, direction: TextDirection.rtl);
      final page = _page(tester);
      expect(page, isNotEmpty);
      expect(page.first, _labels.first);
      final more = tester.getRect(_more);
      for (final label in page) {
        expect(tester.getRect(_button(label)).left, greaterThan(more.right));
      }
      expect(
        tester.getRect(_button(page.first)).right,
        greaterThan(tester.getRect(_button(page.last)).right - 1),
      );
    });

    testWidgets('a row that fits shows no More', (tester) async {
      final fit = await _fullWidth(tester);
      await tester.pumpWidget(_host(_widget(), maxWidth: fit));
      expect(_page(tester), _labels);
      expect(_more, findsNothing);
      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel('More'), findsNothing);
      handle.dispose();
    });

    testWidgets('a button off the page takes no tap and no screen reader '
        'node', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpNarrow(tester);
      expect(find.bySemanticsLabel('Select all'), findsNothing);
      expect(find.bySemanticsLabel('Cut'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('More takes taps up to the touch target and reads one node '
        'that spans it', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpNarrow(tester);
      final bar = tester.getRect(_bar);
      final more = tester.getRect(_more);
      expect(more.top, greaterThan(bar.top - _touchTarget));
      await tester.tapAt(Offset(more.center.dx, bar.top - 4));
      await tester.pump();
      expect(_page(tester), isNot(contains(_labels.first)));
      final node = tester.getSemantics(find.bySemanticsLabel('More'));
      expect(node.rect.width, greaterThanOrEqualTo(_touchTarget));
      expect(node.rect.height, greaterThanOrEqualTo(_touchTarget));
      handle.dispose();
    });

    testWidgets('a button off the page takes no tap in the touch reach above '
        'the bar', (tester) async {
      final presses = <String>[];
      final cap = await _fullWidth(tester) - 1;
      await tester.pumpWidget(_host(_widget(presses: presses), maxWidth: cap));
      await tester.tap(_more);
      await tester.pump();
      final bar = tester.getRect(_bar);
      final target = tester.getRect(_button(_labels.last));
      await tester.tapAt(Offset(target.center.dx, bar.top - 2));
      expect(presses, ['selectAll']);
    });

    testWidgets('a row that fits again and pages once more starts on page '
        'one', (tester) async {
      final fit = await _fullWidth(tester);
      await tester.pumpWidget(_host(_widget(), maxWidth: fit - 1));
      final first = _page(tester);
      await tester.tap(_more);
      await tester.pump();
      expect(_page(tester), isNot(first));
      await tester.pumpWidget(_host(_widget(), maxWidth: fit));
      expect(_more, findsNothing);
      await tester.pumpWidget(_host(_widget(), maxWidth: fit - 1));
      expect(_page(tester), first);
    });

    testWidgets('screen reader: More reads as an enabled button named More '
        'that takes a tap', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpNarrow(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('More')),
        matchesSemantics(
          label: 'More',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: the More icon holds the non-text '
        'contrast minimum on the tooltip fill', (tester) async {
      for (final (mode, highContrast) in [
        (ThemeMode.light, StratumHighContrastMode.off),
        (ThemeMode.dark, StratumHighContrastMode.off),
        (ThemeMode.light, StratumHighContrastMode.on),
        (ThemeMode.dark, StratumHighContrastMode.on),
      ]) {
        final cap = await _fullWidth(tester) - 1;
        await tester.pumpWidget(
          _host(
            _widget(),
            maxWidth: cap,
            mode: mode,
            highContrast: highContrast,
          ),
        );
        final fill =
            (tester.widget<DecoratedBox>(_bar).decoration as ShapeDecoration)
                .color!;
        final icon = tester.widget<Icon>(
          find.descendant(of: _more, matching: find.byType(Icon)),
        );
        final glyph = Color.alphaBlend(icon.color!, fill);
        final (high, low) = glyph.computeLuminance() > fill.computeLuminance()
            ? (glyph.computeLuminance(), fill.computeLuminance())
            : (fill.computeLuminance(), glyph.computeLuminance());
        expect(
          (high + 0.05) / (low + 0.05),
          greaterThanOrEqualTo(_nonTextContrast),
          reason: '${mode.name}, high contrast ${highContrast.name}',
        );
      }
    });

    testWidgets('moreLabel replaces the More name, and the built-in label '
        'names it otherwise', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpNarrow(tester);
      expect(find.bySemanticsLabel('More'), findsOneWidget);
      await _pumpNarrow(tester, moreLabel: 'Further');
      expect(find.bySemanticsLabel('Further'), findsOneWidget);
      expect(find.bySemanticsLabel('More'), findsNothing);
      handle.dispose();
    });

    final thai = lookupStratumLabels(const Locale('th'));
    for (final (name, locale, scale, labels) in [
      (
        'a long custom label',
        const Locale('en'),
        1.0,
        [
          'Translate the whole selection with the translation service',
          'Cut',
          'Copy',
        ],
      ),
      (
        'Thai labels at twice the text size',
        const Locale('th'),
        2.0,
        [
          'แปลข้อความที่เลือกทั้งหมดด้วยบริการแปลภาษา',
          thai.cutLabel,
          thai.copyLabel,
          thai.pasteLabel,
          thai.selectAllLabel,
        ],
      ),
    ]) {
      testWidgets('an action wider than the row: with $name every action '
          'stays inside the bar and More reaches every page', (tester) async {
        await tester.pumpWidget(
          _host(
            _itemsWidget(labels),
            maxWidth: 200,
            locale: locale,
            scale: scale,
          ),
        );
        expect(tester.takeException(), isNull);
        final seen = await _everyPageInsideTheBar(tester, labels);
        expect(tester.takeException(), isNull);
        expect(seen, labels.toSet());
      });
    }

    testWidgets('three pages: More steps through each page in turn and back '
        'to the first', (tester) async {
      const labels = ['One action', 'Two action', 'Three action'];
      await tester.pumpWidget(_host(_itemsWidget(labels), maxWidth: 150));
      final pages = <List<String>>[];
      for (var i = 0; i < 4; i++) {
        pages.add(_page(tester, labels));
        await tester.tap(_more);
        await tester.pump();
      }
      expect(pages, [
        ['One action'],
        ['Two action'],
        ['Three action'],
        ['One action'],
      ]);
    });

    testWidgets('neighbouring narrow buttons at a small text size: a tap in '
        'the reach of both runs the nearer one', (tester) async {
      final presses = <String>[];
      await tester.pumpWidget(
        _host(_itemsWidget(const ['i', 'l'], presses: presses), scale: 0.85),
      );
      final a = tester.getRect(_button('i'));
      final b = tester.getRect(_button('l'));
      final reachA = (_touchTarget - a.width) / 2;
      final reachB = (_touchTarget - b.width) / 2;
      expect(reachA + reachB, greaterThan(b.left - a.right), reason: '$a $b');
      // Inside both reaches, nearer A's drawn edge than B's: halfway from
      // where B's reach starts to the middle of the space between them.
      final x =
          (math.max(b.left - reachB, a.right) + (a.right + b.left) / 2) / 2;
      expect(x - a.right, lessThan(b.left - x));
      await tester.tapAt(Offset(x, a.center.dy));
      await tester.tapAt(Offset(x, tester.getRect(_bar).top - 2));
      await tester.tapAt(Offset(b.left - 0.5, a.center.dy));
      expect(presses, ['i', 'i', 'l']);
    });

    testWidgets('the list never pages', (tester) async {
      final fit = await _fullWidth(tester);
      await tester.pumpWidget(
        _host(
          StratumSelectTooltip(
            layout: StratumSelectTooltipLayout.vertical,
            tailSide: null,
            onCutPressed: () {},
            onCopyPressed: () {},
            onPastePressed: () {},
            onSelectAllPressed: () {},
          ),
          maxWidth: fit,
        ),
      );
      expect(find.byIcon(PhosphorIconsRegular.dotsThree), findsNothing);
      for (final label in _labels) {
        expect(find.text(label), findsOneWidget);
      }
    });
  });
}
