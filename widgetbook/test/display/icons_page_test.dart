import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/stratum_duotone_icon.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/icons.stories.dart';
import 'package:stratum_ui_widgetbook/display/icons_catalog.g.dart';
import 'package:stratum_ui_widgetbook/display/icons_catalog_entry.dart';
import 'package:stratum_ui_widgetbook/display/icons_knobs.dart';
import 'package:stratum_ui_widgetbook/display/icons_page.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;
import 'package:yaml/yaml.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

const _story = '${CatalogFolder.iconsAndLogos}/Icons/Grid';
final _catalog = [IconsPageComponent];

/// The filter field of the page, not the catalog's own search field.
Finder _filterField() => find.descendant(
  of: find.byType(IconsPage),
  matching: find.byType(TextField),
);

/// The glyphs the grid draws, one [Icon] per visible tile.
List<Icon> _gridGlyphs(WidgetTester tester) => tester
    .widgetList<Icon>(
      find.descendant(
        of: find.byType(GridViewLayout),
        matching: find.byType(Icon),
      ),
    )
    .toList();

/// The tile of the glyph set named [dartName].
Finder _tile(String dartName) => find.byKey(ValueKey('icons.tile.$dartName'));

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

/// Pumps the Icons page alone in the default theme of [themeMode], on the
/// page background, with no catalog around it.
Future<void> _pumpPageAlone(
  WidgetTester tester, {
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final themes = await loadDefaultThemeSet();
  await tester.pumpWidget(
    MaterialApp(
      home: StratumThemeApplication(
        themes: themes,
        themeMode: themeMode,
        child: const Scaffold(body: IconsPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The Build Gate rows of the tiles. The Contrast row of the tiles in the
// default icon color rests on the pair test of the default theme, in
// test/src/themes/config/default_theme_test.dart: "contrast: the primary icon
// color holds the non-text contrast on the page background in light and dark".

void main() {
  test('the Icons page docs hold the name, the Figma link, the description, '
      'the usage, and the accessibility notes', () {
    final blocks = IconsPageComponent.docsBuilder!([]);

    expect(blocks.map((b) => b.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DartCommentDocBlock,
      UsageDocBlock,
      AccessibilityNotesDocBlock,
    ]);
  });

  test('the Icons page docs hold no prop table', () {
    final blocks = IconsPageComponent.docsBuilder!([]);

    expect(blocks.whereType<ArgsDocBlock>(), isEmpty);
  });

  test('the Icons page docs hold no Do and Don\'t examples', () {
    final blocks = IconsPageComponent.docsBuilder!([]);
    final usage = blocks.whereType<UsageDocBlock>().single;

    expect(usage.docs.dos, isEmpty);
    expect(usage.docs.donts, isEmpty);
  });

  test('the Icons page usage holds a regular icon and a fill icon', () {
    final blocks = IconsPageComponent.docsBuilder!([]);
    final usage = blocks.whereType<UsageDocBlock>().single.docs.usage;

    expect(usage.map((example) => example.code), [
      'Icon(PhosphorIconsRegular.addressBook)',
      'Icon(PhosphorIconsFill.addressBook)',
    ]);
  });

  test('the Icons page docs link the Figma page of the glyph set', () {
    final blocks = IconsPageComponent.docsBuilder!([]);
    final link = blocks.whereType<FigmaLinkDocBlock>().single;

    expect(link.figma?.host, 'www.figma.com');
    expect(link.figma?.queryParameters['node-id'], '884-195');
  });

  test('the Icons page describes the glyph set', () {
    expect(IconsPageComponent.docComment, contains('glyph'));
  });

  test('the Icons page description says a glyph is placed with Icon', () {
    expect(IconsPageComponent.docComment, contains('`Icon`'));
  });

  test('the Icons page holds the grid story in place of the story set', () {
    expect(
      [for (final story in IconsPageComponent.stories) story.name],
      ['Grid'],
    );
    expect(storySetProblems(IconsPageComponent), isEmpty);
  });

  testWidgets('the grid story opens the Icons page', (tester) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    expect(find.byType(IconsPage), findsOneWidget);
  });

  testWidgets('the grid lists a tile for a glyph set, named by its Dart name', (
    tester,
  ) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    expect(find.text('addressBook'), findsOneWidget);
  });

  testWidgets('a typed Figma keyword keeps only the matching tiles', (
    tester,
  ) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    await tester.enterText(_filterField(), 'roledex');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('icons.tile.addressBook')), findsOne);
    expect(find.byKey(const ValueKey('icons.tile.airplane')), findsNothing);
  });

  for (final (word, dartName) in [
    ('taka', 'currencyBdt'),
    ('lira', 'currencyTry'),
  ]) {
    testWidgets('a typed keyword of a newly added currency set, "$word", '
        'keeps that set', (tester) async {
      await openStory<IconsPage>(tester, _story, catalog: _catalog);

      await tester.enterText(_filterField(), word);
      await tester.pumpAndSettle();

      expect(find.byKey(ValueKey('icons.tile.$dartName')), findsOneWidget);
      expect(find.byKey(const ValueKey('icons.tile.airplane')), findsNothing);
    });
  }

  testWidgets('clearing the filter lists every glyph set again', (
    tester,
  ) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    await tester.enterText(_filterField(), 'roledex');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('icons.tile.airplane')), findsNothing);

    await tester.enterText(_filterField(), '');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('icons.tile.airplane')), findsOneWidget);
  });

  testWidgets('a filter that matches no glyph lists no tile', (tester) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    await tester.enterText(_filterField(), 'zzzz-no-glyph');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('icons.tile.addressBook')), findsNothing);
    expect(find.byIcon(iconsCatalog.first.regular), findsNothing);
  });

  testWidgets('screen reader: the filter field has a visible label it reads', (
    tester,
  ) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    expect(find.text('Filter glyphs by name or keyword'), findsOneWidget);
    final semantics = tester.ensureSemantics();
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(IconsPage),
        matching: find.bySemanticsLabel(
          RegExp('Filter glyphs by name or keyword'),
        ),
      ),
      findsWidgets,
    );
    semantics.dispose();
  });

  testWidgets('the filter field label reads in English under the English '
      'toolbar language', (tester) async {
    await openStory<IconsPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'en'},
      },
      catalog: _catalog,
    );

    expect(
      find.descendant(
        of: find.byType(IconsPage),
        matching: find.text('Filter glyphs by name or keyword'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the filter field label reads in Thai under the Thai toolbar '
      'language', (tester) async {
    await openStory<IconsPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );

    expect(
      find.descendant(
        of: find.byType(IconsPage),
        matching: find.text('กรองไอคอนตามชื่อหรือคำสำคัญ'),
      ),
      findsOneWidget,
    );
    expect(find.text('Filter glyphs by name or keyword'), findsNothing);
  });

  testWidgets('the grid scrolls to the last tile of the glyph set', (
    tester,
  ) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);
    final last = iconsCatalog.last;

    await tester.scrollUntilVisible(
      find.byKey(ValueKey('icons.tile.${last.dartName}')),
      2000,
      scrollable: find
          .descendant(
            of: find.byType(GridViewLayout),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 300,
    );

    expect(find.text(last.dartName), findsOneWidget);
    expect(find.byKey(const ValueKey('icons.tile.addressBook')), findsNothing);
  });

  testWidgets('text scale: a long glyph name wraps without overflow at 200%', (
    tester,
  ) async {
    await openStory<IconsPage>(
      tester,
      _story,
      toolbar: {
        'text-scale': {'factor': '2.00'},
      },
      catalog: _catalog,
    );
    await tester.enterText(_filterField(), 'alignCenterHorizontalSimple');
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('icons.tile.alignCenterHorizontalSimple')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final (knob, pick) in <(String, IconData Function(IconsCatalogEntry))>[
    ('thin', (entry) => entry.thin),
    ('light', (entry) => entry.light),
    ('bold', (entry) => entry.bold),
    ('fill', (entry) => entry.fill),
  ]) {
    testWidgets('the $knob weight knob draws each tile in its own $knob glyph', (
      tester,
    ) async {
      await openStory<IconsPage>(
        tester,
        _story,
        knobs: {'weight': knob},
        catalog: _catalog,
      );

      for (final name in ['acorn', 'addressBook']) {
        final entry = iconsCatalog.firstWhere((e) => e.dartName == name);
        final icon = tester.widget<Icon>(
          find.descendant(of: _tile(name), matching: find.byType(Icon)),
        );
        expect(icon.icon, pick(entry));
      }
    });
  }

  testWidgets('the duotone weight knob draws every tile through '
      'StratumDuotoneIcon with its defaults', (tester) async {
    await openStory<IconsPage>(
      tester,
      _story,
      knobs: {'weight': 'duotone'},
      catalog: _catalog,
    );

    final tiles = find.descendant(
      of: find.byType(GridViewLayout),
      matching: find.byType(StratumDuotoneIcon),
    );
    final duotones = tester.widgetList<StratumDuotoneIcon>(tiles).toList();
    expect(duotones, isNotEmpty);
    expect(
      duotones.map((icon) => icon.icon),
      everyElement(isIn([for (final entry in iconsCatalog) entry.duotone])),
    );
    for (final icon in duotones) {
      expect(icon.size, isNull);
      expect(icon.color, isNull);
      expect(icon.secondaryColor, isNull);
      expect(icon.secondaryOpacity, 0.2);
      expect(icon.semanticLabel, isNull);
    }
  });

  testWidgets('the duotone weight knob with a size and a color knob draws '
      'both layers at that size and color', (tester) async {
    await openStory<IconsPage>(
      tester,
      _story,
      knobs: {'weight': 'duotone', 'size': '48', 'color': 'icon.color.brand'},
      catalog: _catalog,
    );

    final brand = tester
        .element(find.byType(IconsPage))
        .theme
        .color
        .byName['icon.color.brand'];
    final first = tester.widget<StratumDuotoneIcon>(
      find.byType(StratumDuotoneIcon).first,
    );
    expect(first.size, 48);
    expect(first.color, brand);
  });

  testWidgets('the weight knob left unset draws every tile regular', (
    tester,
  ) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    final glyphs = _gridGlyphs(tester);
    expect(glyphs, isNotEmpty);
    expect(
      glyphs.map((icon) => icon.icon),
      everyElement(isIn([for (final entry in iconsCatalog) entry.regular])),
    );
  });

  testWidgets('the size knob draws every tile at that size', (tester) async {
    await openStory<IconsPage>(
      tester,
      _story,
      knobs: {'size': '48'},
      catalog: _catalog,
    );

    final glyphs = _gridGlyphs(tester);
    expect(glyphs, isNotEmpty);
    for (final glyph in glyphs) {
      expect(tester.getSize(find.byWidget(glyph)), const Size(48, 48));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the size knob left unset leaves the theme size in charge', (
    tester,
  ) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    final themeSize = IconTheme.of(tester.element(find.byType(IconsPage))).size;
    final glyphs = _gridGlyphs(tester);
    expect(glyphs, isNotEmpty);
    expect(glyphs.map((icon) => icon.size), everyElement(isNull));
    expect(
      tester.getSize(find.byIcon(glyphs.first.icon!).first).width,
      themeSize,
    );
  });

  testWidgets('the color knob draws every tile in that icon color token', (
    tester,
  ) async {
    await openStory<IconsPage>(
      tester,
      _story,
      knobs: {'color': 'icon.color.brand'},
      catalog: _catalog,
    );

    final brand = tester
        .element(find.byType(IconsPage))
        .theme
        .color
        .byName['icon.color.brand'];
    expect(brand, isNotNull);
    final glyphs = _gridGlyphs(tester);
    expect(glyphs, isNotEmpty);
    expect(glyphs.map((icon) => icon.color), everyElement(brand));
  });

  testWidgets('the color knob left unset leaves the theme color in charge', (
    tester,
  ) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    final glyphs = _gridGlyphs(tester);
    expect(glyphs, isNotEmpty);
    expect(glyphs.map((icon) => icon.color), everyElement(isNull));
    final context = tester.element(find.byType(IconsPage));
    expect(
      IconTheme.of(context).color,
      context.theme.color.icon.defaults.primary,
    );
  });

  test('the color knob offers every icon color token of the theme file', () {
    final document = loadYaml(
      File('../assets/themes/default/theme.yaml').readAsStringSync(),
    );

    for (final set in ['light', 'dark']) {
      final keys = <String>[];
      void collect(String path, Object? node) {
        if (node is YamlMap) {
          for (final MapEntry(:key, :value) in node.entries) {
            collect(path.isEmpty ? '$key' : '$path.$key', value);
          }
        } else if (path.startsWith('icon.')) {
          keys.add(path);
        }
      }

      collect('', (document['color'] as YamlMap)[set]);
      expect(iconColorKeys, unorderedEquals(keys), reason: 'color.$set');
    }
  });

  testWidgets('text scale: the tiles keep the size the size knob sets at '
      '200%', (tester) async {
    await openStory<IconsPage>(
      tester,
      _story,
      knobs: {'size': '48'},
      toolbar: {
        'text-scale': {'factor': '2.00'},
      },
      catalog: _catalog,
    );

    final glyph = find
        .descendant(
          of: find.byType(GridViewLayout),
          matching: find.byType(Icon),
        )
        .first;
    expect(tester.getSize(glyph).width, 48);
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
              child: SizedBox(width: 1, height: 400, child: IconsPage()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a tap puts the glyph name in the system clipboard', (
    tester,
  ) async {
    final copied = _recordClipboard(tester);
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    await tester.tap(_tile('addressBook'));
    await tester.pump();

    expect(copied, ['PhosphorIconsRegular.addressBook']);
  });

  testWidgets('a second tile tapped leaves the clipboard holding the second '
      'name alone', (tester) async {
    final copied = _recordClipboard(tester);
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    await tester.tap(_tile('addressBook'));
    await tester.pump();
    await tester.tap(_tile('airplane'));
    await tester.pump();

    expect(copied, [
      'PhosphorIconsRegular.addressBook',
      'PhosphorIconsRegular.airplane',
    ]);
  });

  for (final (knob, name) in [
    ('thin', 'PhosphorIconsThin.addressBook'),
    ('light', 'PhosphorIconsLight.addressBook'),
    ('bold', 'PhosphorIconsBold.addressBook'),
    ('fill', 'PhosphorIconsFill.addressBook'),
    ('duotone', 'PhosphorIconsDuotone.addressBook'),
  ]) {
    testWidgets('the $knob weight knob puts its holder in the copied name', (
      tester,
    ) async {
      final copied = _recordClipboard(tester);
      await openStory<IconsPage>(
        tester,
        _story,
        knobs: {'weight': knob},
        catalog: _catalog,
      );

      await tester.tap(_tile('addressBook'));
      await tester.pump();

      expect(copied, [name]);
    });
  }

  testWidgets('the size and color knobs leave the copied name without them', (
    tester,
  ) async {
    final copied = _recordClipboard(tester);
    await openStory<IconsPage>(
      tester,
      _story,
      knobs: {'weight': 'fill', 'size': '48', 'color': 'icon.color.brand'},
      catalog: _catalog,
    );

    await tester.tap(_tile('addressBook'));
    await tester.pump();

    expect(copied, ['PhosphorIconsFill.addressBook']);
  });

  testWidgets('the duotone weight confirmation shows and announces the name '
      'alone', (tester) async {
    _recordClipboard(tester);
    final announced = _recordAnnouncements(tester);
    await openStory<IconsPage>(
      tester,
      _story,
      knobs: {'weight': 'duotone'},
      catalog: _catalog,
    );

    await tester.tap(_tile('addressBook'));
    await tester.pump();

    expect(
      find.text('Copied PhosphorIconsDuotone.addressBook'),
      findsOneWidget,
    );
    expect(announced, ['Copied PhosphorIconsDuotone.addressBook']);
  });

  testWidgets('the duotone weight keyboard copy holds the name alone', (
    tester,
  ) async {
    final copied = _recordClipboard(tester);
    await openStory<IconsPage>(
      tester,
      _story,
      knobs: {'weight': 'duotone'},
      catalog: _catalog,
    );
    await tester.tap(_filterField());
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(copied, ['PhosphorIconsDuotone.acorn']);
  });

  testWidgets('keyboard and focus: Tab reaches the tiles in grid order, and '
      'Enter and Space copy the focused tile name', (tester) async {
    final copied = _recordClipboard(tester);
    await openStory<IconsPage>(tester, _story, catalog: _catalog);
    await tester.tap(_filterField());
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();

    expect(iconsCatalog.first.dartName, 'acorn');
    expect(iconsCatalog[1].dartName, 'addressBook');
    expect(copied, [
      'PhosphorIconsRegular.acorn',
      'PhosphorIconsRegular.addressBook',
    ]);
  });

  testWidgets('keyboard and focus: the focused tile paints a focus ring the '
      'idle tile lacks', (tester) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);
    RenderObject ring(String name) => tester.renderObject(
      find.descendant(
        of: _tile(name),
        matching: find.byType(StratumFocusBorder),
      ),
    );
    await tester.tap(_filterField());
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(ring('acorn'), paints..something(_paintsVisibleRing));
    expect(ring('addressBook'), isNot(paints..something(_paintsVisibleRing)));
  });

  testWidgets('a tap shows and announces the copied name', (tester) async {
    _recordClipboard(tester);
    final announced = _recordAnnouncements(tester);
    await openStory<IconsPage>(tester, _story, catalog: _catalog);
    expect(find.textContaining('Copied'), findsNothing);

    await tester.tap(_tile('addressBook'));
    await tester.pump();

    expect(
      find.text('Copied PhosphorIconsRegular.addressBook'),
      findsOneWidget,
    );
    expect(announced, ['Copied PhosphorIconsRegular.addressBook']);
  });

  testWidgets('the confirmation leaves the last grid row uncovered', (
    tester,
  ) async {
    _recordClipboard(tester);
    _recordAnnouncements(tester);
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    await tester.tap(_tile('addressBook'));
    await tester.pump();

    final confirmation = find.text('Copied PhosphorIconsRegular.addressBook');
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
    await openStory<IconsPage>(tester, _story, catalog: _catalog);

    await tester.tap(_tile('addressBook'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Copied'), findsNothing);
    expect(announced, isEmpty);
  });

  testWidgets('a font that loads late measures the tile height again', (
    tester,
  ) async {
    await openStory<IconsPage>(tester, _story, catalog: _catalog);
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

  testWidgets('the confirmation follows the toolbar language', (tester) async {
    _recordClipboard(tester);
    final announced = _recordAnnouncements(tester);
    await openStory<IconsPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );

    await tester.tap(_tile('addressBook'));
    await tester.pump();

    expect(
      find.text('คัดลอกแล้ว PhosphorIconsRegular.addressBook'),
      findsOneWidget,
    );
    expect(announced, ['คัดลอกแล้ว PhosphorIconsRegular.addressBook']);
  });

  testWidgets('screen reader: a tile is a button labeled with the name a copy '
      'carries', (tester) async {
    await openStory<IconsPage>(
      tester,
      _story,
      knobs: {'weight': 'fill'},
      catalog: _catalog,
    );
    final semantics = tester.ensureSemantics();
    await tester.pump();

    final data = tester.getSemantics(_tile('addressBook')).getSemanticsData();

    expect(data.label, 'PhosphorIconsFill.addressBook');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.hasAction(SemanticsAction.focus), isTrue);
    semantics.dispose();
  });

  testWidgets('contrast and labels: the tiles pass the text contrast and '
      'labeled tap target guidelines', (tester) async {
    _recordClipboard(tester);
    _recordAnnouncements(tester);
    final semantics = tester.ensureSemantics();
    await _pumpPageAlone(tester);
    await tester.tap(_tile('addressBook'));
    await tester.pump();
    expect(
      find.text('Copied PhosphorIconsRegular.addressBook'),
      findsOneWidget,
    );

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('contrast: the tiles pass the text contrast guideline in the '
      'dark theme', (tester) async {
    _recordClipboard(tester);
    _recordAnnouncements(tester);
    final semantics = tester.ensureSemantics();
    await _pumpPageAlone(tester, themeMode: ThemeMode.dark);
    await tester.tap(_tile('addressBook'));
    await tester.pump();
    expect(
      find.text('Copied PhosphorIconsRegular.addressBook'),
      findsOneWidget,
    );

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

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
