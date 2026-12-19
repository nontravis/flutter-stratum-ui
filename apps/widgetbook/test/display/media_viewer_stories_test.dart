import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_flight.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/media_viewer.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.MediaViewerComponent;

const _frame = Duration(milliseconds: 60);

Rect _rectOf(WidgetTester tester, Element element) =>
    tester.getRect(find.byElementPredicate((e) => e == element));

/// The rects of the launcher's resting thumbnails.
List<Rect> _thumbnails(WidgetTester tester) => [
  for (final e in find.byType(StratumImage).evaluate()) _rectOf(tester, e),
];

/// The rect of the picture the open or close flight draws.
Rect? _flyingRect(WidgetTester tester) {
  final picture = find.descendant(
    of: find.byType(MediaViewerFlight),
    matching: find.byType(RawImage),
  );
  return picture.evaluate().isEmpty ? null : tester.getRect(picture.first);
}

void _expectFlying(Rect? flying, Rect thumbnail, Size window, String when) {
  expect(flying, isNotNull, reason: 'no picture flies $when');
  expect(
    flying!.width,
    allOf(greaterThan(thumbnail.width), lessThan(window.width)),
    reason: '$when: picture $flying, thumbnail $thumbnail, window $window',
  );
  expect(
    flying.height,
    allOf(greaterThan(thumbnail.height), lessThan(window.height)),
    reason: '$when: picture $flying, thumbnail $thumbnail, window $window',
  );
}

Future<List<Rect>> _openPlayground(WidgetTester tester) async {
  await openStory<StratumImage>(
    tester,
    '${_page.fullPath}/${StoryNames.playground}',
    catalog: [_page],
  );
  return _thumbnails(tester);
}

Size _windowOf(WidgetTester tester) =>
    tester.view.physicalSize / tester.view.devicePixelRatio;

void main() {
  testWidgets('the viewer opened from a stage page flies from the '
      'thumbnail', (tester) async {
    final resting = await _openPlayground(tester);

    await tester.tap(find.byType(StratumImage).first);
    await tester.pump();
    await tester.pump(_frame);

    _expectFlying(
      _flyingRect(tester),
      resting.first,
      _windowOf(tester),
      'mid-open',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('the viewer closed on a stage page flies back to the '
      'thumbnail', (tester) async {
    final resting = await _openPlayground(tester);
    await tester.tap(find.byType(StratumImage).first);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(_frame);

    _expectFlying(
      _flyingRect(tester),
      resting.first,
      _windowOf(tester),
      'mid-close',
    );
    await tester.pumpAndSettle();
  });
}
