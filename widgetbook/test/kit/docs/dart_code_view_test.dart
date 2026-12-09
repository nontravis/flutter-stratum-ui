// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk;
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/dart_code_view.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_contrast.dart';
import 'package:syntax_highlight/syntax_highlight.dart';

import '../../support/catalog_theme.dart';
import '../../support/knob_probe.dart';

const _code = "const a = 'x';";

/// Code that touches every kind of token the Dart grammar scopes: class
/// names, strings, numbers, a comment, modifiers, control keywords, an
/// annotation, constants, nested brackets, and a bracket with no opener.
const _sample = '''
// A comment
@override
final class Demo extends Base {
  const Demo(this.count);
  final int count = 42;
  final String name = 'x \$count';
  bool run() {
    if (count > 3.14 && name != null) {
      return await Future.value(true);
    }
    ColumnLayout(children: [Text((((((("deep")))))))]);
    return false;
  }
}
)''';

/// The color of the first leaf span of [root] whose text is [text].
Color? _colorIn(InlineSpan root, String text) {
  Color? found;
  root.visitChildren((span) {
    if (found == null && span is TextSpan && span.text == text) {
      found = span.style?.color;
    }
    return true;
  });
  return found;
}

InlineSpan _shownSpan(WidgetTester tester) =>
    tester.widget<SelectableText>(find.byType(SelectableText)).textSpan!;

/// The color of the first leaf span of the shown code whose text is [text].
Color? _colorOf(WidgetTester tester, String text) =>
    _colorIn(_shownSpan(tester), text);

/// The [_code] spans the highlighter package builds in each theme, loaded
/// before any test: assets first read inside a test's fake zone would leave
/// a cached future that later tests hang on.
final _packageSpans = <Brightness, InlineSpan>{};

Future<void> _loadPackageSpans() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await Highlighter.initialize(const ['dart']);
  for (final brightness in Brightness.values) {
    final theme = await HighlighterTheme.loadForBrightness(brightness);
    _packageSpans[brightness] = Highlighter(
      language: 'dart',
      theme: theme,
    ).highlight(_code);
  }
}

Color? _packageColor(Brightness brightness, String text) =>
    _colorIn(_packageSpans[brightness]!, text);

/// The package's color of [text] in a [brightness] pane, moved to read on
/// that pane's code surface as the view moves it.
Color? _themeColor(Brightness brightness, String text) {
  final color = _packageColor(brightness, text);
  final surface = sdk.ThemeData(brightness: brightness)
      .colorScheme
      .surfaceContainerHighest;
  return color == null ? null : readableOn(color, surface);
}

/// Whether the shown code carries theme spans, not one plain text run.
bool _isHighlighted(WidgetTester tester, [String code = _code]) =>
    _shownSpan(tester).toPlainText() == code &&
    ((_shownSpan(tester) as TextSpan).children?.isNotEmpty ?? false);

/// Waits, in real time, until the shown code is highlighted.
Future<void> _settle(WidgetTester tester, [String code = _code]) async {
  for (var i = 0; i < 100 && !_isHighlighted(tester, code); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

Widget _view(Brightness brightness, {Widget? above}) => probeApp(
  child: sdk.Theme(
    data: sdk.ThemeData(brightness: brightness),
    child: above ?? const DartCodeView(_code),
  ),
);

/// The color each visible leaf of [span] draws in: its own, or the nearest
/// ancestor's, or [inherited].
List<(String, Color)> _leafColors(InlineSpan span, Color inherited) {
  if (span is! TextSpan) return const [];
  final color = span.style?.color ?? inherited;
  final text = span.text;
  return [
    if (text != null && text.trim().isNotEmpty) (text, color),
    for (final child in span.children ?? const <InlineSpan>[])
      ..._leafColors(child, color),
  ];
}

Future<void> _pumpUnderPane(WidgetTester tester, Brightness brightness) async {
  await tester.pumpWidget(_view(brightness));
  await _settle(tester);
}

void main() {
  setUpAll(_loadPackageSpans);
  setUp(resetDartCodeViewCache);

  testWidgets('the plain code shows before the theme lands', (tester) async {
    await tester.pumpWidget(_view(Brightness.light));

    final shown = _shownSpan(tester);
    expect(shown.toPlainText(), _code);
    expect((shown as TextSpan).style?.fontFamily, 'monospace');
    await _settle(tester);
    expect(_isHighlighted(tester), isTrue);
  });

  testWidgets('code under a light pane takes the light theme', (tester) async {
    await _pumpUnderPane(tester, Brightness.light);

    final keyword = _themeColor(Brightness.light, 'const');
    final string = _themeColor(Brightness.light, "'x'");
    expect(_colorOf(tester, 'const'), isNotNull);
    expect(_colorOf(tester, 'const'), keyword);
    expect(_colorOf(tester, "'x'"), string);
    expect(keyword, isNot(string));
  });

  testWidgets('code under a dark pane takes the dark theme', (tester) async {
    await _pumpUnderPane(tester, Brightness.dark);

    final keyword = _themeColor(Brightness.dark, 'const');
    final string = _themeColor(Brightness.dark, "'x'");
    final lightKeyword = _themeColor(Brightness.light, 'const');
    expect(_colorOf(tester, 'const'), isNotNull);
    expect(_colorOf(tester, 'const'), keyword);
    expect(_colorOf(tester, "'x'"), string);
    expect(keyword, isNot(lightKeyword));
  });

  for (final (brightness, surface) in [
    (Brightness.light, const Color(0xFFDFE2EB)),
    (Brightness.dark, const Color(0xFF43474E)),
  ]) {
    testWidgets('every token reads at 4.5:1 or more on a ${brightness.name} '
        'pane code surface', (tester) async {
      final scheme = sdk.ColorScheme.fromSeed(
        seedColor: const Color(0xFF0060A7),
        brightness: brightness,
      ).copyWith(surfaceContainerHighest: surface);
      await tester.pumpWidget(
        probeApp(
          child: sdk.Theme(
            data: sdk.ThemeData(colorScheme: scheme),
            child: const DartCodeView(_sample),
          ),
        ),
      );
      await _settle(tester, _sample);

      expect(_isHighlighted(tester, _sample), isTrue);
      final leaves = _leafColors(_shownSpan(tester), scheme.onSurface);
      expect(leaves.length, greaterThan(40));
      expect({for (final (_, color) in leaves) color}.length, greaterThan(4));
      for (final (text, color) in leaves) {
        expect(
          contrastRatio(color, surface),
          greaterThanOrEqualTo(docsMinContrast),
          reason: '"$text" in $color on $surface',
        );
      }
    });
  }

  testWidgets('a pane that turns dark recolors the same view', (tester) async {
    await _pumpUnderPane(tester, Brightness.light);
    final light = _colorOf(tester, 'const');
    await _pumpUnderPane(tester, Brightness.dark);

    expect(_colorOf(tester, 'const'), isNotNull);
    expect(_colorOf(tester, 'const'), isNot(light));
  });

  testWidgets('the toolbar mode never changes the code colors', (tester) async {
    await _pumpUnderPane(tester, Brightness.light);
    final plain = _colorOf(tester, 'const');
    final themes = await tester.runAsync(loadDefaultThemeSet);
    await tester.pumpWidget(
      _view(
        Brightness.light,
        above: StratumThemeApplication(
          themes: themes!,
          themeMode: ThemeMode.dark,
          child: const DartCodeView(_code),
        ),
      ),
    );
    await _settle(tester);

    expect(_colorOf(tester, 'const'), isNotNull);
    expect(_colorOf(tester, 'const'), plain);
  });

  testWidgets('a failed load leaves the code plain and the next view retries', (
    tester,
  ) async {
    final load = highlighterThemeLoader;
    var calls = 0;
    highlighterThemeLoader = (brightness) async {
      calls++;
      if (calls == 1) throw StateError('asset fetch failed');
      return load(brightness);
    };

    await tester.pumpWidget(_view(Brightness.light));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(_isHighlighted(tester), isFalse);
    expect(_shownSpan(tester).toPlainText(), _code);

    await tester.pumpWidget(const SizedBox());
    await _pumpUnderPane(tester, Brightness.light);

    expect(calls, 2);
    expect(_isHighlighted(tester), isTrue);
  });

  testWidgets(
    'a failed grammar load is forgotten so the next view retries it',
    (tester) async {
      var grammarLoads = 0;
      highlighterGrammarLoader = () async {
        grammarLoads++;
        if (grammarLoads == 1) throw StateError('grammar fetch failed');
      };

      await tester.pumpWidget(_view(Brightness.light));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(_isHighlighted(tester), isFalse);

      await tester.pumpWidget(const SizedBox());
      await _pumpUnderPane(tester, Brightness.light);

      expect(grammarLoads, 2);
      expect(_isHighlighted(tester), isTrue);
    },
  );

  testWidgets('a load that keeps failing is logged once, with its error', (
    tester,
  ) async {
    final logged = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logged.add(message ?? '');
    addTearDown(() => debugPrint = original);
    highlighterThemeLoader = (_) async =>
        throw StateError('asset fetch failed');

    for (var view = 0; view < 3; view++) {
      await tester.pumpWidget(_view(Brightness.light));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
    }

    expect(logged, hasLength(1));
    expect(logged.single, contains('asset fetch failed'));
  });
}
