import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/squared_avatar.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.StratumSquaredAvatarComponent;

Future<void> _openGallery(WidgetTester tester) =>
    openScenario<StratumSquaredAvatar>(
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
        'New messages from a person',
        'A person who is online',
        'A person with no picture',
        'A guest with no picture',
        'A person with a new story',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each avatar shows its own picture, letters, and marks', (
    tester,
  ) async {
    await _openGallery(tester);

    final avatars = tester
        .widgetList<StratumSquaredAvatar>(find.byType(StratumSquaredAvatar))
        .toList();
    expect(avatars.map((a) => a.badgeCount), [6, null, null, null, null]);
    expect(avatars.map((a) => a.statusDotColor), [
      null,
      ColorEnum.green,
      null,
      null,
      null,
    ]);
    expect(avatars.map((a) => a.statusRingColor), [
      null,
      null,
      null,
      null,
      StratumBadgeColor.violet,
    ]);
    expect(avatars.map((a) => a.image != null), [
      true,
      true,
      false,
      false,
      true,
    ]);
    expect(avatars.map((a) => a.initials), [null, null, 'BR', 'KY', null]);
    expect(avatars.every((a) => a.size == WidgetSize.large), isTrue);
    expect(avatars[1].statusLabel, 'online');
    expect(avatars[4].statusLabel, 'new story');
    await tester.pumpWidget(const SizedBox());
  });
}
