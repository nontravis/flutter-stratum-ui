import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _appFill = Color(0xFF112233);
const _appLabel = Color(0xFFAA0000);
const _ownFill = Color(0xFF445566);

final _chips = <(Type, Widget Function(StratumChipStyle? style))>[
  (StratumBadge, (style) => StratumBadge(label: 'Text', customStyle: style)),
  (StratumCounter, (style) => StratumCounter(count: 3, customStyle: style)),
  (StratumTag, (style) => StratumTag(label: 'Text', customStyle: style)),
  (
    StratumStatusIndicator,
    (style) => StratumStatusIndicator(label: 'Text', customStyle: style),
  ),
];

Widget _host(Widget chip, {Map<Type, Object> parts = const {}}) => themedHost(
  StratumComponentDefaults(styles: const {}, parts: parts, child: chip),
);

Color? _fill(WidgetTester tester, Type type) => tester
    .widget<ContainerLayout>(
      find
          .descendant(
            of: find.byType(type),
            matching: find.byType(ContainerLayout),
          )
          .first,
    )
    .style
    ?.backgroundColor;

Color? _labelColor(WidgetTester tester, Type type) => tester
    .widget<Text>(
      find.descendant(of: find.byType(type), matching: find.byType(Text)).first,
    )
    .style
    ?.color;

void main() {
  group('the chip components read the app-wide chip style', () {
    for (final (type, build) in _chips) {
      testWidgets('$type: the app-wide style reaches it and its own '
          'customStyle wins field by field', (tester) async {
        const appWide = StratumChipStyle(
          box: WidgetStyle(backgroundColor: _appFill),
          labelColor: _appLabel,
        );
        await tester.pumpWidget(_host(build(null), parts: {type: appWide}));
        expect(_fill(tester, type), isSameColorAs(_appFill));
        expect(_labelColor(tester, type), isSameColorAs(_appLabel));

        await tester.pumpWidget(
          _host(
            build(
              const StratumChipStyle(
                box: WidgetStyle(backgroundColor: _ownFill),
              ),
            ),
            parts: {type: appWide},
          ),
        );
        expect(_fill(tester, type), isSameColorAs(_ownFill));
        expect(_labelColor(tester, type), isSameColorAs(_appLabel));
      });

      testWidgets('$type: a WidgetStyle registered under it in the styles '
          'map throws', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumComponentDefaults(
              styles: {type: const WidgetStyle(backgroundColor: _appFill)},
              child: build(null),
            ),
          ),
        );
        expect(tester.takeException(), isA<FlutterError>());
      });
    }
  });
}
