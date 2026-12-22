import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final registry = SharedElementRegistry.instance;

  setUp(registry.reset);

  testWidgets('holds a tag in flight only in the view it flies in', (
    tester,
  ) async {
    final other = TestFlutterView(
      view: tester.view,
      platformDispatcher: tester.platformDispatcher,
      display: tester.view.display,
    );

    registry.beginFlight('item', tester.view);

    expect(registry.isInFlight('item', tester.view), isTrue);
    expect(registry.isInFlight('item', other), isFalse);

    registry.endFlight('item', tester.view);
    expect(registry.isInFlight('item', tester.view), isFalse);
  });

  testWidgets('forgets every tag in flight on a reset', (tester) async {
    registry
      ..beginFlight('item', tester.view)
      ..reset();

    expect(registry.isInFlight('item', tester.view), isFalse);
  });
}
