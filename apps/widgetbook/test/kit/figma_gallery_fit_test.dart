import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/popup_menu.stories.dart';
import 'package:stratum_ui_widgetbook/display/avatar_group.stories.dart';
import 'package:stratum_ui_widgetbook/display/badge.stories.dart';
import 'package:stratum_ui_widgetbook/display/circle_avatar.stories.dart';
import 'package:stratum_ui_widgetbook/display/image.stories.dart';
import 'package:stratum_ui_widgetbook/display/large_shortcut_group.stories.dart';
import 'package:stratum_ui_widgetbook/display/media_viewer.stories.dart';
import 'package:stratum_ui_widgetbook/display/shortcut_group.stories.dart';
import 'package:stratum_ui_widgetbook/display/squared_avatar.stories.dart';
import 'package:stratum_ui_widgetbook/display/status_indicator.stories.dart';
import 'package:stratum_ui_widgetbook/display/tag.stories.dart';
import 'package:stratum_ui_widgetbook/display/video.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/alert.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/buffering_bar.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/callout.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/inline_alert.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/inline_callout.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/inline_toast.stories.dart'
    as inline_toast;
import 'package:stratum_ui_widgetbook/feedback/marketing_modal.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/progress_bar.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/segmented_bar.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/spinner.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/state_section.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/toast.stories.dart' as toast;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/finish_pdf.dart';
import '../support/open_story.dart';

/// The pages whose Figma gallery must fit a phone stage. The toast and the
/// inline toast share one catalog component name, so each is named apart.
final _galleries = <String, Component>{
  'Avatar group': StratumAvatarGroupComponent,
  'Badge': StratumBadgeComponent,
  'Circle avatar': StratumCircleAvatarComponent,
  'Large shortcut group': StratumLargeShortcutGroupComponent,
  'Media viewer': MediaViewerComponent,
  'Shortcut group': StratumShortcutGroupComponent,
  'Squared avatar': StratumSquaredAvatarComponent,
  'Status indicator': StratumStatusIndicatorComponent,
  'Tag': StratumTagComponent,
  'Alert': StratumAlertComponent,
  'Buffering bar': StratumBufferingBarComponent,
  'Callout': StratumCalloutComponent,
  'Inline alert': StratumInlineAlertComponent,
  'Inline callout': StratumInlineCalloutComponent,
  'Inline toast': inline_toast.StratumToastHostComponent,
  'Marketing modal': StratumMarketingModalComponent,
  'Progress bar': StratumProgressBarComponent,
  'Segmented bar': StratumSegmentedBarComponent,
  'Spinner': StratumSpinnerComponent,
  'State section': StratumStateSectionComponent,
  'Toast': toast.StratumToastHostComponent,
  'Popup menu': StratumPopupMenuComponent,
  'Image': StratumImageComponent,
  'Video': StratumVideoComponent,
};

/// The room a mark drawn outside an avatar's box needs, in px.
const _markRoom = 8.0;

Future<ExampleGallery> _open(
  WidgetTester tester,
  Component page, {
  String locale = 'en',
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await openScenario<ExampleGallery>(
    tester,
    '${page.fullPath}/${StoryNames.example}',
    figmaExamplesScenarioName,
    toolbar: {
      'viewport': const {'name': 'mobile'},
      'locale': {'name': locale},
    },
    catalog: [page],
  );
  return tester.widget<ExampleGallery>(find.byType(ExampleGallery));
}

Finder _drawingOf(GalleryExample example) => find.byWidgetPredicate(
  (widget) => widget is Builder && widget.builder == example.build,
);

void main() {
  for (final MapEntry(key: name, value: page) in _galleries.entries) {
    for (final locale in ['en', 'th']) {
      testWidgets('the $name examples are no wider than a phone stage '
          '($locale)', (tester) async {
        final gallery = await _open(tester, page, locale: locale);
        final stage = tester.getSize(find.byType(ExampleGallery)).width;

        for (final example in gallery.examples) {
          expect(
            tester.getSize(_drawingOf(example)).width,
            lessThanOrEqualTo(stage),
            reason: example.caption,
          );
        }
        expect(tester.takeException(), isNull);
        if (page == MediaViewerComponent) await finishPdf(tester);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  for (final (name, page, avatar) in [
    ('circle', StratumCircleAvatarComponent, StratumCircleAvatar),
    ('squared', StratumSquaredAvatarComponent, StratumSquaredAvatar),
  ]) {
    testWidgets('each $name avatar example keeps room for its marks', (
      tester,
    ) async {
      final gallery = await _open(tester, page);

      for (final example in gallery.examples) {
        final drawing = _drawingOf(example);
        final box = find.descendant(of: drawing, matching: find.byType(avatar));
        // Sizes, not offsets: the catalog scales the stage.
        expect(
          tester.getSize(drawing),
          tester.getSize(box) + const Offset(_markRoom, _markRoom) * 2,
          reason: example.caption,
        );
        // A hair of slack for that scaling.
        final room = tester.getRect(drawing).inflate(0.01);
        for (final mark
            in find
                .descendant(
                  of: _drawingOf(example),
                  matching: find.byType(StratumCounter),
                )
                .evaluate()) {
          final counter = tester.getRect(find.byWidget(mark.widget));
          expect(room.expandToInclude(counter), room, reason: example.caption);
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
