import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_test/flutter_test.dart';

/// [child] under a bare [Localizations] for [locale] that holds widgets
/// localizations only.
Widget _localeHost(Locale locale, Widget child) {
  return Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  );
}

/// A widget that records the show menu label [builtInLabelsOf] reads on
/// every build into [labels].
Widget _probe(List<String> labels) {
  return Builder(
    builder: (context) {
      labels.add(builtInLabelsOf(context).showMenuLabel);
      return const SizedBox();
    },
  );
}

void main() {
  group('builtInLabelsFor', () {
    test('th reads the Thai entry', () {
      expect(builtInLabelsFor(const Locale('th')).showMenuLabel, 'แสดงเมนู');
    });

    test('th_TH matches by language and reads the Thai entry', () {
      expect(
        builtInLabelsFor(const Locale('th', 'TH')).showMenuLabel,
        'แสดงเมนู',
      );
    });

    test('en reads the English entry', () {
      expect(builtInLabelsFor(const Locale('en')).showMenuLabel, 'Show menu');
    });

    test('ja, a language the table lacks, reads English', () {
      expect(builtInLabelsFor(const Locale('ja')).showMenuLabel, 'Show menu');
    });

    test('zh_Hant_TW reads English and never throws', () {
      expect(
        builtInLabelsFor(
          const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
            countryCode: 'TW',
          ),
        ).showMenuLabel,
        'Show menu',
      );
    });

    test('an uppercase language code reads the same table', () {
      expect(builtInLabelsFor(const Locale('TH')).showMenuLabel, 'แสดงเมนู');
      expect(
        builtInLabelsFor(const Locale('EN', 'US')).showMenuLabel,
        'Show menu',
      );
    });

    test('an undetermined language reads English', () {
      expect(
        builtInLabelsFor(const Locale.fromSubtags()).showMenuLabel,
        'Show menu',
      );
    });
  });

  group('builtInLabelsOf', () {
    testWidgets('reads the nearest Localizations locale', (tester) async {
      final labels = <String>[];
      await tester.pumpWidget(_localeHost(const Locale('th'), _probe(labels)));

      expect(labels.last, 'แสดงเมนู');
    });

    testWidgets('with no Localizations reads the platform locale', (
      tester,
    ) async {
      tester.platformDispatcher.localeTestValue = const Locale('th', 'TH');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final labels = <String>[];
      await tester.pumpWidget(_probe(labels));

      expect(labels.last, 'แสดงเมนู');
    });

    testWidgets('a locale change rebuilds in the new language', (tester) async {
      final labels = <String>[];
      final probe = _probe(labels);
      await tester.pumpWidget(_localeHost(const Locale('en'), probe));
      await tester.pumpWidget(_localeHost(const Locale('th'), probe));

      expect(labels.first, 'Show menu');
      expect(labels.last, 'แสดงเมนู');
    });

    testWidgets('a locale change to an unsupported language '
        'rebuilds in English', (tester) async {
      final labels = <String>[];
      final probe = _probe(labels);
      await tester.pumpWidget(_localeHost(const Locale('th'), probe));
      await tester.pumpWidget(_localeHost(const Locale('ja'), probe));

      expect(labels.first, 'แสดงเมนู');
      expect(labels.last, 'Show menu');
    });
  });
}
