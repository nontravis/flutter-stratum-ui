import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/artwork_catalog.g.dart';
import 'package:stratum_ui_widgetbook/display/flags.stories.dart';
import 'package:stratum_ui_widgetbook/display/flags_page.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

const _story = '${CatalogFolder.iconsAndLogos}/Country flags/Grid';
final _catalog = [FlagsPageComponent];

/// The filter field of the page, not the catalog's own search field.
Finder _filterField() => find.descendant(
  of: find.byType(FlagsPage),
  matching: find.byType(TextField),
);

/// The artwork images the grid draws, one per visible tile.
List<StratumArtworkImage> _gridImages(WidgetTester tester) => tester
    .widgetList<StratumArtworkImage>(
      find.descendant(
        of: find.byType(GridViewLayout),
        matching: find.byType(StratumArtworkImage),
      ),
    )
    .toList();

/// The tile of the flag named [dartName].
Finder _flagTile(String dartName) =>
    find.byKey(ValueKey('flags.tile.$dartName'));

/// Whether a paint call draws the focus ring in a color that shows.
bool _paintsVisibleRing(Symbol method, List<dynamic> arguments) =>
    method == #drawDRRect && arguments.whereType<Paint>().single.color.a > 0;

/// Records the `text` of every `Clipboard.setData` call, in order.
List<String> _recordClipboard(WidgetTester tester) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

/// Records every `announce` message of [SystemChannels.accessibility].
List<String> _recordAnnouncements(WidgetTester tester) {
  final announced = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        announced.add((map['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return announced;
}

/// Pumps the flags page alone in the default theme of [themeMode] and
/// [highContrast], on the page background, with no catalog around it.
Future<void> _pumpPageAlone(
  WidgetTester tester, {
  ThemeMode themeMode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.system,
}) async {
  final themes = await loadDefaultThemeSet();
  await tester.pumpWidget(
    MaterialApp(
      home: StratumThemeApplication(
        themes: themes,
        themeMode: themeMode,
        highContrast: highContrast,
        child: const Scaffold(body: FlagsPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Types [text] in the filter field and settles.
Future<void> _filter(WidgetTester tester, String text) async {
  await tester.enterText(_filterField(), text);
  await tester.pumpAndSettle();
}

// The Build Gate rows of the tiles. A flag keeps its own
// colors, so the Contrast row rests on the tile name and code text.

void main() {
  test('the flags page docs hold the name, the Figma link, the description, '
      'the usage, and the accessibility notes', () {
    final blocks = FlagsPageComponent.docsBuilder!([]);

    expect(blocks.map((b) => b.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DartCommentDocBlock,
      UsageDocBlock,
      AccessibilityNotesDocBlock,
    ]);
  });

  test('the flags page docs hold no prop table and no Do and Don\'t '
      'examples', () {
    final blocks = FlagsPageComponent.docsBuilder!([]);
    final usage = blocks.whereType<UsageDocBlock>().single;

    expect(blocks.whereType<ArgsDocBlock>(), isEmpty);
    expect(usage.docs.dos, isEmpty);
    expect(usage.docs.donts, isEmpty);
  });

  test('the flags page docs link the Country flags frame of the Figma page '
      'Icons and Logos', () {
    final blocks = FlagsPageComponent.docsBuilder!([]);
    final link = blocks.whereType<FigmaLinkDocBlock>().single;

    expect(link.figma?.host, 'www.figma.com');
    expect(link.figma?.queryParameters['node-id'], '56182-120549');
  });

  test('the flags page usage holds a circle flag and a rectangle flag, and '
      'no bank logo', () {
    final blocks = FlagsPageComponent.docsBuilder!([]);
    final usage = blocks.whereType<UsageDocBlock>().single.docs.usage;

    expect(usage.map((example) => example.code), [
      'StratumArtworkImage(StratumCircleFlags.thailand)',
      'StratumArtworkImage(StratumRectangleFlags.thailand)',
    ]);
  });

  test('the flags page docs carry an accessibility note', () {
    final blocks = FlagsPageComponent.docsBuilder!([]);

    expect(
      blocks.whereType<AccessibilityNotesDocBlock>().single.notes,
      isNotEmpty,
    );
  });

  test('the flags page describes the flag set and no bank logo', () {
    expect(FlagsPageComponent.docComment, contains('flag'));
    expect(FlagsPageComponent.docComment, isNot(contains('bank')));
  });

  test('the flags page holds the grid story in place of the story set', () {
    expect(
      [for (final story in FlagsPageComponent.stories) story.name],
      ['Grid'],
    );
    expect(storySetProblems(FlagsPageComponent), isEmpty);
  });

  testWidgets('the grid story opens the flags page', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    expect(find.byType(FlagsPage), findsOneWidget);
  });

  testWidgets('with no filter text the grid starts with the first flag tile '
      'and holds every flag tile', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    expect(_flagTile(flagCatalog.first.dartName), findsOneWidget);
    await tester.scrollUntilVisible(
      _flagTile(flagCatalog.last.dartName),
      2000,
      scrollable: find
          .descendant(
            of: find.byType(GridViewLayout),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 600,
    );

    expect(_flagTile(flagCatalog.last.dartName), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the country flags page lists flag tiles and no bank tile', (
    tester,
  ) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    expect(find.byKey(const ValueKey('flags.tile.bualuang')), findsNothing);
    await _filter(tester, 'thai');
    expect(_flagTile('thailand'), findsOneWidget);
    expect(find.byKey(const ValueKey('flags.tile.bualuang')), findsNothing);
  });

  testWidgets('an English name keeps only the matching tiles', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    await _filter(tester, 'thailand');

    expect(_flagTile('thailand'), findsOneWidget);
    expect(_flagTile('japan'), findsNothing);
  });

  testWidgets('a Thai name keeps only the matching tiles under the English '
      'toolbar language', (tester) async {
    await openStory<FlagsPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'en'},
      },
      catalog: _catalog,
    );

    await _filter(tester, 'ญี่ปุ่น');

    expect(_flagTile('japan'), findsOneWidget);
    expect(_flagTile('thailand'), findsNothing);
  });

  testWidgets('a code keeps only the matching tiles, whatever the case', (
    tester,
  ) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    await _filter(tester, 'jp');

    expect(_flagTile('japan'), findsOneWidget);
    expect(_flagTile('thailand'), findsNothing);
  });

  testWidgets('clearing the filter lists every tile again', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    await _filter(tester, 'thailand');
    expect(_flagTile(flagCatalog.first.dartName), findsNothing);

    await _filter(tester, '');

    expect(_flagTile(flagCatalog.first.dartName), findsOneWidget);
  });

  testWidgets('a filter that matches nothing lists no tile', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    await _filter(tester, 'zzzz-no-flag');

    expect(_gridImages(tester), isEmpty);
  });

  testWidgets('a tile shows the display name and the code, and a code-less '
      'tile shows the name alone', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    await _filter(tester, 'thailand');
    expect(
      find.descendant(
        of: _flagTile('thailand'),
        matching: find.text('Thailand'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _flagTile('thailand'), matching: find.text('TH')),
      findsOneWidget,
    );

    await _filter(tester, 'earth');
    expect(
      find.descendant(of: _flagTile('earth'), matching: find.text('Earth')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _flagTile('earth'), matching: find.byType(Text)),
      findsOneWidget,
    );
  });

  testWidgets('a tile shows the Thai name under the Thai toolbar language', (
    tester,
  ) async {
    await openStory<FlagsPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );

    await _filter(tester, 'thailand');

    expect(
      find.descendant(of: _flagTile('thailand'), matching: find.text('ไทย')),
      findsOneWidget,
    );
  });

  testWidgets('screen reader: the filter field has a visible label it reads', (
    tester,
  ) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    expect(find.text('Filter flags by name or code'), findsOne);
    final semantics = tester.ensureSemantics();
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(FlagsPage),
        matching: find.bySemanticsLabel(RegExp('Filter flags by name or code')),
      ),
      findsWidgets,
    );
    semantics.dispose();
  });

  testWidgets('the filter field label reads in Thai under the Thai toolbar '
      'language', (tester) async {
    await openStory<FlagsPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );

    expect(
      find.descendant(
        of: find.byType(FlagsPage),
        matching: find.text('กรองธงตามชื่อหรือรหัส'),
      ),
      findsOneWidget,
    );
    expect(find.text('Filter flags by name or code'), findsNothing);
  });

  testWidgets('the shape toggle left unset draws every flag as a circle', (
    tester,
  ) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    final images = _gridImages(tester);
    expect(images, isNotEmpty);
    expect(
      images.map((image) => image.artwork),
      everyElement(isIn([for (final entry in flagCatalog) entry.circle])),
    );
  });

  testWidgets('the rectangle shape draws every flag as a rectangle', (
    tester,
  ) async {
    await openStory<FlagsPage>(
      tester,
      _story,
      knobs: {'shape': 'rectangle'},
      catalog: _catalog,
    );

    final images = _gridImages(tester);
    expect(images, isNotEmpty);
    expect(
      images.map((image) => image.artwork),
      everyElement(isIn([for (final entry in flagCatalog) entry.rectangle])),
    );
  });

  testWidgets('the size knob draws every tile at that size', (tester) async {
    await openStory<FlagsPage>(
      tester,
      _story,
      knobs: {'size': '48'},
      catalog: _catalog,
    );

    final images = _gridImages(tester);
    expect(images, isNotEmpty);
    for (final image in images) {
      expect(image.size, 48);
      expect(tester.getSize(find.byWidget(image)), const Size(48, 48));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the size knob left unset draws every tile at the default '
      'artwork size', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);

    final images = _gridImages(tester);
    expect(images, isNotEmpty);
    expect(images.map((image) => image.size), everyElement(isNull));
    expect(tester.getSize(find.byWidget(images.first)), const Size(24, 24));
  });

  testWidgets('text scale: the tiles keep the size the size knob sets at '
      '200%', (tester) async {
    await openStory<FlagsPage>(
      tester,
      _story,
      knobs: {'size': '48'},
      toolbar: {
        'text-scale': {'factor': '2.00'},
      },
      catalog: _catalog,
    );

    expect(tester.getSize(find.byWidget(_gridImages(tester).first)).width, 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets('text scale: the longest name wraps without overflow at 200%', (
    tester,
  ) async {
    final longest = flagCatalog
        .map((entry) => entry.names.englishName)
        .reduce((a, b) => a.length >= b.length ? a : b);
    await openStory<FlagsPage>(
      tester,
      _story,
      toolbar: {
        'text-scale': {'factor': '2.00'},
      },
      catalog: _catalog,
    );

    await _filter(tester, longest);

    expect(find.text(longest), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a grid narrower than the tile padding lays out its tiles without error',
    (tester) async {
      final themes = await loadDefaultThemeSet();
      await tester.pumpWidget(
        MaterialApp(
          home: StratumThemeApplication(
            themes: themes,
            themeMode: ThemeMode.light,
            child: const Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 1, height: 400, child: FlagsPage()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a font that loads late measures the tile height again', (
    tester,
  ) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    SliverGridDelegate delegate() => tester
        .widget<GridView>(
          find.descendant(
            of: find.byType(GridViewLayout),
            matching: find.byType(GridView),
          ),
        )
        .gridDelegate;
    final before = delegate();

    await tester.binding.handleSystemMessage(<String, Object?>{
      'type': 'fontsChange',
    });
    await tester.pump();

    expect(delegate(), isNot(same(before)));
  });

  testWidgets('a tap puts the circle flag name in the system clipboard', (
    tester,
  ) async {
    final copied = _recordClipboard(tester);
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    await _filter(tester, 'thailand');

    await tester.tap(_flagTile('thailand'));
    await tester.pump();

    expect(copied, ['StratumCircleFlags.thailand']);
  });

  testWidgets('the rectangle shape puts the rectangle flag name in the '
      'clipboard', (tester) async {
    final copied = _recordClipboard(tester);
    await openStory<FlagsPage>(
      tester,
      _story,
      knobs: {'shape': 'rectangle'},
      catalog: _catalog,
    );
    await _filter(tester, 'thailand');

    await tester.tap(_flagTile('thailand'));
    await tester.pump();

    expect(copied, ['StratumRectangleFlags.thailand']);
  });

  testWidgets('a second tile tapped leaves the clipboard holding the second '
      'name alone', (tester) async {
    final copied = _recordClipboard(tester);
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    final [first, second, ...] = flagCatalog;

    await tester.tap(_flagTile(first.dartName));
    await tester.pump();
    await tester.tap(_flagTile(second.dartName));
    await tester.pump();

    expect(copied, [
      'StratumCircleFlags.${first.dartName}',
      'StratumCircleFlags.${second.dartName}',
    ]);
  });

  testWidgets('the size knob leaves the copied name without it', (
    tester,
  ) async {
    final copied = _recordClipboard(tester);
    await openStory<FlagsPage>(
      tester,
      _story,
      knobs: {'size': '48'},
      catalog: _catalog,
    );
    await _filter(tester, 'thailand');

    await tester.tap(_flagTile('thailand'));
    await tester.pump();

    expect(copied, ['StratumCircleFlags.thailand']);
  });

  testWidgets('keyboard and focus: Tab reaches the tiles in grid order, and '
      'Enter and Space copy the focused tile name', (tester) async {
    final copied = _recordClipboard(tester);
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    await tester.tap(_filterField());
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();

    expect(copied, [
      'StratumCircleFlags.${flagCatalog[0].dartName}',
      'StratumCircleFlags.${flagCatalog[1].dartName}',
    ]);
  });

  testWidgets('keyboard and focus: the focused tile paints a focus ring the '
      'idle tile lacks', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    RenderObject ring(String name) => tester.renderObject(
      find.descendant(
        of: _flagTile(name),
        matching: find.byType(StratumFocusBorder),
      ),
    );
    await tester.tap(_filterField());
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(
      ring(flagCatalog[0].dartName),
      paints..something(_paintsVisibleRing),
    );
    expect(
      ring(flagCatalog[1].dartName),
      isNot(paints..something(_paintsVisibleRing)),
    );
  });

  testWidgets('a tap shows and announces the copied name', (tester) async {
    _recordClipboard(tester);
    final announced = _recordAnnouncements(tester);
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    await _filter(tester, 'thailand');
    expect(find.textContaining('Copied'), findsNothing);

    await tester.tap(_flagTile('thailand'));
    await tester.pump();

    expect(find.text('Copied StratumCircleFlags.thailand'), findsOneWidget);
    expect(announced, ['Copied StratumCircleFlags.thailand']);
  });

  testWidgets('the confirmation leaves the last grid row uncovered', (
    tester,
  ) async {
    _recordClipboard(tester);
    _recordAnnouncements(tester);
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    await _filter(tester, 'thailand');

    await tester.tap(_flagTile('thailand'));
    await tester.pump();

    final confirmation = find.text('Copied StratumCircleFlags.thailand');
    expect(
      tester.getRect(find.byType(GridViewLayout)).bottom,
      lessThanOrEqualTo(tester.getTopLeft(confirmation).dy),
    );
  });

  testWidgets('a clipboard write that fails shows and announces nothing', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.setData'
          ? throw PlatformException(code: 'denied')
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final announced = _recordAnnouncements(tester);
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    await _filter(tester, 'thailand');

    await tester.tap(_flagTile('thailand'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Copied'), findsNothing);
    expect(announced, isEmpty);
  });

  testWidgets('the confirmation follows the toolbar language', (tester) async {
    _recordClipboard(tester);
    final announced = _recordAnnouncements(tester);
    await openStory<FlagsPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );
    await _filter(tester, 'thailand');

    await tester.tap(_flagTile('thailand'));
    await tester.pump();

    expect(find.text('คัดลอกแล้ว StratumCircleFlags.thailand'), findsOneWidget);
    expect(announced, ['คัดลอกแล้ว StratumCircleFlags.thailand']);
  });

  testWidgets('screen reader: a flag tile is a button labeled with its '
      'display name and its code', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    await _filter(tester, 'thailand');
    final semantics = tester.ensureSemantics();
    await tester.pump();

    final data = tester.getSemantics(_flagTile('thailand')).getSemanticsData();

    expect(data.label, 'Thailand TH');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.hasAction(SemanticsAction.focus), isTrue);
    semantics.dispose();
  });

  testWidgets('screen reader: a code-less tile is labeled with its name '
      'alone', (tester) async {
    await openStory<FlagsPage>(tester, _story, catalog: _catalog);
    await _filter(tester, 'earth');
    final semantics = tester.ensureSemantics();
    await tester.pump();

    final data = tester.getSemantics(_flagTile('earth')).getSemanticsData();

    expect(data.label, 'Earth');
    semantics.dispose();
  });

  testWidgets('contrast and labels: the tiles pass the text contrast and '
      'labeled tap target guidelines', (tester) async {
    _recordClipboard(tester);
    _recordAnnouncements(tester);
    final semantics = tester.ensureSemantics();
    await _pumpPageAlone(tester);
    await tester.tap(_flagTile(flagCatalog.first.dartName));
    await tester.pump();
    expect(
      find.text('Copied StratumCircleFlags.${flagCatalog.first.dartName}'),
      findsOneWidget,
    );

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  for (final (label, themeMode, highContrast) in [
    ('light', ThemeMode.light, StratumHighContrastMode.off),
    ('dark', ThemeMode.dark, StratumHighContrastMode.off),
    ('high-contrast light', ThemeMode.light, StratumHighContrastMode.on),
    ('high-contrast dark', ThemeMode.dark, StratumHighContrastMode.on),
  ]) {
    testWidgets('contrast in every theme: the tiles pass the text contrast '
        'guideline in the $label theme', (tester) async {
      _recordClipboard(tester);
      _recordAnnouncements(tester);
      final semantics = tester.ensureSemantics();
      await _pumpPageAlone(
        tester,
        themeMode: themeMode,
        highContrast: highContrast,
      );
      await tester.tap(_flagTile(flagCatalog.first.dartName));
      await tester.pump();

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }

  testWidgets('target size: each tile meets the iOS, Android, and 24 px '
      'minimum tap targets', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpPageAlone(tester);

    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(
      tester,
      meetsGuideline(
        const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
      ),
    );
    semantics.dispose();
  });
}
