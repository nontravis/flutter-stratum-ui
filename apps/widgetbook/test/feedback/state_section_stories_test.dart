import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/empty_state_section.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/empty_state_section.stories.dart'
    as empty;
import 'package:stratum_ui_widgetbook/feedback/state_section.stories.dart'
    as section;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';

import '../support/open_story.dart';
import 'gallery_support.dart' show openGallery, press;

final _page = section.StratumStateSectionComponent;

Future<void> _openGallery(WidgetTester tester) =>
    openScenario<StratumStateSection>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: [_page],
    );

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await _openGallery(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      [
        'No pull requests yet',
        'No people on a list yet',
        'A profile is ready',
        'No contacts yet',
        'No match for a filter',
        'No notifications yet',
      ],
    );
  });

  testWidgets('each example draws the graphic and the buttons Figma draws', (
    tester,
  ) async {
    await _openGallery(tester);

    final sections = tester
        .widgetList<StratumStateSection>(find.byType(StratumStateSection))
        .toList();

    expect(
      [for (final each in sections) (each.icon as Icon?)?.icon],
      [
        PhosphorIconsRegular.gitPullRequest,
        null,
        null,
        null,
        null,
        PhosphorIconsRegular.bell,
      ],
    );
    expect(
      [for (final each in sections) each.illustration != null],
      [false, true, false, true, false, false],
    );
    expect(
      [
        for (final each in sections)
          each.actions is StratumStateSlot ? 'slot' : 'buttons',
      ],
      ['buttons', 'slot', 'slot', 'slot', 'slot', 'buttons'],
    );
    for (final label in [
      'New pull request',
      'Learn more',
      'Add person',
      'Browse jobs',
      'View my profile',
      'Connect Google account',
      'Connect Microsoft account',
      'Clear filters',
      'Go to settings',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('each state page has a Variants cell with its own icon', (
    tester,
  ) async {
    for (final page in [_page, empty.StratumEmptyStateSectionComponent]) {
      await openStory<VariantsGrid>(
        tester,
        '${page.fullPath}/${StoryNames.variants}',
        catalog: [page],
      );

      final cells = tester
          .widget<VariantsGrid>(find.byType(VariantsGrid))
          .sections
          .singleWhere((section) => section.title == 'icon')
          .cells;
      expect(cells, hasLength(1), reason: page.name);
    }
  });

  testWidgets('the state Playground draws the picked icon', (tester) async {
    await openStory<StratumStateSection>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: const {'icon': 'Bell', 'type': 'icon'},
      catalog: [_page],
    );

    expect(find.byIcon(PhosphorIconsRegular.bell), findsOneWidget);
  });

  testWidgets('the empty state Playground draws the picked icon', (
    tester,
  ) async {
    final page = empty.StratumEmptyStateSectionComponent;
    await openStory<StratumEmptyStateSection>(
      tester,
      '${page.fullPath}/${StoryNames.playground}',
      knobs: const {'icon': 'Bell'},
      catalog: [page],
    );

    expect(find.byIcon(PhosphorIconsRegular.bell), findsOneWidget);
  });

  testWidgets('each example draws the large size whatever the toolbar size', (
    tester,
  ) async {
    await _openGallery(tester);

    expect(
      tester
          .widgetList<StratumStateSection>(find.byType(StratumStateSection))
          .map((section) => section.size),
      List.filled(6, WidgetSize.large),
    );
  });

  testWidgets('each button reports its press', (tester) async {
    await _openGallery(tester);

    for (final label in [
      'New pull request',
      'Learn more',
      'Add person',
      'Browse jobs',
      'View my profile',
      'Connect Google account',
      'Connect Microsoft account',
      'Clear filters',
      'Go to settings',
    ]) {
      await press(tester, find.text(label));
      expect(find.text('$label called'), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the two contact examples draw two picture files', (
    tester,
  ) async {
    await _openGallery(tester);

    final files = {
      for (final element in find.byType(StratumIllustration).evaluate())
        // Only the theme knows which file a name draws.
        // ignore: invalid_use_of_internal_member
        element.themeData().illustrationFiles[(element.widget
                as StratumIllustration)
            .name
            .key],
    };
    expect(files, hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each example is as wide as Figma draws it', (tester) async {
    await openGallery<StratumStateSection>(tester, _page);

    expect(
      [
        for (final element in find.byType(StratumStateSection).evaluate())
          element.size!.width,
      ],
      [326, 280, 323, 280, 280, 280],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each example draws its picture above its title', (tester) async {
    await openGallery<StratumStateSection>(tester, _page);

    final sections = find.byType(StratumStateSection);
    for (var i = 0; i < 6; i++) {
      final section = sections.at(i);
      final title = tester.widget<StratumStateSection>(section).title;
      final graphic = find.descendant(
        of: section,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is StateIcon ||
              widget is StratumIllustration ||
              widget is Icon &&
                  widget.icon == PhosphorIconsRegular.magnifyingGlass,
        ),
      );
      final text = find.descendant(of: section, matching: find.text(title));
      expect(
        tester.getRect(graphic.first).bottom,
        lessThanOrEqualTo(tester.getRect(text).top),
        reason: title,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });
}
