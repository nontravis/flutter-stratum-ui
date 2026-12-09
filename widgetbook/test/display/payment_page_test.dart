import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_bank_logos.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/artwork_catalog.g.dart';
import 'package:stratum_ui_widgetbook/display/payment.stories.dart';
import 'package:stratum_ui_widgetbook/display/payment_page.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

const _story = '${CatalogFolder.iconsAndLogos}/Payment/Grid';
final _catalog = [PaymentPageComponent];

/// The filter field of the page, not the catalog's own search field.
Finder _filterField() => find.descendant(
  of: find.byType(PaymentPage),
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

/// The tile of the bank logo named [dartName].
Finder _bankTile(String dartName) =>
    find.byKey(ValueKey('payment.tile.$dartName'));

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

/// Pumps the payment page alone in the default theme of [themeMode] and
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
        child: const Scaffold(body: PaymentPage()),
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

// The Build Gate rows of the tiles. A bank logo keeps its own
// colors, so the Contrast row rests on the tile name and code text.

void main() {
  test('the payment page docs hold the name, the Figma link, the description, '
      'the usage, and the accessibility notes', () {
    final blocks = PaymentPageComponent.docsBuilder!([]);

    expect(blocks.map((b) => b.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DartCommentDocBlock,
      UsageDocBlock,
      AccessibilityNotesDocBlock,
    ]);
  });

  test('the payment page docs hold no prop table and no Do and Don\'t '
      'examples', () {
    final blocks = PaymentPageComponent.docsBuilder!([]);
    final usage = blocks.whereType<UsageDocBlock>().single;

    expect(blocks.whereType<ArgsDocBlock>(), isEmpty);
    expect(usage.docs.dos, isEmpty);
    expect(usage.docs.donts, isEmpty);
  });

  test('the payment page docs link the Payment frame of the Figma page Icons '
      'and Logos', () {
    final blocks = PaymentPageComponent.docsBuilder!([]);
    final link = blocks.whereType<FigmaLinkDocBlock>().single;

    expect(link.figma?.host, 'www.figma.com');
    expect(link.figma?.queryParameters['node-id'], '3339-31592');
  });

  test('the payment page usage holds one bank logo example and no flag', () {
    final blocks = PaymentPageComponent.docsBuilder!([]);
    final usage = blocks.whereType<UsageDocBlock>().single.docs.usage;

    expect(usage.map((example) => example.code), [
      'StratumArtworkImage(StratumBankLogos.bualuang)',
    ]);
  });

  test('the payment page docs carry an accessibility note', () {
    final blocks = PaymentPageComponent.docsBuilder!([]);
    final notes = blocks.whereType<AccessibilityNotesDocBlock>().single.notes;

    expect(notes, isNotEmpty);
    expect(notes.join(' '), contains('bank logo'));
  });

  test('the payment page describes the bank logo set and no flag', () {
    expect(PaymentPageComponent.docComment, contains('bank logo'));
    expect(PaymentPageComponent.docComment, isNot(contains('flag')));
  });

  test('the payment page holds the grid story in place of the story set', () {
    expect(
      [for (final story in PaymentPageComponent.stories) story.name],
      ['Grid'],
    );
    expect(storySetProblems(PaymentPageComponent), isEmpty);
  });

  testWidgets('the grid story opens the payment page', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    expect(find.byType(PaymentPage), findsOneWidget);
  });

  testWidgets('the payment page lists bank tiles and no flag tile', (
    tester,
  ) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    expect(find.byKey(const ValueKey('flags.tile.thailand')), findsNothing);
    expect(_bankTile('thailand'), findsNothing);
    expect(_bankTile('bualuang'), findsOneWidget);
  });

  test('the payment page offers a size knob and no shape knob', () {
    final story = PaymentPageComponent.stories.single;
    expect([for (final arg in story.args.safeList) arg.name], ['size']);
  });

  testWidgets('with no filter text the grid starts with the first bank tile '
      'and holds every bank tile', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    expect(_bankTile(bankLogoCatalog.first.dartName), findsOneWidget);
    await tester.scrollUntilVisible(
      _bankTile(bankLogoCatalog.last.dartName),
      2000,
      scrollable: find
          .descendant(
            of: find.byType(GridViewLayout),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 600,
    );

    expect(_bankTile(bankLogoCatalog.last.dartName), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an English name keeps only the matching tiles', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    await _filter(tester, 'bangkok');

    expect(_bankTile('bualuang'), findsOneWidget);
    expect(_bankTile('scb'), findsNothing);
  });

  testWidgets('a Thai name keeps only the matching tiles under the English '
      'toolbar language', (tester) async {
    await openStory<PaymentPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'en'},
      },
      catalog: _catalog,
    );

    await _filter(tester, 'ไทยพาณิชย์');

    expect(_bankTile('scb'), findsOneWidget);
    expect(_bankTile('bualuang'), findsNothing);
  });

  testWidgets('a bank code keeps the bank logo tile', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    await _filter(tester, '002');

    expect(_bankTile('bualuang'), findsOneWidget);
    expect(_bankTile('scb'), findsNothing);
  });

  testWidgets('clearing the filter lists every tile again', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    await _filter(tester, '002');
    expect(_bankTile(bankLogoCatalog.first.dartName), findsNothing);

    await _filter(tester, '');

    expect(_bankTile(bankLogoCatalog.first.dartName), findsOneWidget);
  });

  testWidgets('a filter that matches nothing lists no tile', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    await _filter(tester, 'zzzz-no-bank');

    expect(_gridImages(tester), isEmpty);
  });

  testWidgets('a tile shows the display name and the code, and a code-less '
      'tile shows the name alone', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    await _filter(tester, '002');
    expect(
      find.descendant(
        of: _bankTile('bualuang'),
        matching: find.text('Bangkok Bank'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _bankTile('bualuang'), matching: find.text('002')),
      findsOneWidget,
    );

    await _filter(tester, 'none');
    expect(
      find.descendant(of: _bankTile('none'), matching: find.text('None')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _bankTile('none'), matching: find.byType(Text)),
      findsOneWidget,
    );
  });

  testWidgets('the none fallback tile shows with its name and no code', (
    tester,
  ) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    await _filter(tester, 'none');
    final semantics = tester.ensureSemantics();
    await tester.pump();

    expect(_bankTile('none'), findsOneWidget);
    expect(
      find.descendant(of: _bankTile('none'), matching: find.text('None')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _bankTile('none'), matching: find.byType(Text)),
      findsOneWidget,
    );
    expect(tester.getSemantics(_bankTile('none')).label, 'None');
    semantics.dispose();
  });

  testWidgets('a tile shows the Thai name under the Thai toolbar language', (
    tester,
  ) async {
    await openStory<PaymentPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );

    await _filter(tester, '002');

    expect(
      find.descendant(
        of: _bankTile('bualuang'),
        matching: find.text('ธนาคารกรุงเทพ'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('screen reader: the filter field has a visible label it reads', (
    tester,
  ) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    expect(find.text('Filter bank logos by name or code'), findsOne);
    final semantics = tester.ensureSemantics();
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(PaymentPage),
        matching: find.bySemanticsLabel(
          RegExp('Filter bank logos by name or code'),
        ),
      ),
      findsWidgets,
    );
    semantics.dispose();
  });

  testWidgets('the filter field label reads in Thai under the Thai toolbar '
      'language', (tester) async {
    await openStory<PaymentPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );

    expect(
      find.descendant(
        of: find.byType(PaymentPage),
        matching: find.text('กรองโลโก้ธนาคารตามชื่อหรือรหัส'),
      ),
      findsOneWidget,
    );
    expect(find.text('Filter bank logos by name or code'), findsNothing);
  });

  testWidgets('a bank logo draws one artwork', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    await _filter(tester, '002');

    expect(_gridImages(tester).single.artwork, StratumBankLogos.bualuang);
  });

  testWidgets('the size knob draws every tile at that size', (tester) async {
    await openStory<PaymentPage>(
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
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);

    final images = _gridImages(tester);
    expect(images, isNotEmpty);
    expect(images.map((image) => image.size), everyElement(isNull));
    expect(tester.getSize(find.byWidget(images.first)), const Size(24, 24));
  });

  testWidgets('text scale: the tiles keep the size the size knob sets at '
      '200%', (tester) async {
    await openStory<PaymentPage>(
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
    final longest = bankLogoCatalog
        .map((entry) => entry.names.englishName)
        .reduce((a, b) => a.length >= b.length ? a : b);
    await openStory<PaymentPage>(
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
              child: SizedBox(width: 1, height: 400, child: PaymentPage()),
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
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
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

  testWidgets('a bank logo tap puts its one name in the system clipboard', (
    tester,
  ) async {
    final copied = _recordClipboard(tester);
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    await _filter(tester, '002');

    await tester.tap(_bankTile('bualuang'));
    await tester.pump();

    expect(copied, ['StratumBankLogos.bualuang']);
  });

  testWidgets('a second tile tapped leaves the clipboard holding the second '
      'name alone', (tester) async {
    final copied = _recordClipboard(tester);
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    final [first, second, ...] = bankLogoCatalog;

    await tester.tap(_bankTile(first.dartName));
    await tester.pump();
    await tester.tap(_bankTile(second.dartName));
    await tester.pump();

    expect(copied, [
      'StratumBankLogos.${first.dartName}',
      'StratumBankLogos.${second.dartName}',
    ]);
  });

  testWidgets('the size knob leaves the copied name without it', (
    tester,
  ) async {
    final copied = _recordClipboard(tester);
    await openStory<PaymentPage>(
      tester,
      _story,
      knobs: {'size': '48'},
      catalog: _catalog,
    );
    await _filter(tester, '002');

    await tester.tap(_bankTile('bualuang'));
    await tester.pump();

    expect(copied, ['StratumBankLogos.bualuang']);
  });

  testWidgets('keyboard and focus: Tab reaches the tiles in grid order, and '
      'Enter and Space copy the focused tile name', (tester) async {
    final copied = _recordClipboard(tester);
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    await tester.tap(_filterField());
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();

    expect(copied, [
      'StratumBankLogos.${bankLogoCatalog[0].dartName}',
      'StratumBankLogos.${bankLogoCatalog[1].dartName}',
    ]);
  });

  testWidgets('keyboard and focus: the focused tile paints a focus ring the '
      'idle tile lacks', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    RenderObject ring(String name) => tester.renderObject(
      find.descendant(
        of: _bankTile(name),
        matching: find.byType(StratumFocusBorder),
      ),
    );
    await tester.tap(_filterField());
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(
      ring(bankLogoCatalog[0].dartName),
      paints..something(_paintsVisibleRing),
    );
    expect(
      ring(bankLogoCatalog[1].dartName),
      isNot(paints..something(_paintsVisibleRing)),
    );
  });

  testWidgets('a tap shows and announces the copied name', (tester) async {
    _recordClipboard(tester);
    final announced = _recordAnnouncements(tester);
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    await _filter(tester, '002');
    expect(find.textContaining('Copied'), findsNothing);

    await tester.tap(_bankTile('bualuang'));
    await tester.pump();

    expect(find.text('Copied StratumBankLogos.bualuang'), findsOneWidget);
    expect(announced, ['Copied StratumBankLogos.bualuang']);
  });

  testWidgets('the confirmation leaves the last grid row uncovered', (
    tester,
  ) async {
    _recordClipboard(tester);
    _recordAnnouncements(tester);
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    await _filter(tester, '002');

    await tester.tap(_bankTile('bualuang'));
    await tester.pump();

    final confirmation = find.text('Copied StratumBankLogos.bualuang');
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
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    await _filter(tester, '002');

    await tester.tap(_bankTile('bualuang'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Copied'), findsNothing);
    expect(announced, isEmpty);
  });

  testWidgets('the confirmation follows the toolbar language', (tester) async {
    _recordClipboard(tester);
    final announced = _recordAnnouncements(tester);
    await openStory<PaymentPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );
    await _filter(tester, '002');

    await tester.tap(_bankTile('bualuang'));
    await tester.pump();

    expect(find.text('คัดลอกแล้ว StratumBankLogos.bualuang'), findsOneWidget);
    expect(announced, ['คัดลอกแล้ว StratumBankLogos.bualuang']);
  });

  testWidgets('screen reader: a bank logo tile is a button labeled with its '
      'display name and its code', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    await _filter(tester, '002');
    final semantics = tester.ensureSemantics();
    await tester.pump();

    final data = tester.getSemantics(_bankTile('bualuang')).getSemanticsData();

    expect(data.label, 'Bangkok Bank 002');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.hasAction(SemanticsAction.focus), isTrue);
    semantics.dispose();
  });

  testWidgets('screen reader: a bank logo tile is labeled with its name and '
      'its code, in the Thai toolbar language', (tester) async {
    await openStory<PaymentPage>(
      tester,
      _story,
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );
    await _filter(tester, '002');
    final semantics = tester.ensureSemantics();
    await tester.pump();

    final data = tester.getSemantics(_bankTile('bualuang')).getSemanticsData();

    expect(data.label, 'ธนาคารกรุงเทพ 002');
    expect(data.flagsCollection.isButton, isTrue);
    semantics.dispose();
  });

  testWidgets('screen reader: a code-less tile is labeled with its name '
      'alone', (tester) async {
    await openStory<PaymentPage>(tester, _story, catalog: _catalog);
    await _filter(tester, 'none');
    final semantics = tester.ensureSemantics();
    await tester.pump();

    final data = tester.getSemantics(_bankTile('none')).getSemanticsData();

    expect(data.label, 'None');
    semantics.dispose();
  });

  testWidgets('contrast and labels: the tiles pass the text contrast and '
      'labeled tap target guidelines', (tester) async {
    _recordClipboard(tester);
    _recordAnnouncements(tester);
    final semantics = tester.ensureSemantics();
    await _pumpPageAlone(tester);
    await tester.tap(_bankTile(bankLogoCatalog.first.dartName));
    await tester.pump();
    expect(
      find.text('Copied StratumBankLogos.${bankLogoCatalog.first.dartName}'),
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
      await tester.tap(_bankTile(bankLogoCatalog.first.dartName));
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
