import 'dart:math';

import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/foundation/widget_style.stories.dart'
    show ContainerLayoutComponent;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_tree.dart';
// WidgetbookApp is @internal and unexported; widgetbook's own tests pump it.
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// One stub page per named section, each with one stub story.
Component _stub(String name, CatalogSection section) => Component(
  name: name,
  path: section.label,
  stories: [TestStory(name: 'Primary')],
);

/// One stub page named [name] inside the folder at [path].
Component _folderStub(
  String name, [
  String path = CatalogFolder.iconsAndLogos,
]) => Component(
  name: name,
  path: path,
  stories: [TestStory(name: 'Primary')],
);

/// Story args of [_stub]'s [TestStory].
class TestStoryArgs extends StoryArgs<SizedBox> {
  const TestStoryArgs();

  @override
  List<Arg?> get list => const [];
}

/// A stub story whose builder answers [builder], so a test can build a real
/// Stratum widget through it (mirrors Widgetbook's own `TestStory`).
class TestStory extends Story<SizedBox, TestStoryArgs> {
  TestStory({
    required super.name,
    SizedBox Function(BuildContext, TestStoryArgs)? builder,
  }) : super(
         args: const TestStoryArgs(),
         builder: builder ?? (_, _) => const SizedBox.shrink(),
       );
}

/// A route opening the story at [path], percent-encoded as a link would be.
String _route(String path) =>
    Uri(path: '/', queryParameters: {'path': path}).toString();

void main() {
  test('the Tokens page sits under Foundation', () {
    final pages = [
      for (final component in components)
        if (component.name == 'Tokens') component,
    ];

    expect(pages, hasLength(1));
    expect(pages.single.path, CatalogSection.foundation.label);
    expect([for (final story in pages.single.stories) story.name], ['Tokens']);
  });

  test('the WidgetStyle page sits under Foundation', () {
    expect(ContainerLayoutComponent.path, 'Foundation');
    expect(ContainerLayoutComponent.name, 'WidgetStyle');
    expect(components, contains(ContainerLayoutComponent));
  });

  test('the Icons & Logos folder lists Icons, Icon, Country flags, then '
      'Payment', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.iconsAndLogos) component.name,
      ],
      ['Icons', 'Icon', 'Country flags', 'Payment'],
    );
  });

  test('the Text and Number folder lists its pages in order', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.textAndNumber) component.name,
      ],
      ['Number text', 'Address text'],
    );
  });

  test('the Top and bottom navigation folder lists its pages in order', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.topAndBottomNavigation)
            component.name,
      ],
      [
        'Top navigation',
        'Title top navigation',
        'Search top navigation',
        'Top navigation actions',
      ],
    );
  });

  test('the Avatar folder lists Circle avatar, then Squared avatar', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.avatar) component.name,
      ],
      ['Circle avatar', 'Squared avatar'],
    );
  });

  test('the Buttons folder lists Button, Split button, Vertical button, Icon '
      'button, Reorder handle, Close button, Close drawer button, Modal close button, Delete '
      'button, Back button, Back forward button, Emoji button, Filter button, '
      'Sort button, Theme toggle button, Social button, Connect wallet button, '
      'App store button, then Bottom actions', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.buttons) component.name,
      ],
      [
        'Button',
        'Split button',
        'Vertical button',
        'Icon button',
        'Reorder handle',
        'Close button',
        'Close drawer button',
        'Modal close button',
        'Delete button',
        'Back button',
        'Back forward button',
        'Emoji button',
        'Filter button',
        'Sort button',
        'Theme toggle button',
        'Social button',
        'Connect wallet button',
        'App store button',
        'Bottom actions',
      ],
    );
  });

  test('the Media player folder lists Video player, Inline audio player, then '
      'Floated audio player', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.mediaPlayer) component.name,
      ],
      ['Video player', 'Inline audio player', 'Floated audio player'],
    );
  });

  test('the Menu folder lists Menu item, then Popup menu', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.menu) component.name,
      ],
      ['Menu item', 'Popup menu'],
    );
  });

  test('the Link folder lists Link text, then Linkified text', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.link) component.name,
      ],
      ['Link text', 'Linkified text'],
    );
  });

  test('the Accordion folder lists Accordion, Text accordion, then Accordion '
      'group', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.accordion) component.name,
      ],
      ['Accordion', 'Text accordion', 'Accordion group'],
    );
  });

  test('the Checkbox folder lists its six pages in the Figma order', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.checkbox) component.name,
      ],
      [
        'Checkbox',
        'Left checkbox',
        'Right checkbox',
        'Checkbox card',
        'Checkbox group',
        'Checkbox tile',
      ],
    );
  });

  test('the Radio folder lists its six pages in the Figma order', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.radio) component.name,
      ],
      [
        'Radio',
        'Left radio',
        'Right radio',
        'Radio card',
        'Radio tile',
        'Radio group',
      ],
    );
  });

  test('the Toggle folder lists its six pages in the Figma order', () {
    final ordered = orderBySection(components);

    expect(
      [
        for (final component in ordered)
          if (component.path == CatalogFolder.toggle) component.name,
      ],
      [
        'Toggle',
        'Left toggle',
        'Right toggle',
        'Card toggle',
        'Toggle group',
        'Tile toggle',
      ],
    );
  });

  for (final (label, folder, pages) in [
    ('Alert', CatalogFolder.alert, ['Alert', 'Inline alert']),
    ('Callout', CatalogFolder.callout, ['Callout', 'Inline callout']),
    ('State', CatalogFolder.state, ['State section', 'Empty state section']),
    ('Toast', CatalogFolder.toast, ['Toast', 'Inline toast', 'Compact toast']),
    ('File', CatalogFolder.file, ['File', 'File Icon']),
    (
      'Media viewer',
      CatalogFolder.mediaViewer,
      ['Media viewer', 'Media preview'],
    ),
    (
      'Chart & Graphs',
      CatalogFolder.chartAndGraphs,
      [
        'Line chart',
        'Bar chart',
        'Pie chart',
        'Share bar',
        'Chart legend',
        'Chart arrow diff',
        'Chart bar item',
        'Sparkline',
        'Trend text',
      ],
    ),
    ('Rating', CatalogFolder.rating, ['Rating', 'Emoji rating']),
    (
      'Slider, range',
      CatalogFolder.sliderAndRange,
      [
        'Horizontal slider',
        'Vertical slider',
        'Track horizontal',
        'Track vertical',
      ],
    ),
    (
      'Badges & Tags',
      CatalogFolder.badgesAndTags,
      ['Badge', 'Counter', 'Tag', 'Status dot', 'Status indicator'],
    ),
    (
      'Image & Video Placeholder',
      CatalogFolder.imageAndVideoPlaceholder,
      ['Image', 'Video'],
    ),
    (
      'QR code & Barcode',
      CatalogFolder.qrCodeAndBarcode,
      ['QR code', 'Barcode'],
    ),
    (
      'Text input',
      CatalogFolder.textInput,
      ['Text input', 'Tag input', 'Pin input'],
    ),
    (
      'Shortcut',
      CatalogFolder.shortcut,
      ['Shortcut group', 'Shortcut', 'Large shortcut group', 'Large shortcut'],
    ),
    (
      'Popover',
      CatalogFolder.popover,
      ['Popover container', 'Popover', 'Base popover'],
    ),
    (
      'Tooltip',
      CatalogFolder.tooltip,
      [
        'Rich tooltip',
        'Simple tooltip',
        'Rich tooltip container',
        'Simple tooltip container',
        'Select tooltip',
      ],
    ),
  ]) {
    test('the $label folder lists its pages in the Figma order', () {
      final ordered = orderBySection(components);

      expect([
        for (final component in ordered)
          if (component.path == folder) component.name,
      ], pages);
    });
  }

  test('the Foundation section lists its own pages, then the Layout primitives '
      'folder, each in name order', () {
    final foundation = [
      for (final component in orderBySection(components))
        if (component.path.split('/').first == CatalogSection.foundation.label)
          component,
    ];

    expect(
      [
        for (final component in foundation)
          if (component.path == CatalogSection.foundation.label) component.name,
      ],
      ['Media ground', 'Tokens', 'WidgetStyle'],
    );
    expect(
      [
        for (final component in foundation)
          if (component.path == CatalogFolder.layoutPrimitives) component.name,
      ],
      [
        'ColumnLayout',
        'ContainerLayout',
        'CustomScrollViewLayout',
        'FlexLayout',
        'GridViewLayout',
        'IndexedStackLayout',
        'ListViewLayout',
        'NestedScrollViewLayout',
        'PageViewLayout',
        'ReorderableListViewLayout',
        'RowLayout',
        'SplitLayout',
        'StackLayout',
        'WrapLayout',
      ],
    );
    expect(foundation, hasLength(17));
    expect(
      [for (final component in foundation) component.name],
      [
        'Media ground',
        'Tokens',
        'WidgetStyle',
        ...[
          for (final component in foundation)
            if (component.path == CatalogFolder.layoutPrimitives)
              component.name,
        ],
      ],
      reason: 'the pages sit in tree order',
    );
  });

  test('the Layout section lists its own pages directly, in name order', () {
    final layout = [
      for (final component in orderBySection(components))
        if (component.path.split('/').first == CatalogSection.layout.label)
          component,
    ];

    expect(
      layout.map((component) => component.path),
      everyElement(CatalogSection.layout.label),
    );
    expect(layout.map((component) => component.name), [
      'CardLayout',
      'Full loading',
      'ModalLayout',
      'PageLayout',
      'SettingLayoutItem',
      'SideDivider',
    ]);
  });

  test('the Avatar group page is one page directly under Display', () {
    expect(
      components
          .singleWhere((component) => component.name == 'Avatar group')
          .fullPath,
      '${CatalogSection.display.label}/Avatar group',
    );
  });

  test('the Alert modal page is one page directly under Feedback', () {
    expect(
      components
          .singleWhere((component) => component.name == 'Alert modal')
          .fullPath,
      '${CatalogSection.feedback.label}/Alert modal',
    );
  });

  test('no page sits at the old icon and flag paths', () {
    expect([
      for (final component in components)
        if (component.fullPath == '${CatalogSection.display.label}/Icons' ||
            component.fullPath ==
                '${CatalogSection.display.label}/Flags and bank logos')
          component.fullPath,
    ], isEmpty);
  });

  test('orderBySection puts shuffled pages in section order', () {
    final stubs = [
      _stub('Toast', CatalogSection.feedback),
      _stub('Nav', CatalogSection.navigation),
      _stub('Fold', CatalogSection.disclosure),
      _stub('Base', CatalogSection.foundation),
      _stub('Field', CatalogSection.form),
      _stub('Card', CatalogSection.display),
      _stub('Row', CatalogSection.layout),
      _stub('Btn', CatalogSection.control),
      _stub('ToastHost', CatalogSection.overlay),
      _stub('Slot', CatalogSection.utility),
    ];
    // Fixed seed: the same shuffle every run, so the order is reproducible.
    stubs.shuffle(Random(7));

    final ordered = orderBySection(stubs);

    expect(
      ordered.map((c) => c.path),
      CatalogSection.values.map((s) => s.label),
    );
  });

  test('pages of one section sort by name', () {
    final ordered = orderBySection([
      _stub('Zed', CatalogSection.control),
      _stub('Alpha', CatalogSection.control),
    ]);
    expect(ordered.map((c) => c.name), ['Alpha', 'Zed']);
  });

  test('a listed folder keeps its page order', () {
    final ordered = orderBySection([
      _folderStub('Payment'),
      _folderStub('Icons'),
      _folderStub('Country flags'),
    ]);
    expect(ordered.map((c) => c.name), ['Icons', 'Country flags', 'Payment']);
  });

  test('the Avatar folder keeps its page order', () {
    final ordered = orderBySection([
      _folderStub('Squared avatar', CatalogFolder.avatar),
      _folderStub('Circle avatar', CatalogFolder.avatar),
    ]);
    expect(ordered.map((c) => c.name), ['Circle avatar', 'Squared avatar']);
  });

  test('a page outside a listed folder sorts by name', () {
    final ordered = orderBySection([
      _stub('Zed', CatalogSection.display),
      _stub('Alpha', CatalogSection.display),
    ]);
    expect(ordered.map((c) => c.name), ['Alpha', 'Zed']);
  });

  test('a page in a listed folder that its order lacks throws', () {
    expect(
      () => orderBySection([_folderStub('Logos')]),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.toString(),
          'message',
          allOf(contains('Logos'), contains(CatalogFolder.iconsAndLogos)),
        ),
      ),
    );
  });

  test('a folder of a section sorts with its section', () {
    final ordered = orderBySection([
      _stub('Toast', CatalogSection.feedback),
      _folderStub('Icons'),
      _stub('Fold', CatalogSection.disclosure),
    ]);
    expect(ordered.map((c) => c.name), ['Fold', 'Icons', 'Toast']);
  });

  test('a page outside the ten sections is refused', () {
    const name = 'Outside';
    expect(
      () => orderBySection([
        Component(
          name: name,
          path: 'Widgets',
          stories: [TestStory(name: 'P')],
        ),
      ]),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.toString(),
          'message',
          contains(name),
        ),
      ),
    );
  });

  test('two pages with one section and name are rejected', () {
    expect(
      () => orderBySection([
        _stub('Toast', CatalogSection.feedback),
        _stub('Toast', CatalogSection.feedback),
      ]),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.toString(),
          'message',
          contains('${CatalogSection.feedback.label}/Toast'),
        ),
      ),
    );
  });

  test('two stories with one name in a page are rejected', () {
    expect(
      () => orderBySection([
        Component(
          name: 'Toast',
          path: CatalogSection.feedback.label,
          stories: [
            TestStory(name: 'Example'),
            TestStory(name: 'Example'),
          ],
        ),
      ]),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.toString(),
          'message',
          allOf(contains('Toast'), contains('Example')),
        ),
      ),
    );
  });

  testWidgets('nesting a component of another category adds no '
      'second entry', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final toastStory = TestStory(
      name: 'Primary',
      // The Toast story builds a StratumSlot, a Utility widget, inside the
      // Feedback section: nesting across categories must not add a second
      // tree entry.
      builder: (_, _) =>
          const SizedBox(child: StratumSlot(name: 'nested slot')),
    );
    final toast = Component(
      name: 'Toast',
      path: CatalogSection.feedback.label,
      stories: [toastStory],
    );
    final slot = _stub('Slot', CatalogSection.utility);

    await tester.pumpWidget(
      WidgetbookApp(
        config: Config(
          components: orderBySection([toast, slot]),
          initialRoute: _route(
            '${CatalogSection.feedback.label}/Toast/${toastStory.name}',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(StratumSlot), findsOneWidget);
    expect(find.text('Toast'), findsOneWidget);
    expect(find.text('Slot'), findsOneWidget);
    // Section order: Utility (third section) sits above Feedback (seventh).
    final utility = tester.getTopLeft(find.text('Utility')).dy;
    final slotDy = tester.getTopLeft(find.text('Slot')).dy;
    final feedback = tester
        .getTopLeft(find.text(CatalogSection.feedback.label))
        .dy;
    final toastDy = tester.getTopLeft(find.text('Toast')).dy;
    expect(utility, lessThan(slotDy));
    expect(slotDy, lessThan(feedback));
    expect(feedback, lessThan(toastDy));
  });

  testWidgets('a stub page in every section shows '
      'the ten sections in order', (tester) async {
    // Tall view: every folder and page tile must be onstage, or the lazily
    // built tree list never creates the later sections.
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final stubs = CatalogSection.values.map(_stubByName).toList();
    await tester.pumpWidget(
      WidgetbookApp(config: Config(components: orderBySection(stubs))),
    );
    await tester.pumpAndSettle();

    var previousDy = -1.0;
    for (final label in CatalogSection.values.map((s) => s.label)) {
      final dy = tester.getTopLeft(find.text(label)).dy;
      expect(dy, greaterThan(previousDy), reason: label);
      previousDy = dy;
    }
  });

  testWidgets('a section with no page shows no entry', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final stubs = [
      _stub('Token', CatalogSection.foundation),
      _stub('Slot', CatalogSection.utility),
      _stub('Toast', CatalogSection.feedback),
    ];
    await tester.pumpWidget(
      WidgetbookApp(config: Config(components: orderBySection(stubs))),
    );
    await tester.pumpAndSettle();

    var previousDy = -1.0;
    for (final section in [
      CatalogSection.foundation,
      CatalogSection.utility,
      CatalogSection.feedback,
    ]) {
      final dy = tester.getTopLeft(find.text(section.label)).dy;
      expect(dy, greaterThan(previousDy), reason: section.label);
      previousDy = dy;
    }
    expect(find.text(CatalogSection.control.label), findsNothing);
  });

  testWidgets('a Feedback page is listed under Feedback only', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      WidgetbookApp(
        config: Config(
          components: orderBySection([_stub('Toast', CatalogSection.feedback)]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Toast'), findsOneWidget);
    final feedbackLabel = find.text(CatalogSection.feedback.label);
    expect(feedbackLabel, findsOneWidget);
    final feedbackDy = tester.getTopLeft(feedbackLabel).dy;
    final toastDy = tester.getTopLeft(find.text('Toast')).dy;
    expect(feedbackDy, lessThan(toastDy));
  });
}

/// [_stub] keyed by section, for the every-section test.
Component _stubByName(CatalogSection section) => _stub(section.name, section);
