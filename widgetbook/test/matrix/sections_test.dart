import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' show Component;

import '../support/catalog_pages.dart';
import '../support/matrix/accessibility_matrix.dart';
import '../support/matrix/custom_size_matrix.dart';
import '../support/matrix/example_matrix.dart';
import '../support/matrix/playground_frame_matrix.dart';
import '../support/matrix/preset_guard.dart';
import '../support/matrix/variants_matrix.dart';
import '../support/sections/control_pages.dart';
import '../support/sections/disclosure_pages.dart';
import '../support/sections/display_pages.dart';
import '../support/sections/feedback_pages.dart';
import '../support/sections/form_pages.dart';
import '../support/sections/layout_pages.dart';
import '../support/sections/navigation_pages.dart';
import '../support/sections/overlay_pages.dart';
import '../support/sections/utility_pages.dart';

/// The pages of each catalog section that holds pages outside Foundation.
final Map<CatalogSection, List<Component>> _sections = {
  CatalogSection.control: controlPages,
  CatalogSection.disclosure: disclosurePages,
  CatalogSection.display: displayPages,
  CatalogSection.feedback: feedbackPages,
  CatalogSection.form: formPages,
  CatalogSection.layout: layoutPages,
  CatalogSection.navigation: navigationPages,
  CatalogSection.overlay: overlayPages,
  CatalogSection.utility: utilityPages,
};

void main() {
  test("each section list holds that section's pages in catalog order", () {
    for (final MapEntry(key: section, value: pages) in _sections.entries) {
      expect(
        pages,
        components
            .where((c) => c.path.split('/').first == section.label)
            .toList(),
        reason: section.name,
      );
    }
  });

  test('the section lists hold every page outside Foundation', () {
    expect([
      for (final pages in _sections.values) ...pages,
    ], unorderedEquals(components.where((c) => !isFoundation(c))));
  });

  test('the guard reaches the preset knobs of the catalog', () {
    final playgrounds = playgroundCases(components).map((c) => c.story);
    expect(playgrounds, isNotEmpty);
    expect(
      playgrounds.where(
        (story) => story.args.safeList.any((arg) => arg is PresetArgBase),
      ),
      isNotEmpty,
    );
  });

  test('the preset guard shards hold every Playground of the catalog', () {
    expect([
      for (final pages in _sections.values)
        ...playgroundCases(pages).map((c) => c.description),
    ], unorderedEquals(playgroundCases(components).map((c) => c.description)));
  });

  test('the Variants shards hold every Variants case of the catalog', () {
    expect([
      for (final pages in _sections.values)
        ...variantsCases(pages).map((c) => c.description),
    ], unorderedEquals(variantsCases(components).map((c) => c.description)));
  });

  test('the Playground frame shards hold every Playground frame case of the '
      'catalog', () {
    expect(
      [
        for (final pages in _sections.values)
          ...playgroundFrameCases(pages).map((c) => c.description),
      ],
      unorderedEquals(
        playgroundFrameCases(components).map((c) => c.description),
      ),
    );
  });

  test('the custom size shards hold every sized Playground of the catalog', () {
    final cases = customSizeCases(components).map((c) => c.description);
    expect(cases, isNotEmpty);
    expect([
      for (final pages in [
        controlPages,
        disclosurePages,
        displayPages,
        feedbackPages,
        formPages,
        navigationPages,
        overlayPages,
        utilityPages,
      ])
        ...customSizeCases(pages).map((c) => c.description),
    ], unorderedEquals(cases));
  });

  test('the Example shards hold every Example case of the catalog', () {
    expect([
      for (final pages in _sections.values)
        ...exampleCases(pages).map((c) => c.description),
    ], unorderedEquals(exampleCases(components).map((c) => c.description)));
  });

  test(
    'the Accessibility shards hold every Accessibility case of the catalog',
    () {
      expect(
        [
          for (final pages in _sections.values)
            ...accessibilityCases(pages).map((c) => c.description),
        ],
        unorderedEquals(
          accessibilityCases(components).map((c) => c.description),
        ),
      );
    },
  );

  test('every Accessibility scenario runs on every page with a story set', () {
    final pages = components.where(
      (c) =>
          !isFoundation(c) && !isTileGridPage(c) && !needsBrowser(c.fullPath),
    );
    expect(
      accessibilityCases(components),
      hasLength(pages.length * StoryNames.accessibilityScenarios.length),
    );
  });

  test(
    'every Example scenario runs at 2.00x text in Thai and in English only',
    () {
      final scenarios = [
        for (final page in components.where((c) => !needsBrowser(c.fullPath)))
          for (final story in page.stories.where(
            (s) => s.name == StoryNames.example,
          ))
            ...story.scenarios,
      ];
      expect(exampleCases(components), hasLength(2 * scenarios.length));
      expect(exampleCases(components).map((c) => c.setting.textScale).toSet(), {
        '2.00',
      });
    },
  );
}
