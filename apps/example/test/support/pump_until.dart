import 'package:flutter_test/flutter_test.dart';

/// Far past any real load, so a busy machine never fails a test by itself.
const _limit = Duration(minutes: 2);

/// Pumps short real delays until [finder] finds something: the splash of a
/// recipe loads its theme on the real event loop.
Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
  final waited = Stopwatch()..start();
  while (finder.evaluate().isEmpty) {
    if (waited.elapsed > _limit) fail('never showed: $finder');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}
