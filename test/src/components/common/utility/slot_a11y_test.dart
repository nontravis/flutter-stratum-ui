import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';

const _slotPurple = Color(0xFF9747FF);

void main() {
  group('StratumSlot accessibility', () {
    testWidgets('screen reader: the node reads ❖ and the name as text with '
        'no focus, tap, or state flag', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(const StratumSlot(name: 'Avatar')));

      try {
        expect(
          tester.getSemantics(find.text('❖ Avatar')),
          matchesSemantics(label: '❖ Avatar'),
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('screen reader: with no name the node reads ❖ Slot', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(const StratumSlot()));

      try {
        expect(
          tester.getSemantics(find.text('❖ Slot')),
          matchesSemantics(label: '❖ Slot'),
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('text scale: the widget renders at twice the text size with '
        'no overflow and the label wraps inside the content width', (
      tester,
    ) async {
      const name = 'A long placeholder name that needs several lines';
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(
          const SizedBox(width: 200, child: StratumSlot(name: name)),
        ),
      );

      await tester.pumpWidget(host(1));
      final normalHeight = tester.getSize(find.text('❖ $name')).height;

      await tester.pumpWidget(host(2));
      final scaled = tester.getSize(find.text('❖ $name'));
      final options =
          tester.widget<DottedBorder>(find.byType(DottedBorder)).options
              as RoundedRectDottedBorderOptions;
      final contentWidth =
          tester.getSize(find.byType(DottedBorder)).width -
          options.padding.horizontal;

      expect(tester.takeException(), isNull);
      expect(scaled.width, lessThanOrEqualTo(contentWidth));
      expect(scaled.height, greaterThan(normalHeight));
    });

    testWidgets('text scale: a width and height the caller sets stay fixed '
        'at twice the text size', (tester) async {
      const name = 'A long placeholder name that needs several lines';
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            const StratumSlot(name: name, width: 160, height: 120),
          ),
        ),
      );

      final options =
          tester.widget<DottedBorder>(find.byType(DottedBorder)).options
              as RoundedRectDottedBorderOptions;
      final border = tester.getSize(find.byType(DottedBorder));

      expect(tester.takeException(), isNull);
      expect(border.width, 160 + options.padding.horizontal);
      expect(border.height, 120 + options.padding.vertical);
      expect(
        tester.getSize(find.text('❖ $name')).width,
        lessThanOrEqualTo(160),
      );
    });

    testWidgets('contrast in every theme: text and outline take the fixed '
        'purple, never a theme token', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark!,
        defaultThemeSet.highContrastLight!,
        defaultThemeSet.highContrastDark!,
      ];

      for (final theme in themes) {
        await tester.pumpWidget(themedHost(const StratumSlot(), theme: theme));

        final text = tester.widget<Text>(find.text('❖ Slot'));
        final border = tester.widget<DottedBorder>(find.byType(DottedBorder));
        expect(text.style?.color, _slotPurple);
        expect(border.options.color, _slotPurple);
      }
    });
  });
}
