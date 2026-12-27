import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/icon.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.StratumIconComponent;
final _catalog = [_page];

const _mobile = {
  'viewport': {'name': 'mobile'},
};

void main() {
  test('the Icon page shows the standard story set in order', () {
    expect(_page.stories.map((story) => story.name), [
      StoryNames.playground,
      StoryNames.variants,
      StoryNames.accessibility,
      StoryNames.example,
    ]);
  });

  testWidgets('the Variants story groups the icons by size, style, and '
      'content', (tester) async {
    await openStory<StratumIcon>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    for (final title in ['size', 'style', 'content']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    final icons = tester.widgetList<StratumIcon>(find.byType(StratumIcon));
    expect(
      icons.map((icon) => icon.content.runtimeType).toSet(),
      containsAll([
        StratumIconGlyph,
        StratumIconEmoji,
        StratumIconSquareAvatar,
        StratumIconCircleAvatar,
      ]),
    );
    expect(icons.map((icon) => icon.style).toSet().length, 3);
    expect(
      icons.map((icon) => icon.size),
      containsAll(const [
        WidgetSize.tiny,
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
        WidgetSize.huge,
        WidgetSize.extraHuge,
      ]),
    );
    await tester.pumpWidget(const SizedBox());
  });

  for (final story in [StoryNames.playground, StoryNames.variants]) {
    testWidgets('the Icon $story story draws at the mobile window size with '
        'no overflow', (tester) async {
      await openStory<StratumIcon>(
        tester,
        '${_page.fullPath}/$story',
        toolbar: _mobile,
        catalog: _catalog,
      );

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the Playground content knob picks the part the icon draws', (
    tester,
  ) async {
    for (final (name, type) in [
      ('emoji', StratumIconEmoji),
      ('squareAvatar', StratumIconSquareAvatar),
      ('circleAvatar', StratumIconCircleAvatar),
    ]) {
      await openStory<StratumIcon>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        knobs: {'content': name},
        catalog: _catalog,
      );

      expect(
        tester
            .widget<StratumIcon>(find.byType(StratumIcon))
            .content
            .runtimeType,
        type,
        reason: name,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground decorative knob builds the unnamed form', (
    tester,
  ) async {
    await openStory<StratumIcon>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(
      tester.widget<StratumIcon>(find.byType(StratumIcon)).label,
      isNotNull,
    );

    await openStory<StratumIcon>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'decorative': 'true'},
      catalog: _catalog,
    );
    expect(tester.widget<StratumIcon>(find.byType(StratumIcon)).label, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openScenario<StratumIcon>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: _catalog,
    );

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      ['A row in settings', 'A food category', 'A person with no picture'],
    );
  });

  testWidgets('each tile draws its own content at its own size', (
    tester,
  ) async {
    await openScenario<StratumIcon>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: _catalog,
    );

    expect(
      [
        for (final tile in tester.widgetList<StratumIcon>(
          find.byType(StratumIcon),
        ))
          (tile.content, tile.size),
      ],
      [
        (
          StratumIconContent.icon(
            PhosphorIconsRegular.bell,
            filled: PhosphorIconsFill.bell,
          ),
          WidgetSize.medium,
        ),
        (StratumIconContent.emoji('🍜'), WidgetSize.large),
        (StratumIconContent.circleAvatar(initials: 'AK'), WidgetSize.large),
      ],
    );
  });
}
