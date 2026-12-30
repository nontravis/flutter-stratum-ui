import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'media_player_host.dart';

void main() {
  testWidgets('both times take the form the length asks for', (tester) async {
    Future<void> show(Duration position, Duration duration) =>
        tester.pumpWidget(
          playerHost(
            player(readyController(position: position, duration: duration)),
          ),
        );

    await show(
      const Duration(seconds: 5),
      const Duration(minutes: 59, seconds: 59),
    );
    expect(find.text('00:05'), findsOneWidget);
    expect(find.text('59:59'), findsOneWidget);

    await show(const Duration(seconds: 5), const Duration(hours: 1));
    expect(find.text('0:00:05'), findsOneWidget);
    expect(find.text('1:00:00'), findsOneWidget);

    await show(
      const Duration(minutes: 25, milliseconds: 900),
      const Duration(hours: 2, minutes: 3, seconds: 4),
    );
    expect(find.text('0:25:00'), findsOneWidget);
    expect(find.text('2:03:04'), findsOneWidget);
  });

  testWidgets('the digits are tabular on any text style', (tester) async {
    await tester.pumpWidget(
      themedHost(
        Builder(
          builder: (context) => MediaTimeText(
            time: const Duration(seconds: 9),
            duration: null,
            style: StratumTextStyle.body.s14.regular.build(context),
          ),
        ),
      ),
    );

    expect(
      tester.widget<Text>(find.text('00:09')).style!.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  testWidgets('with no length only the past time shows', (tester) async {
    await tester.pumpWidget(
      playerHost(
        player(
          readyController(
            position: const Duration(seconds: 25),
            duration: null,
          ),
        ),
      ),
    );

    expect(find.text('00:25'), findsOneWidget);
    expect(find.textContaining(':'), findsOneWidget);
  });
}
