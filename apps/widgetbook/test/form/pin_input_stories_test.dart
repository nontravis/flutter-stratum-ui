import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/form/pin_input.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.StratumPinInputComponent;

void main() {
  testWidgets('the Variants frame shows the whole outside border of the first '
      'cell and keeps the field at 320', (tester) async {
    await openStory<StratumPinInput>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: [_page],
    );

    final field = find.byType(StratumPinInput).first;
    // Each cell wears one focus border, at the cell's own bounds.
    final cell = find
        .descendant(of: field, matching: find.byType(StratumFocusBorder))
        .first;
    // In the scrolling row's own pixels: the preview scales the global ones.
    final origin = tester
        .renderObject<RenderBox>(cell)
        .localToGlobal(
          Offset.zero,
          ancestor: tester.renderObject(
            find.ancestor(of: field, matching: find.byType(Scrollable)).first,
          ),
        );
    final border = StratumTheme.of(tester.element(cell)).border.md;

    expect(tester.getSize(field).width, 320);
    expect(origin.dx, greaterThanOrEqualTo(border - precisionErrorTolerance));
    expect(origin.dy, greaterThanOrEqualTo(border - precisionErrorTolerance));
  });
}
