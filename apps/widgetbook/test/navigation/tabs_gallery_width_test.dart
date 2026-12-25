import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/navigation/tabs_figma_examples.dart';

import '../support/catalog_theme.dart';

const _interFile =
    '../../flutter_stratum_ui/test/fixtures/fonts/InterVariable.ttf';

/// SemiBold alone: the repo has no Medium, and the wider weight keeps a pass
/// true in the app.
const _kanitFile = '../example/assets/google_fonts/kanit/Kanit-SemiBold.ttf';

const _phone = Size(390, 844);
const _desktop = Size(1280, 800);

/// Where the bars the font check reads sit in the gallery.
const _paymentsBar = 6;
const _issuesBar = 10;

/// The label font size of a bar in each window.
const _phoneLabelSize = 16.0;
const _desktopLabelSize = 17.0;

Future<void> _loadFont(String family, String path) {
  final bytes = ByteData.sublistView(File(path).readAsBytesSync());
  return (FontLoader(family)..addFont(Future.value(bytes))).load();
}

Future<void> _pump(
  WidgetTester tester,
  StratumThemeSet themes,
  Locale locale,
  Size window,
) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      locale: locale,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('th')],
      home: StratumThemeApplication(
        themes: themes,
        themeMode: ThemeMode.light,
        child: Scaffold(body: ExampleGallery(examples: verticalTabsExamples)),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

Finder _textIn(Finder bar, String label) =>
    find.descendant(of: bar, matching: find.text(label));

double? _fontSizeOf(WidgetTester tester, Finder text) => tester
    .widget<RichText>(
      find.descendant(of: text, matching: find.byType(RichText)),
    )
    .text
    .style
    ?.fontSize;

/// Fails when a test font did not load: flutter_test then draws each glyph one
/// em wide, and nearly every label wraps. Fails too when a window does not take
/// its text size.
Future<void> _checkFonts(WidgetTester tester, StratumThemeSet themes) async {
  final bars = find.byType(StratumTabs);
  final issues = _textIn(bars.at(_issuesBar), 'Issues');
  await _pump(tester, themes, const Locale('en'), _desktop);
  expect(_fontSizeOf(tester, issues), _desktopLabelSize);
  await _pump(tester, themes, const Locale('en'), _phone);
  expect(_fontSizeOf(tester, issues), _phoneLabelSize);
  expect(tester.getSize(issues).width, inInclusiveRange(44, 54));
  await _pump(tester, themes, const Locale('th'), _phone);
  expect(
    tester.getSize(_textIn(bars.at(_paymentsBar), 'Apple Pay')).width,
    lessThan(110),
  );
}

/// The wrapped labels, and the badges under their label, of [bar] as drawn.
List<String> _breaksOf(WidgetTester tester, Finder bar) {
  final breaks = <String>[];
  for (final item in tester.widget<StratumTabs>(bar).items) {
    final label = _textIn(bar, item.label);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: label, matching: find.byType(RichText)),
    );
    final oneLine = paragraph.getMaxIntrinsicHeight(double.infinity);
    if (paragraph.size.height > oneLine * 1.2) {
      breaks.add('${item.label}: wraps');
    }
    if (_isBadgeUnder(tester, bar, item, label)) {
      breaks.add('${item.label}: badge under label');
    }
  }
  return breaks;
}

bool _isBadgeUnder(
  WidgetTester tester,
  Finder bar,
  StratumTabItem item,
  Finder label,
) {
  final badge = item.badge;
  if (badge == null) return false;
  final drawn = find.descendant(of: bar, matching: find.byWidget(badge));
  return tester.getRect(drawn).top >= tester.getRect(label).bottom;
}

/// Selects each enabled tab of every bar in turn and collects the breaks.
Future<List<String>> _breaksWithAnyTabSelected(WidgetTester tester) async {
  final breaks = <String>[];
  for (final (position, example) in verticalTabsExamples.indexed) {
    final bar = find.byType(StratumTabs).at(position);
    final count = tester.widget<StratumTabs>(bar).items.length;
    for (var index = 0; index < count; index++) {
      final item = tester.widget<StratumTabs>(bar).items[index];
      if (item.disabled) continue;
      await tester.ensureVisible(_textIn(bar, item.label));
      await tester.pump();
      await tester.tap(_textIn(bar, item.label));
      await tester.pump(const Duration(seconds: 1));
      // A tap that lands on a close button drops the tab and keeps the index.
      expect(tester.widget<StratumTabs>(bar).items, hasLength(count));
      expect(tester.widget<StratumTabs>(bar).selectedIndex, index);
      breaks.addAll([
        for (final found in _breaksOf(tester, bar))
          '${example.caption}, ${item.label}, $found',
      ]);
    }
  }
  return breaks;
}

void main() {
  setUpAll(() async {
    await _loadFont('Inter', _interFile);
    await _loadFont('Kanit', _kanitFile);
  });

  for (final locale in const [Locale('en'), Locale('th')]) {
    for (final window in const [_phone, _desktop]) {
      group('$locale at ${window.width.toInt()} px', () {
        testWidgets('a vertical bar wraps no label and drops no badge under '
            'its label, with any tab selected', (tester) async {
          final themes = await loadDefaultThemeSet();
          await _checkFonts(tester, themes);
          await _pump(tester, themes, locale, window);
          expect(find.byType(StratumTabs), findsNWidgets(11));

          expect(await _breaksWithAnyTabSelected(tester), isEmpty);
        });
      });
    }
  }
}
