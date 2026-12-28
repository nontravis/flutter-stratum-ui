import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_format.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/rolling_number.dart';
import 'package:flutter_stratum_ui/src/extensions/reduce_motion_scope.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

final Duration _rollTime = fakeTheme.animation.normal.duration!;

/// The first moment past the end of a roll.
final Duration _pastRoll = _rollTime + const Duration(milliseconds: 1);

Finder get _subject => find.byType(StratumNumberText);

Finder get _line =>
    find.descendant(of: _subject, matching: find.byType(RichText)).first;

Finder get _rollingDigits => find.byType(RollingDigit);

/// The digits on the move, each new one with the one it replaces.
List<(String, String?)> _rolling(WidgetTester tester) => [
  for (final digit in tester.widgetList<RollingDigit>(_rollingDigits))
    (digit.digit, digit.replacedDigit),
];

/// The text that stands still.
String _still(WidgetTester tester) =>
    tester.widget<RichText>(_line).text.toPlainText(includePlaceholders: false);

Widget _host(num? value, {bool isRolling = true}) =>
    themedHost(StratumNumberText(value, isRolling: isRolling));

Widget _inLocale(Locale locale, Widget child) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

NumberTextParts _parts(
  num value, {
  bool isCompact = false,
  String language = 'en',
}) => numberTextPartsOf(value, locale: Locale(language), isCompact: isCompact)!;

double _baselineOf(WidgetTester tester) {
  final line = tester.renderObject<RenderParagraph>(_line);
  return line.getDryBaseline(line.constraints, TextBaseline.alphabetic)!;
}

void main() {
  group('the changed digits', () {
    for (final (name, previous, next, changed) in [
      (
        'every digit from 199 to 200',
        _parts(199),
        _parts(200),
        {0: '1', 1: '9', 2: '9'},
      ),
      (
        'a digit with no old one from 99 to 100',
        _parts(99),
        _parts(100),
        {0: null, 1: '9', 2: '9'},
      ),
      ('one decimal from 1.20 to 1.25', _parts(1.2), _parts(1.25), {3: '0'}),
      (
        'no group mark, and the places past it, from 999 to 1,999',
        _parts(999),
        _parts(1999),
        {0: null},
      ),
      (
        'the ones that stay when a number loses a place',
        _parts(1005),
        _parts(995),
        {0: '0', 1: '0'},
      ),
      ('none under another sign', _parts(5), _parts(-5), <int, String?>{}),
      (
        'each digit with no old one under another short unit',
        _parts(1200, isCompact: true),
        _parts(1200000, isCompact: true),
        {0: null, 2: null},
      ),
      (
        'each digit with no old one under a new unit before the digits',
        _parts(5, isCompact: true, language: 'sw'),
        _parts(5000, isCompact: true, language: 'sw'),
        {'elfu '.length: null},
      ),
    ]) {
      test('are $name', () => expect(changedDigits(previous, next), changed));
    }
  });

  testWidgets('a changed digit rolls and the others stand still', (
    tester,
  ) async {
    await tester.pumpWidget(_host(1234.5));
    await tester.pumpWidget(_host(1254.5));

    expect(_rolling(tester), [('5', '3')]);
    expect(_still(tester), '1,24.50');

    await tester.pump(_pastRoll);
    await tester.pump();
    expect(_rollingDigits, findsNothing);
    expect(_still(tester), '1,254.50');
  });

  for (final (name, next, digit, replaced, side) in [
    ('from below when the number grows', 7, '7', '5', 1),
    ('from above when it falls', 3, '3', '5', -1),
  ]) {
    testWidgets('the new digit comes $name', (tester) async {
      await tester.pumpWidget(_host(5));
      await tester.pumpWidget(_host(next));
      final line = tester.getRect(_rollingDigits);
      final arriving = find.text(digit);
      final leaving = find.text(replaced);
      expect(tester.getRect(leaving), line);
      expect(tester.getRect(arriving), line.translate(0, side * line.height));

      await tester.pump(_rollTime ~/ 4);
      final moved = side * line.height * Curves.easeInOutSine.transform(0.25);
      expect(
        tester.getTopLeft(leaving).dy,
        moreOrLessEquals(line.top - moved, epsilon: 0.01),
      );
      expect(
        tester.getTopLeft(arriving).dy,
        moreOrLessEquals(line.top + side * line.height - moved, epsilon: 0.01),
      );
      expect(
        find.ancestor(of: arriving, matching: find.byType(ClipRect)).first,
        paints..clipRect(),
      );
    });
  }

  for (final (name, fontSize, scale, isMono, width) in [
    ('size 56', FontSize.s56, 1.0, false, null),
    ('size 16', FontSize.s16, 1.0, false, null),
    ('size 10 in mono', FontSize.s10, 1.0, true, null),
    ('text scale 1.3', FontSize.s18, 1.3, false, null),
    ('text scale 2', FontSize.s16, 2.0, false, null),
    ('too little room', FontSize.s36, 1.0, false, 60.0),
  ]) {
    testWidgets('a rolling number takes its final room and baseline from the '
        'first frame: $name', (tester) async {
      Widget host(num value) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(
          SizedBox(
            width: width,
            child: StratumNumberText(
              value,
              isRolling: true,
              prefix: '฿',
              fontSize: fontSize,
              isMono: isMono,
            ),
          ),
        ),
      );
      await tester.pumpWidget(host(99.12));
      await tester.pumpWidget(host(12345.67));
      expect(_rollingDigits, findsNWidgets(7));
      final line = tester.getRect(_line);
      for (final element in _rollingDigits.evaluate()) {
        final digit = tester.getRect(find.byWidget(element.widget));
        // A scaled line rounds its edges to whole pixels; a digit does not.
        expect(digit.top, moreOrLessEquals(line.top, epsilon: 1));
        expect(digit.bottom, moreOrLessEquals(line.bottom, epsilon: 1));
      }
      final size = tester.getSize(_subject);
      final baseline = _baselineOf(tester);

      await tester.pumpAndSettle();

      expect(_rollingDigits, findsNothing);
      expect(size, within(distance: 0.01, from: tester.getSize(_subject)));
      expect(baseline, moreOrLessEquals(_baselineOf(tester), epsilon: 0.01));
    });
  }

  testWidgets('right-to-left digits keep their order while one rolls', (
    tester,
  ) async {
    Widget host(num value) => themedHost(
      _inLocale(
        const Locale('ar', 'EG'),
        StratumNumberText(value, isRolling: true, decimals: 0),
      ),
    );
    await tester.pumpWidget(host(123));
    await tester.pumpWidget(host(153));
    expect(_rolling(tester), [('٥', '٢')]);

    final line = tester.renderObject<RenderParagraph>(_line);
    final text = line.text.toPlainText();
    double leftOf(String digit) {
      final start = text.indexOf(digit);
      final box = line
          .getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: start + 1),
          )
          .single;
      return line.localToGlobal(Offset(box.left, 0)).dx;
    }

    final rolling = tester.getTopLeft(_rollingDigits).dx;
    expect(leftOf('١'), lessThan(rolling));
    expect(rolling, lessThan(leftOf('٣')));
  });

  testWidgets('the first value never rolls', (tester) async {
    await tester.pumpWidget(_host(1234.5));

    expect(_rollingDigits, findsNothing);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  for (final (name, other) in [
    ('hidden', const StratumNumberText(5, isRolling: true, isHidden: true)),
    ('loading', const StratumNumberText(5, isRolling: true, loading: true)),
    ('missing', const StratumNumberText(null, isRolling: true)),
  ]) {
    testWidgets('a change of state never rolls: $name, then shown', (
      tester,
    ) async {
      await tester.pumpWidget(_host(1));

      await tester.pumpWidget(themedHost(other));
      expect(_rollingDigits, findsNothing);

      await tester.pumpWidget(_host(9));
      expect(_rollingDigits, findsNothing);
      expect(_still(tester), '9.00');
    });
  }

  testWidgets('a change of locale, decimals, size, or color never rolls', (
    tester,
  ) async {
    for (final (locale, number) in [
      (const Locale('en'), const StratumNumberText(1234.567, isRolling: true)),
      (
        const Locale('ar', 'EG'),
        const StratumNumberText(1234.567, isRolling: true),
      ),
      (
        const Locale('en'),
        const StratumNumberText(1234.567, isRolling: true, decimals: 1),
      ),
      (
        const Locale('en'),
        const StratumNumberText(
          1234.567,
          isRolling: true,
          fontSize: FontSize.s36,
          textColor: StratumNumberTextColor.secondary,
        ),
      ),
    ]) {
      await tester.pumpWidget(themedHost(_inLocale(locale, number)));
      await tester.pump();
      expect(_rollingDigits, findsNothing);
    }
  });

  testWidgets('a new value written with other decimals rolls only the digits '
      'the value changed', (tester) async {
    await tester.pumpWidget(_host(1.25));
    await tester.pumpWidget(
      themedHost(const StratumNumberText(1.35, isRolling: true, decimals: 3)),
    );

    expect(_rolling(tester), [('3', '2')]);
  });

  testWidgets('hiding a number while it rolls leaves no digit on screen', (
    tester,
  ) async {
    await tester.pumpWidget(_host(1234.5));
    await tester.pumpWidget(_host(5678.9));
    await tester.pump(_rollTime ~/ 2);
    expect(_rollingDigits, findsWidgets);

    await tester.pumpWidget(
      themedHost(
        const StratumNumberText(5678.9, isRolling: true, isHidden: true),
      ),
    );
    await tester.pump();

    final shown = [
      for (final text in tester.widgetList<RichText>(find.byType(RichText)))
        text.text.toPlainText(),
    ];
    expect(shown, ['••••']);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a second change during a roll ends on the last value', (
    tester,
  ) async {
    await tester.pumpWidget(_host(10));
    await tester.pumpWidget(_host(25));
    await tester.pump(_rollTime ~/ 2);
    await tester.pumpWidget(_host(27));
    expect(_rolling(tester), [('7', '5')]);

    // The first roll would have ended here.
    await tester.pump(_rollTime * 0.75);
    expect(_rollingDigits, findsOneWidget);

    await tester.pumpAndSettle();
    expect(_rollingDigits, findsNothing);
    expect(_still(tester), '27.00');
  });

  testWidgets('a rebuild with a value that shows the same lets a roll end', (
    tester,
  ) async {
    await tester.pumpWidget(_host(1));
    await tester.pumpWidget(_host(2));
    await tester.pump(_rollTime ~/ 2);
    await tester.pumpWidget(_host(2.0001));
    expect(_rolling(tester), [('2', '1')]);

    await tester.pump(_pastRoll - _rollTime ~/ 2);
    await tester.pump();
    expect(_rollingDigits, findsNothing);
  });

  group('reduced motion:', () {
    for (final (source, app, platform) in [
      ('the app', true, false),
      ('the platform', false, true),
    ]) {
      testWidgets('shows the new value at once, asked by '
          '$source', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host(num value) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(value),
        );
        await tester.pumpWidget(host(1));
        await tester.pumpWidget(host(2));

        expect(_rollingDigits, findsNothing);
        expect(_still(tester), '2.00');
        expect(tester.binding.hasScheduledFrame, isFalse);
      });
    }

    testWidgets('asked for during a roll ends it at once', (tester) async {
      Widget host(num value, {required bool isReduced}) =>
          ReduceMotionScope(reduceMotion: isReduced, child: _host(value));
      await tester.pumpWidget(host(1, isReduced: false));
      await tester.pumpWidget(host(2, isReduced: false));
      expect(_rollingDigits, findsOneWidget);

      await tester.pumpWidget(host(2, isReduced: true));
      await tester.pump();

      expect(_rollingDigits, findsNothing);
      expect(_still(tester), '2.00');
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  testWidgets('rolling is off by default', (tester) async {
    await tester.pumpWidget(themedHost(const StratumNumberText(1)));
    await tester.pumpWidget(themedHost(const StratumNumberText(2)));

    expect(_rollingDigits, findsNothing);
    expect(_still(tester), '2.00');
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a rebuild with the same value writes no number again', (
    tester,
  ) async {
    var writeCount = 0;
    Widget host(num value) => themedHost(
      RollingNumber(
        value: value,
        partsOf: (value) {
          writeCount++;
          return _parts(value);
        },
        builder: (context, roll) => const SizedBox.shrink(),
      ),
    );
    await tester.pumpWidget(host(1));
    await tester.pumpWidget(host(1));
    expect(writeCount, 0);

    await tester.pumpWidget(host(2));
    expect(writeCount, greaterThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('no frame is scheduled at rest', (tester) async {
    await tester.pumpWidget(_host(1));
    await tester.pumpWidget(_host(2));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pump(_pastRoll);
    await tester.pump();

    expect(_rollingDigits, findsNothing);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('screen reader: the new value is heard from the first frame, '
      'with no live region', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(1234.5));
    await tester.pumpWidget(_host(1254.5));
    expect(_rollingDigits, findsOneWidget);

    expect(
      tester.getSemantics(find.bySemanticsLabel('1,254.50')),
      matchesSemantics(label: '1,254.50'),
    );
    expect(find.semantics.byLabel(RegExp(r'^.$')), findsNothing);
    handle.dispose();
  });
}
