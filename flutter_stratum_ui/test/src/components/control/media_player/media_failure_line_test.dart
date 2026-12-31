import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _style = TextStyle(fontSize: 12);

/// The box the retry button draws, without the tap target around it.
Finder get _buttonBox => find.descendant(
  of: find.byType(StratumButton),
  matching: find.byType(StratumInkWell),
);

Future<BuildContext> _pump(
  WidgetTester tester,
  WidgetSize size, {
  required String retryLabel,
  required double width,
}) async {
  await tester.pumpWidget(
    themedHost(
      HitOnlyRegion(
        child: SizedBox(
          width: width,
          child: MediaFailureLine(
            message: 'Failed',
            messageStyle: _style,
            retryLabel: retryLabel,
            gap: 8,
            size: size,
            onRetry: () async {},
          ),
        ),
      ),
    ),
  );
  return tester.element(find.byType(MediaFailureLine));
}

void main() {
  for (final size in [
    WidgetSize.extraTiny,
    WidgetSize.tiny,
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ]) {
    testWidgets('the line counts the ${size.name} retry button at the width '
        'and height it draws', (tester) async {
      final oneLine = await _pump(
        tester,
        size,
        retryLabel: 'Retry',
        width: 400,
      );
      expect(
        MediaFailureLine.leastWidthFor(
          oneLine,
          retryLabel: 'Retry',
          size: size,
        ),
        moreOrLessEquals(tester.getSize(_buttonBox).width),
      );

      const long = 'Try to load the clip again';
      final wrapped = await _pump(tester, size, retryLabel: long, width: 160);
      expect(
        MediaFailureLine.heightFor(
          wrapped,
          width: 160,
          message: 'Failed',
          messageStyle: _style,
          retryLabel: long,
          size: size,
          gap: 8,
        ),
        moreOrLessEquals(tester.getSize(find.byType(MediaFailureLine)).height),
      );
    });
  }
}
