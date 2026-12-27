import 'package:fake_async/fake_async.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_close_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const time = Duration(seconds: 4);

  /// A four-second timer counting its ends into [ends].
  ToastCloseTimer timer(List<int> ends) =>
      ToastCloseTimer(time, () => ends.add(1));

  test('the end runs once, when the time is up', () {
    fakeAsync((async) {
      final ends = <int>[];
      timer(ends).start();

      async.elapse(const Duration(milliseconds: 3999));
      expect(ends, isEmpty);
      async.elapse(const Duration(milliseconds: 1));
      expect(ends, hasLength(1));
      async.elapse(const Duration(seconds: 20));
      expect(ends, hasLength(1));
    });
  });

  test('a pause holds the time left until the next start', () {
    fakeAsync((async) {
      final ends = <int>[];
      final closeTimer = timer(ends)..start();

      async.elapse(const Duration(seconds: 3));
      closeTimer.pause();
      async.elapse(const Duration(seconds: 10));
      expect(ends, isEmpty);
      closeTimer.start();
      async.elapse(const Duration(milliseconds: 999));
      expect(ends, isEmpty);
      async.elapse(const Duration(milliseconds: 1));
      expect(ends, hasLength(1));
    });
  });

  test('a start while running adds nothing', () {
    fakeAsync((async) {
      final ends = <int>[];
      final closeTimer = timer(ends)..start();

      async.elapse(const Duration(seconds: 2));
      closeTimer.start();
      expect(async.pendingTimers, hasLength(1));
      async.elapse(const Duration(seconds: 2));
      expect(ends, hasLength(1));
      async.elapse(const Duration(seconds: 20));
      expect(ends, hasLength(1));
    });
  });

  test('a cancelled timer never ends, and a later start does nothing', () {
    fakeAsync((async) {
      final ends = <int>[];
      timer(ends)
        ..start()
        ..cancel()
        ..start();

      expect(async.pendingTimers, isEmpty);
      async.elapse(const Duration(seconds: 20));
      expect(ends, isEmpty);
    });
  });
}
