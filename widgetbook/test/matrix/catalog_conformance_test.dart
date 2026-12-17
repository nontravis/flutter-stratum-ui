import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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

/// The catalog pages that draw no Figma node: the layout primitives that
/// wrap a Flutter widget, and the pages with no design.
final _noFigmaPages = <String>{
  '${CatalogSection.display.label}/Media viewer',
  '${CatalogSection.layout.label}/ColumnLayout',
  '${CatalogSection.layout.label}/ContainerLayout',
  '${CatalogSection.layout.label}/CustomScrollViewLayout',
  '${CatalogSection.layout.label}/FlexLayout',
  '${CatalogSection.layout.label}/GridViewLayout',
  '${CatalogSection.layout.label}/IndexedStackLayout',
  '${CatalogSection.layout.label}/ListViewLayout',
  '${CatalogSection.layout.label}/ModalLayout',
  '${CatalogSection.layout.label}/NestedScrollViewLayout',
  '${CatalogFolder.layouts}/PageLayout',
  '${CatalogSection.layout.label}/PageViewLayout',
  '${CatalogSection.layout.label}/ReorderableListViewLayout',
  '${CatalogSection.layout.label}/RowLayout',
  '${CatalogSection.layout.label}/SplitLayout',
  '${CatalogSection.layout.label}/StackLayout',
  '${CatalogSection.layout.label}/WrapLayout',
  '${CatalogFolder.chat}/Chat view',
  '${CatalogFolder.link}/Linkified text',
  '${CatalogSection.display.label}/QR code',
  '${CatalogSection.display.label}/Barcode',
  '${CatalogSection.feedback.label}/Placeholder page',
  '${CatalogFolder.loading}/Skeleton',
  '${CatalogSection.feedback.label}/Update gate',
  '${CatalogSection.utility.label}/Web view',
  '${CatalogSection.utility.label}/Web zoom',
};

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

  test('every Example scenario is an ExampleScenario named "<App type> - '
      '<use>", with a distinct App type per page', () {
    final namePattern = RegExp(r'^[^:/]+ - [^/]+$');
    final problems = <String>[];
    for (final component in components) {
      if (isFoundation(component) || isTileGridPage(component)) continue;
      final scenarios = [
        for (final story in component.stories)
          if (story.name == StoryNames.example) ...story.scenarios,
      ];
      final appTypes = <String>[];
      for (final scenario in scenarios) {
        final label = '${component.fullPath}: "${scenario.name}"';
        if (scenario is! ExampleScenario) {
          problems.add('$label is not an ExampleScenario');
        }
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

bool _sameTypes(List<Type> actual, List<Type> expected) =>
    actual.length == expected.length &&
    [for (var i = 0; i < actual.length; i++) actual[i] == expected[i]]
        .every((same) => same);
