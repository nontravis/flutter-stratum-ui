import 'dart:async';

import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/display/circle_avatar.stories.dart'
    as circle;
import 'package:stratum_ui_widgetbook/display/image.stories.dart' as image;
import 'package:stratum_ui_widgetbook/display/image_knobs.dart';
import 'package:stratum_ui_widgetbook/display/sample_load.dart';
import 'package:stratum_ui_widgetbook/display/squared_avatar.stories.dart'
    as squared;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

void main() {
  testWidgets('the image page shows the failed look for a too large picture', (
    tester,
  ) async {
    final page = image.StratumImageComponent;
    await openStory<StratumImage>(
      tester,
      '${page.fullPath}/${StoryNames.playground}',
      catalog: [page],
    );
    expect(find.text('Image unavailable'), findsNothing);

    await pickKnob(tester, 'image', tooLargePreset.name);

    expect(find.text('Image unavailable'), findsOneWidget);
  });

  testWidgets('the circle avatar page shows the initials for a too large '
      'picture', (tester) async {
    final page = circle.StratumCircleAvatarComponent;
    await openStory<StratumCircleAvatar>(
      tester,
      '${page.fullPath}/${StoryNames.playground}',
      catalog: [page],
    );
    expect(find.text('JC'), findsNothing);

    await pickKnob(tester, 'image', tooLargePreset.name);

    expect(find.text('JC'), findsOneWidget);
  });

  testWidgets('the squared avatar page shows the initials for a too large '
      'picture', (tester) async {
    final page = squared.StratumSquaredAvatarComponent;
    await openStory<StratumSquaredAvatar>(
      tester,
      '${page.fullPath}/${StoryNames.playground}',
      catalog: [page],
    );
    expect(find.text('AS'), findsNothing);

    await pickKnob(tester, 'image', tooLargePreset.name);

    expect(find.text('AS'), findsOneWidget);
  });

  // A delayed load hides the bytes from the component's guard on the web.
  testWidgets('a delayed load refuses a too large picture', (tester) async {
    final picture = LoadingPicture(tooLargePicture, SampleLoad.instant);
    final failure = await tester.runAsync(() {
      final result = Completer<Object?>();
      picture
          .resolve(ImageConfiguration.empty)
          .addListener(
            ImageStreamListener(
              (_, _) => result.complete(null),
              onError: (error, _) => result.complete(error),
            ),
          );
      return result.future;
    });

    expect(failure, isA<PictureRefusedError>());
    imageCache.clear();
  });
}
