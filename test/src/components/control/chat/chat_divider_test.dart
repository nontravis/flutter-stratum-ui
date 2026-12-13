import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_divider/stratum_chat_divider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_divider.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

final DateTime _now = DateTime(2026, 12, 13, 9, 30);
final DateTime _today = DateTime(2026, 12, 13, 0, 5);
final DateTime _yesterday = DateTime(2026, 12, 12, 23, 50);
final DateTime _older = DateTime(2026, 12, 10, 12);

const Locale _thai = Locale('th');

Widget _divider({
  DateTime? day,
  bool showDivider = true,
  String? label,
  StratumChatDividerCustomStyle? customStyle,
}) => StratumChatDivider(
  day: day ?? _today,
  now: _now,
  showDivider: showDivider,
  label: label,
  customStyle: customStyle,
);

/// [child] under [theme] and [locale], on the page background of [theme].
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  Locale? locale,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final data = theme ?? fakeTheme;
  Widget content = ColoredBox(
    color: data.color.background.defaults.normal,
    child: child,
  );
  if (locale != null) {
    content = Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: content,
    );
  }
  return themedHost(content, theme: data, textDirection: textDirection);
}

/// [child] on the page of the bundled theme [name], applied the way an app
/// does: the dark or light mode, and high contrast on or off.
Widget _namedThemeHost(Widget child, String name) {
  final dark = name.endsWith('Dark') || name == 'dark';
  final highContrast = name.startsWith('highContrast');
  final theme = defaultThemeSet.pick(dark: dark, highContrast: highContrast);
  return StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    highContrast: highContrast
        ? StratumHighContrastMode.on
        : StratumHighContrastMode.off,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: theme.color.background.defaults.normal,
        child: Center(child: child),
      ),
    ),
  );
}

Color _labelColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color!;

/// The fill of the first line segment of the divider.
Color _lineColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(StratumDivider).first,
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return (box.decoration as StyleDecoration).color!;
}

/// The labels of the labelled semantics nodes, in reading order.
List<String> _readingOrder(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}

void main() {
  group('StratumChatDivider label', () {
    testWidgets('a day that is today reads the built-in today word', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_divider(day: _today)));
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('the day before today reads the built-in yesterday word', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_divider(day: _yesterday)));
      expect(find.text('Yesterday'), findsOneWidget);
    });

    testWidgets('an older day reads a short date with the month name', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_divider(day: _older)));
      expect(find.text('Dec 10, 2026'), findsOneWidget);
    });

    testWidgets('a day after today reads a short date', (tester) async {
      await tester.pumpWidget(_host(_divider(day: DateTime(2026, 12, 15))));
      expect(find.text('Dec 15, 2026'), findsOneWidget);
    });

    for (final (day, english, thai) in [
      (_today, 'Today', 'วันนี้'),
      (_yesterday, 'Yesterday', 'เมื่อวาน'),
      (_older, 'Dec 10, 2026', '10 ธ.ค. 2569'),
    ]) {
      testWidgets('$english reads in English and in Thai', (tester) async {
        await tester.pumpWidget(_host(_divider(day: day)));
        expect(find.text(english), findsOneWidget);

        await tester.pumpWidget(_host(_divider(day: day), locale: _thai));
        expect(find.text(thai), findsOneWidget);
        expect(find.text(english), findsNothing);
      });
    }

    testWidgets('a UTC day reads in the local time zone', (tester) async {
      final recent = DateTime.utc(2026, 12, 12, 20);
      await tester.pumpWidget(_host(_divider(day: recent)));
      final isToday = recent.toLocal().day == _now.day;
      expect(find.text(isToday ? 'Today' : 'Yesterday'), findsOneWidget);

      final older = DateTime.utc(2026, 12, 9, 20);
      await tester.pumpWidget(_host(_divider(day: older)));
      expect(find.text('Dec ${older.toLocal().day}, 2026'), findsOneWidget);
    });

    testWidgets('a label replaces the built-in word in every language', (
      tester,
    ) async {
      for (final locale in [null, _thai]) {
        await tester.pumpWidget(
          _host(
            _divider(day: _today, label: 'New chat'),
            locale: locale,
          ),
        );
        expect(find.text('New chat'), findsOneWidget);
        expect(find.text('Today'), findsNothing);
        expect(find.text('วันนี้'), findsNothing);
      }
    });

    testWidgets('a label replaces a short date too', (tester) async {
      await tester.pumpWidget(_host(_divider(day: _older, label: 'Earlier')));
      expect(find.text('Earlier'), findsOneWidget);
      expect(find.text('Dec 10, 2026'), findsNothing);
    });
  });

  group('StratumChatDivider look', () {
    testWidgets('the side lines show with the divider on and hide off', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_divider()));
      expect(find.byType(StratumDivider), findsNWidgets(2));

      await tester.pumpWidget(_host(_divider(showDivider: false)));
      expect(find.byType(StratumDivider), findsNothing);
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('the label sits in a badge centered between the lines', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_divider()));
      final host = tester.getRect(find.byType(StratumChatDivider));
      final badge = tester.getRect(find.byType(StratumBadge));
      expect(badge.center.dx, moreOrLessEquals(host.center.dx));
      final lines = find.byType(StratumDivider);
      expect(tester.getRect(lines.first).right, lessThan(badge.left));
      expect(tester.getRect(lines.last).left, greaterThan(badge.right));
    });

    testWidgets('the lines run from each edge of the row to the badge', (
      tester,
    ) async {
      await tester.pumpWidget(_host(SizedBox(width: 300, child: _divider())));
      final host = tester.getRect(find.byType(StratumChatDivider));
      final badge = tester.getRect(find.byType(StratumBadge));
      final lines = [
        for (final line in find.byType(StratumDivider).evaluate())
          tester.getRect(find.byWidget(line.widget)),
      ]..sort((a, b) => a.left.compareTo(b.left));
      expect(lines.first.left, moreOrLessEquals(host.left));
      expect(lines.first.right, moreOrLessEquals(badge.left - 8));
      expect(lines.last.left, moreOrLessEquals(badge.right + 8));
      expect(lines.last.right, moreOrLessEquals(host.right));
    });

    testWidgets('the badge hugs its label in a narrow row', (tester) async {
      Widget row(double width) => _host(
        SizedBox(
          width: width,
          child: _divider(day: _yesterday),
        ),
      );
      await tester.pumpWidget(row(400));
      final whole = tester.getSize(find.text('Yesterday')).width;
      await tester.pumpWidget(row(200));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.text('Yesterday')).width, whole);
    });

    testWidgets('an unbounded-width parent draws the label without the lines', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _divider(),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('the label alone spans its parent and centers the badge', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_divider(showDivider: false)],
            ),
          ),
        ),
      );
      final host = tester.getRect(find.byType(StratumChatDivider));
      expect(host.width, 300);
      expect(
        tester.getRect(find.byType(StratumBadge)).center.dx,
        moreOrLessEquals(host.center.dx),
      );
    });

    testWidgets('the row is 40 px tall around the 24 px badge', (tester) async {
      await tester.pumpWidget(_host(_divider()));
      expect(tester.getSize(find.byType(StratumChatDivider)).height, 40);
      expect(tester.getSize(find.byType(StratumBadge)).height, 24);
    });

    testWidgets('right-to-left keeps the label centered between both lines', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_divider(), textDirection: TextDirection.rtl),
      );
      final host = tester.getRect(find.byType(StratumChatDivider));
      expect(
        tester.getRect(find.byType(StratumBadge)).center.dx,
        moreOrLessEquals(host.center.dx),
      );
      expect(find.byType(StratumDivider), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });

  group('StratumChatDivider style', () {
    testWidgets(
      'custom style: its label color shows and the line keeps the theme color',
      (tester) async {
        await tester.pumpWidget(_host(_divider()));
        final themedLabel = _labelColor(tester, 'Today');
        final themedLine = _lineColor(tester);
        const own = Color(0xFF123456);

        await tester.pumpWidget(
          _host(
            _divider(
              customStyle: const StratumChatDividerCustomStyle(labelColor: own),
            ),
          ),
        );
        expect(_labelColor(tester, 'Today'), own);
        expect(_lineColor(tester), isSameColorAs(themedLine));

        await tester.pumpWidget(
          _host(
            _divider(
              customStyle: const StratumChatDividerCustomStyle(lineColor: own),
            ),
          ),
        );
        expect(_lineColor(tester), isSameColorAs(own));
        expect(_labelColor(tester, 'Today'), isSameColorAs(themedLabel));
      },
    );

    testWidgets('theme look: the label and the line follow the theme', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_divider(), theme: defaultThemeSet.light));
      final label = _labelColor(tester, 'Today');
      final line = _lineColor(tester);
      await tester.pumpWidget(_host(_divider(), theme: defaultThemeSet.dark));
      expect(_labelColor(tester, 'Today'), isNot(isSameColorAs(label)));
      expect(_lineColor(tester), isNot(isSameColorAs(line)));
    });
  });

  group('StratumChatDivider accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_divider()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: the divider takes no focus', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(autofocus: true, child: _divider()),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    });

    testWidgets('target size: the divider holds no target to size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_divider()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets('pointer and drag: the divider owns no gesture to replace', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_divider()));
      final data = tester
          .getSemantics(find.bySemanticsLabel('Today'))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.hasAction(SemanticsAction.longPress), isFalse);
      expect(data.hasAction(SemanticsAction.scrollUp), isFalse);
      handle.dispose();
    });

    testWidgets('color-only meaning: the label text carries the day under '
        'high contrast', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: _divider()),
          ),
        ),
      );
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('text scale: twice the text size wraps the label with no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(
            SizedBox(
              width: 180,
              child: _divider(label: 'A long conversation marker'),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StratumChatDivider)).height,
        greaterThan(40),
      );
      expect(
        tester.getRect(find.byType(StratumBadge)).right,
        lessThanOrEqualTo(
          tester.getRect(find.byType(StratumChatDivider)).right,
        ),
      );
    });

    testWidgets('screen reader: the label reads as one separate node in '
        'reading order', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [const Text('Before'), _divider(), const Text('After')],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Today')),
        matchesSemantics(label: 'Today'),
      );
      expect(_readingOrder(tester), ['Before', 'Today', 'After']);
      handle.dispose();
    });

    testWidgets('screen reader: a label prop is what the node reads', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_divider(label: 'New chat')));
      expect(find.bySemanticsLabel('New chat'), findsOneWidget);
      expect(find.bySemanticsLabel('Today'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: the side lines add no node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_divider()));
      expect(_readingOrder(tester), ['Today']);
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final name in [
        'light',
        'dark',
        'highContrastLight',
        'highContrastDark',
      ]) {
        await tester.pumpWidget(_namedThemeHost(_divider(), name));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });
  });
}
