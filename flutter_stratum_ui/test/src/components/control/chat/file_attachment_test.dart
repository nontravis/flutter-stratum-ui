import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file_attachment/stratum_file_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/file_attachment.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const Locale _thai = Locale('th');

StratumChatAttachmentFile _file(String name, {StratumFileKind? kind}) =>
    StratumChatAttachmentFile(id: name, name: name, kind: kind);

final List<StratumChatAttachmentFile> _five = [
  _file('Report.pdf'),
  _file('Budget.xlsx'),
  _file('Notes.txt'),
  _file('Photos.zip'),
  _file('Deck.pptx'),
];

Widget _attachment(
  List<StratumChatAttachmentFile> files, {
  int visible = 2,
  String Function(StratumChatAttachmentFile)? fileLabel,
  String Function(int hidden)? moreFilesLabel,
  ValueChanged<StratumChatAttachmentFile>? onFilePressed,
  VoidCallback? onOverflowPressed,
  StratumFileAttachmentCustomStyle? customStyle,
}) => StratumFileAttachment(
  files: files,
  visible: visible,
  fileLabel: fileLabel,
  moreFilesLabel: moreFilesLabel,
  onFilePressed: onFilePressed,
  onOverflowPressed: onOverflowPressed,
  customStyle: customStyle,
);

void _ignoreFile(StratumChatAttachmentFile file) {}

void _noop() {}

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
    child: Align(alignment: AlignmentDirectional.topStart, child: child),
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
        child: Align(alignment: AlignmentDirectional.topStart, child: child),
      ),
    ),
  );
}

Widget _keyboardHost(Widget child) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// Runs [body] with the app on [platform], then restores the real one.
Future<void> _onPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// The words of the link that holds focus, or `none`.
String _focusedWords() {
  final context = FocusManager.instance.primaryFocus?.context;
  final row = context?.findAncestorWidgetOfExactType<StratumInkWell>();
  if (row == null) return 'none';
  final text = find.descendant(
    of: find.byWidget(row),
    matching: find.byType(Text),
  );
  return (text.evaluate().single.widget as Text).data!;
}

/// The one tap row of the file or count that shows [text].
Finder _row(String text) =>
    find.ancestor(of: _words(text), matching: find.byType(StratumInkWell));

Finder _words(String text) => find.descendant(
  of: find.byType(StratumFileAttachment),
  matching: find.text(text),
);

/// The color of the words [text] draw.
Color _wordsColor(WidgetTester tester, String text) =>
    tester.widget<Text>(_words(text)).style!.color!;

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

/// The color of the focus ring the focus border inside [link] paints.
Color _ring(WidgetTester tester, Finder link) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(of: link, matching: find.byType(StratumFocusBorder))
          .first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// The WCAG contrast ratio of [a] on [b].
double _ratio(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

void main() {
  group('StratumFileAttachment look', () {
    for (final (count, height) in [(1, 44.0), (2, 78.0), (3, 112.0)]) {
      testWidgets('$count attachment rows stand ${height.toInt()} px tall '
          'on a desktop', (tester) async {
        await _onPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            _host(_attachment(_five.take(count).toList(), visible: 2)),
          );
          expect(
            tester.getSize(find.byType(StratumFileAttachment)).height,
            height,
          );
        });
      });
    }

    testWidgets('five files show two names and "+ 3" in a third row', (
      tester,
    ) async {
      await _onPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(_host(_attachment(_five)));
        expect(_words('Report.pdf'), findsOneWidget);
        expect(_words('Budget.xlsx'), findsOneWidget);
        expect(_words('Notes.txt'), findsNothing);
        expect(_words('+ 3'), findsOneWidget);
        expect(tester.getSize(find.byType(StratumFileAttachment)).height, 112);
      });
    });

    testWidgets('list padding is 6 top and bottom, 8 start and end, and rows '
        'are 2 px apart', (tester) async {
      await _onPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          _host(
            _attachment(_five.take(2).toList(), onFilePressed: _ignoreFile),
          ),
        );
        final box = tester.getRect(find.byType(StratumFileAttachment));
        final first = tester.getRect(_row('Report.pdf'));
        final second = tester.getRect(_row('Budget.xlsx'));
        expect(first.top - box.top, 6);
        expect(first.left - box.left, 8);
        expect(box.right - math.max(first.right, second.right), 8);
        expect(second.top - first.bottom, 2);
        expect(box.bottom - second.bottom, 6);
      });
    });

    testWidgets('a file row is 32 px tall at text scale 1 and pads 4 px on '
        'every side', (tester) async {
      await _onPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          _host(
            _attachment(_five.take(1).toList(), onFilePressed: _ignoreFile),
          ),
        );
        final row = tester.getRect(_row('Report.pdf'));
        final clip = tester.getRect(
          find.byIcon(PhosphorIconsRegular.paperclip),
        );
        final name = tester.getRect(_words('Report.pdf'));
        expect(row.height, 32);
        expect(clip.left - row.left, 4);
        expect(row.right - name.right, 4);
        expect(name.top - row.top, 4);
        expect(row.bottom - name.bottom, 4);
      });
    });

    testWidgets('a file row with no callback keeps the box of a link row', (
      tester,
    ) async {
      await _onPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(_host(_attachment(_five.take(1).toList())));
        final plain = tester.getRect(find.byType(StratumFileAttachment));
        final clip = tester.getRect(
          find.byIcon(PhosphorIconsRegular.paperclip),
        );
        expect(plain.height, 44);
        expect(clip.left - plain.left, 12);
        await tester.pumpWidget(
          _host(
            _attachment(_five.take(1).toList(), onFilePressed: _ignoreFile),
          ),
        );
        expect(tester.getRect(find.byType(StratumFileAttachment)), plain);
      });
    });

    testWidgets('the hover and press overlay of a row takes the xs radius', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_attachment(_five.take(1).toList(), onFilePressed: _ignoreFile)),
      );
      final ink = tester.widget<StratumInkWell>(_row('Report.pdf'));
      final theme = StratumTheme.of(
        tester.element(find.byType(StratumFileAttachment)),
      );
      expect(ink.borderRadius, BorderRadius.circular(theme.radius.xs));
    });

    testWidgets('links keep the same rows, paperclip gap, and start edge on a '
        'desktop', (tester) async {
      await _onPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          _host(
            _attachment(
              _five,
              onFilePressed: _ignoreFile,
              onOverflowPressed: _noop,
            ),
          ),
        );
        final box = tester.getRect(find.byType(StratumFileAttachment));
        expect(box.height, 112);
        final clip = tester.getRect(
          find.byIcon(PhosphorIconsRegular.paperclip).first,
        );
        expect(tester.getRect(_words('Report.pdf')).left - clip.right, 4);
        expect(tester.getRect(_words('+ 3')).left - box.left, 12);
      });
    });

    testWidgets('each name is preceded by a paperclip 4 px away', (
      tester,
    ) async {
      await _onPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(_host(_attachment(_five.take(2).toList())));
        final clips = find.byIcon(PhosphorIconsRegular.paperclip);
        expect(clips, findsNWidgets(2));
        final clip = tester.getRect(clips.first);
        final name = tester.getRect(_words('Report.pdf'));
        expect(name.left - clip.right, 4);
      });
    });

    testWidgets('the paperclip draws the secondary icon color, and the '
        'primary one under high contrast', (tester) async {
      await tester.pumpWidget(_host(_attachment(_five.take(1).toList())));
      expect(
        tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.paperclip)).color,
        isSameColorAs(fakeTheme.color.icon.defaults.secondary),
      );
      await tester.pumpWidget(
        _namedThemeHost(
          _attachment(_five.take(1).toList()),
          'highContrastLight',
        ),
      );
      expect(
        tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.paperclip)).color,
        isSameColorAs(
          defaultThemeSet.highContrastLight!.color.icon.defaults.primary,
        ),
      );
    });

    testWidgets('the full name shows with its extension', (tester) async {
      await tester.pumpWidget(
        _host(_attachment([_file('quarterly-report-final.docx')])),
      );
      expect(_words('quarterly-report-final.docx'), findsOneWidget);
    });

    testWidgets('files within visible draw no overflow row', (tester) async {
      await tester.pumpWidget(_host(_attachment(_five.take(2).toList())));
      expect(find.textContaining('+'), findsNothing);
    });

    testWidgets('visible limits the names and counts the rest', (tester) async {
      await tester.pumpWidget(
        _host(_attachment(_five.take(4).toList(), visible: 3)),
      );
      expect(_words('Notes.txt'), findsOneWidget);
      expect(_words('Photos.zip'), findsNothing);
      expect(_words('+ 1'), findsOneWidget);
    });

    testWidgets('names read as plain text when no callback is set, so no '
        'dead link shows', (tester) async {
      await tester.pumpWidget(_host(_attachment(_five)));
      expect(find.byType(StratumInkWell), findsNothing);
      expect(_words('Report.pdf'), findsOneWidget);
    });

    testWidgets('the overflow count is a link only when onOverflowPressed is '
        'set', (tester) async {
      await tester.pumpWidget(
        _host(_attachment(_five, onFilePressed: _ignoreFile)),
      );
      expect(_row('+ 3'), findsNothing);
      expect(_words('+ 3'), findsOneWidget);

      var opened = 0;
      await tester.pumpWidget(
        _host(
          _attachment(
            _five,
            onFilePressed: _ignoreFile,
            onOverflowPressed: () => opened++,
          ),
        ),
      );
      expect(_row('+ 3'), findsOneWidget);
      await tester.tap(_row('+ 3'));
      expect(opened, 1);
    });

    testWidgets('right-to-left puts the paperclip at the start edge', (
      tester,
    ) async {
      await _onPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          _host(
            _attachment(_five.take(1).toList()),
            textDirection: TextDirection.rtl,
          ),
        );
        final clip = tester.getRect(
          find.byIcon(PhosphorIconsRegular.paperclip),
        );
        final name = tester.getRect(_words('Report.pdf'));
        final box = tester.getRect(find.byType(StratumFileAttachment));
        expect(clip.right, box.right - 12);
        expect(name.right, lessThan(clip.left));
      });
    });
  });

  group('StratumFileAttachment text', () {
    for (final (file, english, thai) in [
      (_file('Report.pdf'), 'Report.pdf, document', 'Report.pdf, เอกสาร'),
      (_file('Photo.jpg'), 'Photo.jpg, image', 'Photo.jpg, รูปภาพ'),
      (_file('Photos.zip'), 'Photos.zip, archive', 'Photos.zip, ไฟล์บีบอัด'),
      (_file('Deck.pptx'), 'Deck.pptx, presentation', 'Deck.pptx, งานนำเสนอ'),
      (_file('README'), 'README, file', 'README, ไฟล์'),
      (
        _file('data.bin', kind: StratumFileKind.music),
        'data.bin, audio',
        'data.bin, เสียง',
      ),
    ]) {
      testWidgets('${file.name} reads its name and kind in English and Thai', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_attachment([file], onFilePressed: _ignoreFile)),
        );
        expect(find.bySemanticsLabel(english), findsOneWidget);

        await tester.pumpWidget(
          _host(_attachment([file], onFilePressed: _ignoreFile), locale: _thai),
        );
        expect(find.bySemanticsLabel(thai), findsOneWidget);
        expect(find.bySemanticsLabel(english), findsNothing);
        handle.dispose();
      });
    }

    testWidgets('fileLabel replaces the built label of each file', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _attachment(
            _five.take(2).toList(),
            onFilePressed: _ignoreFile,
            fileLabel: (file) => 'Open ${file.name}',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Open Report.pdf'), findsOneWidget);
      expect(find.bySemanticsLabel('Open Budget.xlsx'), findsOneWidget);
      expect(find.bySemanticsLabel('Report.pdf, document'), findsNothing);
      handle.dispose();
    });
  });

  group('StratumFileAttachment presses', () {
    testWidgets('a tap on a name fires onFilePressed with that file', (
      tester,
    ) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        _host(
          _attachment(
            _five.take(2).toList(),
            onFilePressed: (file) => pressed.add(file.id),
          ),
        ),
      );
      await tester.tap(_row('Budget.xlsx'));
      await tester.tap(_row('Report.pdf'));
      expect(pressed, ['Budget.xlsx', 'Report.pdf']);
    });

    testWidgets('a tap on the paperclip of a row fires onFilePressed with that '
        'file', (tester) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        _host(
          _attachment(
            _five.take(2).toList(),
            onFilePressed: (file) => pressed.add(file.id),
          ),
        ),
      );
      await tester.tap(find.byIcon(PhosphorIconsRegular.paperclip).last);
      expect(pressed, ['Budget.xlsx']);
    });

    testWidgets('a tap in the row beyond the name fires onFilePressed', (
      tester,
    ) async {
      await _onPlatform(TargetPlatform.android, () async {
        var presses = 0;
        await tester.pumpWidget(
          _host(
            _attachment(
              _five.take(1).toList(),
              onFilePressed: (_) => presses++,
            ),
          ),
        );
        final row = tester.getRect(_row('Report.pdf'));
        await tester.tapAt(row.topLeft + const Offset(1, 1));
        expect(presses, 1);
      });
    });

    testWidgets('a row with no callback is not tappable', (tester) async {
      await tester.pumpWidget(_host(_attachment(_five.take(1).toList())));
      expect(find.byType(StratumInkWell), findsNothing);
    });

    testWidgets('Space on a focused row does not fire onFilePressed or '
        'onOverflowPressed', (tester) async {
      final pressed = <String>[];
      var overflow = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _attachment(
            _five,
            onFilePressed: (file) => pressed.add(file.id),
            onOverflowPressed: () => overflow++,
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
      }
      expect(pressed, isEmpty);
      expect(overflow, 0);
    });

    testWidgets('Enter on the focused name fires onFilePressed with that '
        'file', (tester) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        _keyboardHost(
          _attachment(
            _five.take(2).toList(),
            onFilePressed: (file) => pressed.add(file.id),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, ['Budget.xlsx']);
    });
  });

  group('StratumFileAttachment accessibility gate', () {
    Widget pressable() => _attachment(
      _five,
      onFilePressed: _ignoreFile,
      onOverflowPressed: _noop,
    );

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(pressable()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.pumpWidget(_host(_attachment(_five)));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab moves across the names in reading '
        'order and the focused look differs from idle', (tester) async {
      await tester.pumpWidget(_keyboardHost(pressable()));
      final idle = _ring(tester, _row('Report.pdf'));
      final order = <String>[];
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        order.add(_focusedWords());
        if (i == 0) {
          expect(_ring(tester, _row('Report.pdf')), isNot(isSameColorAs(idle)));
        }
      }
      expect(order, ['Report.pdf', 'Budget.xlsx', '+ 3']);
    });

    testWidgets('text scale: twice the text size draws five files with no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(
            SizedBox(
              width: 240,
              child: _attachment(
                [
                  _file('a-very-long-quarterly-report-final-version.pdf'),
                  ..._five,
                ],
                onFilePressed: _ignoreFile,
                onOverflowPressed: _noop,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_words('+ 4'), findsOneWidget);
    });

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      testWidgets('target size: each name and the overflow count meet the '
          '${platform.name} minimum', (tester) async {
        await _onPlatform(platform, () async {
          await tester.pumpWidget(_host(pressable()));
          final minimum = TapTargetSize.minimumFor(platform, web: false);
          for (final text in ['Report.pdf', 'Budget.xlsx', '+ 3']) {
            final size = tester.getSize(_row(text));
            expect(
              size.width,
              greaterThanOrEqualTo(minimum.width),
              reason: text,
            );
            expect(
              size.height,
              greaterThanOrEqualTo(minimum.height),
              reason: text,
            );
          }
        });
      });
    }

    testWidgets('target size: the platform guidelines pass for every name and '
        'the count', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(pressable()));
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

    testWidgets('screen reader: each name is a link reading its name and '
        'kind, in order', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Before'),
              _attachment(_five.take(2).toList(), onFilePressed: _ignoreFile),
              const Text('After'),
            ],
          ),
        ),
      );
      expect(_readingOrder(tester), [
        'Before',
        'Report.pdf, document',
        'Budget.xlsx, spreadsheet',
        'After',
      ]);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Report.pdf, document')),
        matchesSemantics(
          label: 'Report.pdf, document',
          isLink: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a row is one node with the name and a tap '
        'action, and the paperclip adds none', (tester) async {
      final handle = tester.ensureSemantics();
      final pressed = <String>[];
      await tester.pumpWidget(
        _host(
          _attachment(
            _five.take(1).toList(),
            onFilePressed: (file) => pressed.add(file.id),
          ),
        ),
      );
      expect(_readingOrder(tester), ['Report.pdf, document']);
      tester.semantics.tap(find.semantics.byLabel('Report.pdf, document'));
      expect(pressed, ['Report.pdf']);
      handle.dispose();
    });

    testWidgets('screen reader: without a callback the name is text, not a '
        'link', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_attachment(_five.take(1).toList())));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Report.pdf, document')),
        matchesSemantics(label: 'Report.pdf, document'),
      );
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
        await tester.pumpWidget(_namedThemeHost(pressable(), name));
        await tester.pumpAndSettle();
        final result = await textContrastGuideline.evaluate(tester);
        expect(result.passed, isTrue, reason: '$name: ${result.reason}');
        final page = defaultThemeSet
            .pick(
              dark: name.endsWith('Dark') || name == 'dark',
              highContrast: name.startsWith('highContrast'),
            )
            .color
            .background
            .defaults
            .normal;
        for (final text in ['Report.pdf', 'Budget.xlsx', '+ 3']) {
          final painted = Color.alphaBlend(_wordsColor(tester, text), page);
          expect(
            _ratio(painted, page),
            greaterThanOrEqualTo(4.5),
            reason: '$name: $text',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: a name keeps its underline and paperclip '
        'under high contrast, and the words turn full strength', (
      tester,
    ) async {
      final theme = defaultThemeSet.highContrastLight!;
      await tester.pumpWidget(
        _namedThemeHost(
          _attachment(_five.take(1).toList(), onFilePressed: _ignoreFile),
          'highContrastLight',
        ),
      );
      expect(find.byIcon(PhosphorIconsRegular.paperclip), findsOneWidget);
      final words = tester.widget<Text>(_words('Report.pdf'));
      expect(words.style!.decoration, TextDecoration.underline);
      expect(
        words.style!.color,
        isSameColorAs(theme.color.text.defaults.primary),
      );
    });

    testWidgets('mouse cursor: a mouse on a name shows the clickable cursor, '
        'and plain text none of its own', (tester) async {
      await tester.pumpWidget(
        _host(
          withCursorSentinel(
            _attachment(_five.take(1).toList(), onFilePressed: _ignoreFile),
          ),
        ),
      );
      expect(
        await cursorAt(tester, tester.getCenter(_row('Report.pdf'))),
        SystemMouseCursors.click,
      );
      await tester.pumpWidget(
        _host(withCursorSentinel(_attachment(_five.take(1).toList()))),
      );
      expect(
        await cursorAt(tester, tester.getCenter(_words('Report.pdf'))),
        sentinelCursor,
      );
    });

    testWidgets('pointer and drag: a name opens by a tap', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _host(
          _attachment(_five.take(1).toList(), onFilePressed: (_) => presses++),
        ),
      );
      await tester.tap(_row('Report.pdf'));
      expect(presses, 1);
    });

    testWidgets('theme look: the names follow the theme', (tester) async {
      await tester.pumpWidget(
        _host(
          _attachment(_five.take(1).toList()),
          theme: defaultThemeSet.light,
        ),
      );
      final light = _wordsColor(tester, 'Report.pdf');
      await tester.pumpWidget(
        _host(_attachment(_five.take(1).toList()), theme: defaultThemeSet.dark),
      );
      expect(_wordsColor(tester, 'Report.pdf'), isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: its link color shows and the paperclip keeps '
        'the theme color', (tester) async {
      await tester.pumpWidget(_host(_attachment(_five.take(1).toList())));
      final themedClip = tester
          .widget<Icon>(find.byIcon(PhosphorIconsRegular.paperclip))
          .color!;
      const own = Color(0xFF123456);
      await tester.pumpWidget(
        _host(
          _attachment(
            _five.take(1).toList(),
            customStyle: const StratumFileAttachmentCustomStyle(linkColor: own),
          ),
        ),
      );
      expect(_wordsColor(tester, 'Report.pdf'), own);
      expect(
        tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.paperclip)).color,
        isSameColorAs(themedClip),
      );
      await tester.pumpWidget(
        _host(
          _attachment(
            _five.take(1).toList(),
            customStyle: const StratumFileAttachmentCustomStyle(iconColor: own),
          ),
        ),
      );
      expect(
        tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.paperclip)).color,
        own,
      );
      expect(
        _wordsColor(tester, 'Report.pdf'),
        isSameColorAs(fakeTheme.color.text.defaults.primary),
      );
    });
  });

  group('StratumFileAttachment link ink', () {
    testWidgets('the file names paint 0.8 of the primary text color and the '
        'paperclip 0.5 of the secondary icon color in the bundled light '
        'theme', (tester) async {
      await tester.pumpWidget(
        _namedThemeHost(_attachment(_five.take(1).toList()), 'light'),
      );
      final name = _wordsColor(tester, 'Report.pdf');
      expect(name.a, closeTo(0.8, 0.01));
      final clip = tester
          .widget<Icon>(find.byIcon(PhosphorIconsRegular.paperclip))
          .color!;
      expect(clip.a, closeTo(0.5, 0.01));
    });
  });

  group('StratumFileAttachment overflow count and underline', () {
    for (final pressable in [false, true]) {
      testWidgets('the count reads "N more files" in English and Thai, '
          '${pressable ? 'as a link' : 'as text'}', (tester) async {
        final handle = tester.ensureSemantics();
        Widget count() =>
            _attachment(_five, onOverflowPressed: pressable ? _noop : null);
        await tester.pumpWidget(_host(count()));
        expect(find.bySemanticsLabel('3 more files'), findsOneWidget);
        await tester.pumpWidget(_host(count(), locale: _thai));
        expect(find.bySemanticsLabel('ไฟล์อีก 3 ไฟล์'), findsOneWidget);
        expect(_words('+ 3'), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('the count reads "1 more file" for one hidden file', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_attachment(_five.take(3).toList())));
      expect(find.bySemanticsLabel('1 more file'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('moreFilesLabel replaces the built-in count label with the '
        'hidden number', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _attachment(
            _five,
            onOverflowPressed: _noop,
            moreFilesLabel: (hidden) => 'Show $hidden files',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Show 3 files'), findsOneWidget);
      expect(find.bySemanticsLabel('3 more files'), findsNothing);
      handle.dispose();
    });

    testWidgets('a name underline draws at a fifth of the primary text color '
        'and the count draws none', (tester) async {
      await tester.pumpWidget(
        _host(
          _attachment(
            _five,
            onFilePressed: _ignoreFile,
            onOverflowPressed: _noop,
          ),
        ),
      );
      final primary = fakeTheme.color.text.defaults.primary;
      final name = tester.widget<Text>(_words('Report.pdf')).style!;
      expect(name.decoration, TextDecoration.underline);
      expect(
        name.decorationColor,
        isSameColorAs(primary.withValues(alpha: primary.a * 0.2)),
      );
      final count = tester.widget<Text>(_words('+ 3')).style!;
      expect(count.decoration, isNot(TextDecoration.underline));
    });

    testWidgets('a name underline turns full strength under high contrast', (
      tester,
    ) async {
      await tester.pumpWidget(
        _namedThemeHost(
          _attachment(_five.take(1).toList(), onFilePressed: _ignoreFile),
          'highContrastLight',
        ),
      );
      final style = tester.widget<Text>(_words('Report.pdf')).style!;
      expect(
        style.decorationColor,
        isSameColorAs(
          defaultThemeSet.highContrastLight!.color.text.defaults.primary,
        ),
      );
    });

    testWidgets('a custom link color sets the underline at a fifth of it', (
      tester,
    ) async {
      const own = Color(0xFF123456);
      await tester.pumpWidget(
        _host(
          _attachment(
            _five.take(1).toList(),
            onFilePressed: _ignoreFile,
            customStyle: const StratumFileAttachmentCustomStyle(linkColor: own),
          ),
        ),
      );
      expect(
        tester.widget<Text>(_words('Report.pdf')).style!.decorationColor,
        isSameColorAs(own.withValues(alpha: 0.2)),
      );
    });

    test(
      'a media attachment with a zero or non-finite aspect ratio asserts',
      () {
        for (final ratio in [0.0, -1.0, double.infinity, double.nan]) {
          expect(
            () => StratumChatAttachmentMedia(
              id: 'm',
              image: const AssetImage('m.png'),
              aspectRatio: ratio,
            ),
            throwsAssertionError,
            reason: '$ratio',
          );
        }
        expect(
          const StratumChatAttachmentMedia(
            id: 'm',
            image: AssetImage('m.png'),
            aspectRatio: 1.5,
          ).aspectRatio,
          1.5,
        );
      },
    );
  });
}
