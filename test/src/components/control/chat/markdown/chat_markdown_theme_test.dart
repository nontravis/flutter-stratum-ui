import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../common/fakes/fake_stratum_theme.dart';
import 'chat_markdown_host.dart';

const String _document =
    '# Release notes\n\n'
    'A paragraph with `inline code` and a [link](https://example.com).\n\n'
    '> A quoted line.\n\n'
    '| name | value |\n'
    '|------|-------|\n'
    '| one  | 1     |\n\n'
    '- first item\n'
    '- second item\n\n'
    'A claim [2] and a note[^1].\n\n'
    '[2]: https://example.com\n\n'
    '[^1]: The footnote.\n\n'
    '```dart\n'
    'final answer = 42;\n'
    '```\n';

final Map<String, StratumThemeData> _themes = {
  'dark': defaultThemeSet.dark!,
  'high contrast light': defaultThemeSet.highContrastLight!,
  'high contrast dark': defaultThemeSet.highContrastDark!,
};

Color _tableBorder(WidgetTester tester) =>
    tester.widget<Table>(find.byType(Table)).border!.top.color;

/// The bar color of the block quote; its painter is the package's own, so the
/// color is read by name.
Color _quoteBar(WidgetTester tester) {
  final painters = tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.foregroundPainter)
      .where((p) => p.runtimeType.toString() == 'BlockQuotePainter');
  expect(painters, hasLength(1));
  return (painters.single! as dynamic).color as Color;
}

void main() {
  group('ChatMarkdown colors', () {
    for (final entry in _themes.entries) {
      testWidgets('${entry.key}: table border and block quote bar come from '
          'the Stratum theme, and text meets 4.5:1 contrast', (tester) async {
        tallView(tester);
        final handle = tester.ensureSemantics();
        final theme = entry.value;
        await tester.pumpWidget(
          markdownHost(
            ChatMarkdown(
              text: _document,
              onCopyPressed: (_) {},
              onLinkOpened: (_) {},
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();

        expect(_tableBorder(tester), theme.color.border.defaults.normal);
        expect(_quoteBar(tester), theme.color.border.defaults.contrast);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  });

  group('ChatMarkdown dark mode and ambient theme', () {
    /// A Material theme whose every color is a loud one no token holds.
    final wrong = ThemeData(
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFFF00FF),
        onSurface: Color(0xFFFF00FF),
        onSurfaceVariant: Color(0xFFFF00FF),
        outline: Color(0xFFFF00FF),
        surfaceContainerHighest: Color(0xFFFF00FF),
        onInverseSurface: Color(0xFFFF00FF),
      ),
    );

    Color footnoteColor(WidgetTester tester) => tester
        .widgetList<Text>(find.text('1'))
        .map((text) => text.style?.color)
        .whereType<Color>()
        .first;

    Color sourceChip(WidgetTester tester) => tester
        .widget<Material>(
          find
              .ancestor(of: find.text('2'), matching: find.byType(Material))
              .first,
        )
        .color!;

    testWidgets('dark mode: elements take the dark theme tokens and text '
        'meets 4.5:1 contrast', (tester) async {
      tallView(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        markdownHost(
          const ChatMarkdown(text: _document),
          themes: defaultThemeSet,
          themeMode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();

      final dark = defaultThemeSet.dark!;
      expect(_tableBorder(tester), dark.color.border.defaults.normal);
      expect(_quoteBar(tester), dark.color.border.defaults.contrast);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    for (final entry in _themes.entries) {
      testWidgets('${entry.key}: a Material theme the app did not build '
          'from tokens changes no color of the markdown', (tester) async {
        tallView(tester);
        final theme = entry.value;
        await tester.pumpWidget(
          markdownHost(
            const ChatMarkdown(text: _document),
            theme: theme,
            ambient: wrong,
          ),
        );
        await tester.pumpAndSettle();

        expect(_tableBorder(tester), theme.color.border.defaults.normal);
        expect(_quoteBar(tester), theme.color.border.defaults.contrast);
        expect(footnoteColor(tester), theme.color.text.color.brand);
        expect(
          sourceChip(tester),
          theme.color.background.defaults.surfaceStrong,
        );
      });
    }
  });
}
