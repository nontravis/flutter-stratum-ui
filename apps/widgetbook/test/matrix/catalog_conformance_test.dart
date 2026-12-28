import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_tree.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_pages.dart';

/// The catalog pages that draw no Figma node and sit outside the Layout
/// primitives folder, whose pages all draw none: the pages with no design.
final _noFigmaPages = <String>{
  '${CatalogFolder.mediaViewer}/Media viewer',
  '${CatalogSection.layout.label}/ModalLayout',
  '${CatalogFolder.chat}/Chat view',
  '${CatalogFolder.link}/Linkified text',
  '${CatalogFolder.buttons}/Reorder handle',
  '${CatalogSection.feedback.label}/Placeholder page',
  '${CatalogFolder.loading}/Skeleton',
  '${CatalogSection.feedback.label}/Update gate',
  '${CatalogSection.feedback.label}/Unsaved changes guard',
  '${CatalogSection.utility.label}/Web view',
  '${CatalogSection.utility.label}/Web zoom',
};

/// The pages that still list one scenario per example. A page leaves this list
/// when it passes its examples to `exampleScenarios`; no page joins it.
const _pagesNotMoved = <String>[
  'Foundation/Layout primitives/ColumnLayout',
  'Foundation/Layout primitives/ContainerLayout',
  'Foundation/Layout primitives/CustomScrollViewLayout',
  'Foundation/Layout primitives/FlexLayout',
  'Foundation/Layout primitives/GridViewLayout',
  'Foundation/Layout primitives/IndexedStackLayout',
  'Foundation/Layout primitives/ListViewLayout',
  'Foundation/Layout primitives/NestedScrollViewLayout',
  'Foundation/Layout primitives/PageViewLayout',
  'Foundation/Layout primitives/ReorderableListViewLayout',
  'Foundation/Layout primitives/RowLayout',
  'Foundation/Layout primitives/SplitLayout',
  'Foundation/Layout primitives/StackLayout',
  'Foundation/Layout primitives/WrapLayout',
  'Layout/CardLayout',
  'Layout/ModalLayout',
  'Layout/PageLayout',
  'Layout/SettingLayoutItem',
  'Layout/SideDivider',
  'Utility/Caret',
  'Utility/SelectBackground',
  'Utility/Slot',
  'Utility/Web view',
  'Utility/Web zoom',
  '─── Control ─────────────────/Buttons/App store button',
  '─── Control ─────────────────/Buttons/Back button',
  '─── Control ─────────────────/Buttons/Back forward button',
  '─── Control ─────────────────/Buttons/Bottom actions',
  '─── Control ─────────────────/Buttons/Close button',
  '─── Control ─────────────────/Buttons/Close drawer button',
  '─── Control ─────────────────/Buttons/Delete button',
  '─── Control ─────────────────/Buttons/Emoji button',
  '─── Control ─────────────────/Buttons/Filter button',
  '─── Control ─────────────────/Buttons/Modal close button',
  '─── Control ─────────────────/Buttons/Reorder handle',
  '─── Control ─────────────────/Buttons/Sort button',
  '─── Control ─────────────────/Buttons/Theme toggle button',
  '─── Control ─────────────────/Chat/Chat divider',
  '─── Control ─────────────────/Chat/Chat message',
  '─── Control ─────────────────/Chat/Chat message input',
  '─── Control ─────────────────/Chat/Chat status',
  '─── Control ─────────────────/Chat/Chat tools',
  '─── Control ─────────────────/Chat/Chat view',
  '─── Control ─────────────────/Chat/File attachment',
  '─── Control ─────────────────/Chat/Media attachment',
  '─── Control ─────────────────/Checkbox/Checkbox',
  '─── Control ─────────────────/Checkbox/Right checkbox',
  '─── Control ─────────────────/Comment/Comment',
  '─── Control ─────────────────/Comment/Comment form',
  '─── Control ─────────────────/Comment/Comments block',
  '─── Control ─────────────────/Link/Linkified text',
  '─── Control ─────────────────/Menu/Menu item',
  '─── Control ─────────────────/Menu/Popup menu',
  '─── Control ─────────────────/Radio/Radio',
  '─── Control ─────────────────/Radio/Right radio',
  '─── Control ─────────────────/Toggle/Right toggle',
  '─── Control ─────────────────/Toggle/Toggle',
  '─── Display ─────────────────/Avatar group',
  '─── Display ─────────────────/Avatar/Circle avatar',
  '─── Display ─────────────────/Avatar/Squared avatar',
  '─── Display ─────────────────/Badges & Tags/Badge',
  '─── Display ─────────────────/Badges & Tags/Counter',
  '─── Display ─────────────────/Badges & Tags/Status dot',
  '─── Display ─────────────────/Badges & Tags/Status indicator',
  '─── Display ─────────────────/Badges & Tags/Tag',
  '─── Display ─────────────────/File/File',
  '─── Display ─────────────────/File/File Icon',
  '─── Display ─────────────────/Illustration',
  '─── Display ─────────────────/Image & Video Placeholder/Image',
  '─── Display ─────────────────/Image & Video Placeholder/Video',
  '─── Display ─────────────────/Media viewer/Media preview',
  '─── Display ─────────────────/Media viewer/Media viewer',
  '─── Display ─────────────────/Shortcut/Large shortcut',
  '─── Display ─────────────────/Shortcut/Large shortcut group',
  '─── Display ─────────────────/Shortcut/Shortcut',
  '─── Display ─────────────────/Shortcut/Shortcut group',
  '─── Feedback ────────────────/Alert/Alert',
  '─── Feedback ────────────────/Alert/Inline alert',
  '─── Feedback ────────────────/Callout/Callout',
  '─── Feedback ────────────────/Callout/Inline callout',
  '─── Feedback ────────────────/Loading/Buffering bar',
  '─── Feedback ────────────────/Loading/Indeterminate progress bar',
  '─── Feedback ────────────────/Loading/List skeleton',
  '─── Feedback ────────────────/Loading/Loading more',
  '─── Feedback ────────────────/Loading/Oval skeleton',
  '─── Feedback ────────────────/Loading/Progress bar',
  '─── Feedback ────────────────/Loading/Segmented bar',
  '─── Feedback ────────────────/Loading/Skeleton',
  '─── Feedback ────────────────/Loading/Spinner',
  '─── Feedback ────────────────/Loading/Spinner indeterminate',
  '─── Feedback ────────────────/Loading/Square skeleton',
  '─── Feedback ────────────────/Loading/Text skeleton',
  '─── Feedback ────────────────/Placeholder page',
  '─── Feedback ────────────────/State/Empty state section',
  '─── Feedback ────────────────/State/State section',
  '─── Feedback ────────────────/Toast/Compact toast',
  '─── Feedback ────────────────/Toast/Inline toast',
  '─── Feedback ────────────────/Toast/Toast',
  '─── Feedback ────────────────/Unsaved changes guard',
  '─── Feedback ────────────────/Update gate',
  '─── Form ────────────────────/Combobox',
  '─── Form ────────────────────/Dropdown/Dropdown',
  '─── Form ────────────────────/Dropdown/Icon dropdown',
  '─── Form ────────────────────/Dropdown/Tag dropdown',
  '─── Form ────────────────────/Dropdown/Text dropdown',
  '─── Form ────────────────────/File uploader/Drop zone',
  '─── Form ────────────────────/Inline editable text',
  '─── Form ────────────────────/Number input',
  '─── Form ────────────────────/Stepper',
  '─── Form ────────────────────/Text area',
  '─── Form ────────────────────/Text input/Pin input',
  '─── Form ────────────────────/Text input/Tag input',
  '─── Form ────────────────────/Text input/Text input',
  '─── Navigation ──────────────/Breadcrumb',
  '─── Navigation ──────────────/Top navigation',
  '─── Overlay ─────────────────/Popover/Base popover',
  '─── Overlay ─────────────────/Popover/Popover container',
  '─── Overlay ─────────────────/Tooltip/Rich tooltip container',
  '─── Overlay ─────────────────/Tooltip/Select tooltip',
  '─── Overlay ─────────────────/Tooltip/Simple tooltip container',
];

/// The Stratum design file the pages link into.
const _figmaFileKey = 'wjRe9eL7863nMRfFats8jZ';

/// Whether [link] points into the Stratum Figma file at a node, written as two
/// numbers joined by a hyphen, or a comma-separated list of such ids.
bool _isStratumFigmaLink(Uri link) =>
    link.host == 'www.figma.com' &&
    link.pathSegments.length >= 2 &&
    link.pathSegments[0] == 'design' &&
    link.pathSegments[1] == _figmaFileKey &&
    RegExp(r'^\d+-\d+(,\d+-\d+)*$')
        .hasMatch(link.queryParameters['node-id'] ?? '');

bool _hasNoFigma(Component component) =>
    component.path == CatalogFolder.layoutPrimitives ||
    _noFigmaPages.contains(component.fullPath);

void main() {
  test('the catalog holds component pages besides Foundation', () {
    expect(components.where((c) => !isFoundation(c)), isNotEmpty);
  });

  test('every catalog page keeps the story set', () {
    final problems = {
      for (final component in components)
        if (!isFoundation(component))
          component.fullPath: storySetProblems(component),
    };

    expect(
      problems.entries.where((entry) => entry.value.isNotEmpty),
      isEmpty,
      reason: '$problems',
    );
  });

  test('no catalog story is named like a recipe', () {
    final named = [
      for (final component in components)
        for (final story in component.stories)
          if (story.name.startsWith('Recipe')) story.path,
    ];

    expect(named, isEmpty);
  });

  test('every Example scenario is an ExampleScenario named "<App type> - '
      '<use>", with a distinct App type per page', () {
    final namePattern = RegExp(r'^[^:/]+ - [^/]+$');
    final problems = <String>[];
    for (final component in components) {
      if (isFoundation(component) || isTileGridPage(component)) continue;
      final scenarios = [
        for (final story in component.stories)
          if (story.name == StoryNames.example)
            for (final scenario in story.scenarios)
              if (scenario is RealUsesScenario)
                ...scenario.examples
              else
                scenario,
      ];
      final appTypes = <String>[];
      for (final scenario in scenarios) {
        final label = '${component.fullPath}: "${scenario.name}"';
        if (scenario is! ExampleScenario) {
          problems.add('$label is not an ExampleScenario');
        }
        if (StoryNames.recipeScenarios.contains(scenario.name)) continue;
        if (isGalleryPage(component)) continue;
        if (!namePattern.hasMatch(scenario.name)) {
          problems.add('$label does not read "<App type> - <use>"');
          continue;
        }
        appTypes.add(scenario.name.split(' - ').first.trim().toLowerCase());
      }
      if (appTypes.toSet().length != appTypes.length) {
        problems.add('${component.fullPath}: App types repeat in $appTypes');
      }
    }

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('every page shows its examples together on the one "Real uses" '
      'scenario, unless it is listed as not moved yet', () {
    final apart = [
      for (final component in components)
        if (_listsExamplesApart(component)) component.fullPath,
    ];

    expect(
      apart,
      unorderedEquals(_pagesNotMoved),
      reason:
          'pass the examples of a new or changed page to exampleScenarios; '
          'take a page that does so off _pagesNotMoved, and add none',
    );
  });

  test('a page with "Real uses" lists no other example that fits on it', () {
    ExampleScenario<SizedBox, StoryArgs<SizedBox>> example(
      String name, {
      bool needsWholeStage = false,
    }) => ExampleScenario(
      name: name,
      scene: (_) => const SizedBox(),
      needsWholeStage: needsWholeStage,
    );
    Component page(Scenario<SizedBox, StoryArgs<SizedBox>> last) => Component(
      name: 'Stub',
      path: 'Display',
      stories: [
        _ExampleStub([
          ...exampleScenarios([example('A - one'), example('B - two')]),
          last,
        ]),
      ],
    );

    expect(_listsExamplesApart(page(example('C - three'))), isTrue);
    expect(
      _listsExamplesApart(
        page(SceneScenario(name: 'Plain', scene: (_) => const SizedBox())),
      ),
      isTrue,
    );
    expect(
      _listsExamplesApart(page(example('C - stage', needsWholeStage: true))),
      isFalse,
    );
  });

  test(
    'no scenario name holds a colon, so every page opens in the browser',
    () {
      final named = [
        for (final component in components)
          for (final story in component.stories)
            for (final scenario in story.scenarios)
              '${story.path}: "${scenario.name}"',
      ];

      expect(
        named.where((label) => label.contains(':', label.indexOf('"'))),
        isEmpty,
      );
    },
  );

  test('the Icons, Country flags, and Payment pages are the catalog tile-grid '
      'pages', () {
    expect([
      for (final component in components.where(isTileGridPage)) component.name,
    ], unorderedEquals(['Icons', 'Country flags', 'Payment']));
  });

  test('only the Playground shows knobs', () {
    // A tile-grid page has no Playground: its one Grid story shows the knobs.
    final shown = {
      for (final component in components)
        if (!isFoundation(component) && !isTileGridPage(component))
          for (final story in component.stories)
            if (story.name != StoryNames.playground &&
                story.args.safeList.isNotEmpty)
              story.path: [for (final arg in story.args.safeList) arg.name],
    };

    expect(
      shown,
      isEmpty,
      reason:
          'these stories show knobs that change '
          'nothing: $shown',
    );
  });

  test('every catalog page has a description', () {
    final missing = [
      for (final component in components)
        if (!isFoundation(component) && component.docComment == null)
          component.fullPath,
    ];

    expect(missing, isEmpty, reason: 'no /// summary on: $missing');
  });

  test('every Playground size knob starts empty', () {
    final started = {
      for (final component in components)
        for (final story in component.stories)
          if (story.name == StoryNames.playground)
            for (final arg in story.args.safeList)
              if (arg.name == 'size' && arg is NullableEnumArg<WidgetSize>)
                story.path: arg.value,
    };

    expect(started, isNotEmpty);
    expect(
      started.entries.where((entry) => entry.value != null),
      isEmpty,
      reason: 'these Playground size knobs start set: $started',
    );
  });

  test('every component page opens its docs in the standard block order', () {
    final standard = [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DescriptionDocBlock,
      UsageDocBlock,
      DoDontDocBlock,
      AccessibilityNotesDocBlock,
      PropsDocBlock,
    ];
    // A tile-grid page reads its dartdoc, lists no dos and don'ts, and has no
    // props table: its knobs sit on the one Grid story.
    final tileGrid = [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DartCommentDocBlock,
      UsageDocBlock,
      AccessibilityNotesDocBlock,
    ];
    final problems = <String>[];
    for (final component in components) {
      if (isFoundation(component)) continue;
      final builder = component.docsBuilder;
      if (builder == null) {
        problems.add('${component.fullPath}: no docsBuilder');
        continue;
      }
      final blocks = builder([]);
      final types = [for (final block in blocks) block.runtimeType];
      final expected = isTileGridPage(component) ? tileGrid : standard;
      if (!_sameTypes(types, expected)) {
        problems.add('${component.fullPath}: docs read $types');
        continue;
      }
      final figma = (blocks[1] as FigmaLinkDocBlock).figma;
      if (_hasNoFigma(component) != (figma == null)) {
        problems.add(
          '${component.fullPath}: Figma link is '
          '${figma == null ? 'missing' : 'set on a no-Figma page'}',
        );
      }
      if (figma != null && !_isStratumFigmaLink(figma)) {
        problems.add('${component.fullPath}: Figma link is "$figma"');
      }
    }

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('every component page sits in a catalog section and the tree orders '
      'it', () {
    final labels = {for (final section in CatalogSection.values) section.label};
    final outside = [
      for (final component in components)
        if (!labels.contains(component.path.split('/').first))
          component.fullPath,
    ];

    expect(outside, isEmpty, reason: 'no section holds: $outside');
    final ordered = orderBySection(components);
    expect(
      [for (final component in ordered) component.fullPath],
      unorderedEquals([for (final component in components) component.fullPath]),
    );
  });
}

/// An Example story that only holds its scenarios.
class _ExampleStub extends Story<SizedBox, StoryArgs<SizedBox>> {
  _ExampleStub(List<Scenario<SizedBox, StoryArgs<SizedBox>>> scenarios)
    : super(
        name: StoryNames.example,
        args: const _NoArgs(),
        builder: (_, _) => const SizedBox(),
        scenarios: scenarios,
      );
}

class _NoArgs extends StoryArgs<SizedBox> {
  const _NoArgs();

  @override
  List<Arg?> get list => const [];
}

/// Whether an Example story of [component] lists apart an example that fits
/// on the "Real uses" page: any one beside that page, or a second one without
/// it.
bool _listsExamplesApart(Component component) => component.stories.any((story) {
  if (story.name != StoryNames.example) return false;
  final apart = story.scenarios
      .whereType<SceneScenario>()
      .where(
        (scenario) =>
            scenario is! RealUsesScenario &&
            scenario is! ExampleGalleryScenario &&
            !(scenario is ExampleScenario && scenario.needsWholeStage),
      )
      .length;
  return apart > (story.scenarios.any((s) => s is RealUsesScenario) ? 0 : 1);
});

bool _sameTypes(List<Type> actual, List<Type> expected) =>
    actual.length == expected.length &&
    [for (var i = 0; i < actual.length; i++) actual[i] == expected[i]]
        .every((same) => same);
