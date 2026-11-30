import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/playground_frame.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' show Component;

import 'support/catalog_pages.dart';
import 'support/open_story.dart';

const _toolbar = {
  'viewport': {'name': 'mobile'},
};

const _mobileStage = Size(390, 844);

/// The pages whose component is a whole screen or an overlay host, so its
/// Playground fills the stage; every other page's component hugs its content.
final _fillPagePaths = {
  '${CatalogSection.feedback.label}/Update gate',
  '${CatalogSection.feedback.label}/Placeholder page',
  '${CatalogSection.feedback.label}/Toast',
  '${CatalogSection.utility.label}/Web view',
  '${CatalogSection.utility.label}/Web zoom',
};

/// The Layout page that hugs and places its layout by the `type` knob, so it
/// is neither centered nor filling; its own page test checks the placement.
final _hugLayoutPagePath = '${CatalogSection.layout.label}/ModalLayout';

bool _fills(Component component) =>
    (component.path.split('/').first == CatalogSection.layout.label &&
        component.fullPath != _hugLayoutPagePath) ||
    _fillPagePaths.contains(component.fullPath);

void main() {
  for (final component in components) {
    if (isFoundation(component) ||
        isTileGridPage(component) ||
        needsBrowser(component.fullPath)) {
      continue;
    }
    testWidgets(
      '${component.fullPath} Playground opens on mobile with no error, '
      'centered or filling as its page allows',
      (tester) async {
        await openStory<PlaygroundFrame>(
          tester,
          '${component.fullPath}/${StoryNames.playground}',
          toolbar: _toolbar,
        );
        final error = tester.takeException();

        final frame = find.byType(PlaygroundFrame);
        expect(frame, findsOneWidget);
        final fills = _fills(component);
        expect(tester.widget<PlaygroundFrame>(frame).fill, fills);

        final stage = find
            .ancestor(of: frame, matching: find.byType(Navigator))
            .first;
        expect(tester.getSize(stage), _mobileStage);
        final child = find.descendant(
          of: frame,
          matching: find.byWidget(tester.widget<PlaygroundFrame>(frame).child),
        );
        if (fills) {
          expect(tester.getSize(child), _mobileStage);
        } else {
          // A component may fill its own width, as a bar does; the frame
          // must still hand it loose constraints on both axes.
          final given = tester.renderObject<RenderBox>(child).constraints;
          expect(given.minWidth, 0, reason: 'stretched on width: $given');
          expect(given.minHeight, 0, reason: 'stretched on height: $given');
          if (component.fullPath != _hugLayoutPagePath) {
            final off = tester.getCenter(child) - tester.getCenter(stage);
            expect(off.distance, lessThan(0.5), reason: 'off center by $off');
          }
        }

        await tester.pumpWidget(const SizedBox());
        await tester.pump(noticeCloseTime);
        expect(error, isNull);
      },
    );
  }
}
