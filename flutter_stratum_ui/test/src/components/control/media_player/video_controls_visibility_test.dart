import 'package:fake_async/fake_async.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_visibility.dart';
import 'package:flutter_test/flutter_test.dart';

const _second = Duration(seconds: 1);
const _rest = Duration(seconds: 3);
const _almost = Duration(milliseconds: 2999);

/// Runs [body] on a fresh state, which it disposes of.
void _with(void Function(FakeAsync time, VideoControlsVisibility state) body) {
  fakeAsync((time) {
    final state = VideoControlsVisibility();
    body(time, state);
    state.dispose();
  });
}

void main() {
  test('shown at first, and hidden after 3 s of rest', () {
    _with((time, state) {
      var changes = 0;
      state.addListener(() => changes++);
      time.elapse(_almost);
      expect(state.isShown, isTrue);
      time.elapse(const Duration(milliseconds: 1));
      expect(state.isShown, isFalse);
      expect(changes, 1);
    });
  });

  test('each use starts the rest again, and shows what hid', () {
    _with((time, state) {
      time.elapse(_second * 2);
      state.noteUse();
      time.elapse(_almost);
      expect(state.isShown, isTrue);
      time.elapse(_second);
      expect(state.isShown, isFalse);

      state.noteUse();
      expect(state.isShown, isTrue);
      time.elapse(_rest);
      expect(state.isShown, isFalse);
    });
  });

  test('a toggle hides and shows, and a shown one rests again', () {
    _with((time, state) {
      state.toggle();
      expect(state.isShown, isFalse);
      state.toggle();
      expect(state.isShown, isTrue);
      time.elapse(_rest);
      expect(state.isShown, isFalse);
    });
  });

  test('a hold shows, keeps shown past the rest, and a toggle leaves it', () {
    _with((time, state) {
      state
        ..toggle()
        ..hold('menu', isOn: true);
      expect(state.isShown, isTrue);
      time.elapse(_rest * 2);
      expect(state.isShown, isTrue);
      state.toggle();
      expect(state.isShown, isTrue);
    });
  });

  test('the end of the last hold starts a whole rest', () {
    _with((time, state) {
      state
        ..hold('menu', isOn: true)
        ..hold('focus', isOn: true);
      time.elapse(_rest);
      state.hold('menu', isOn: false);
      time.elapse(_rest);
      expect(state.isShown, isTrue);
      state.hold('focus', isOn: false);
      time.elapse(_almost);
      expect(state.isShown, isTrue);
      time.elapse(_second);
      expect(state.isShown, isFalse);
    });
  });

  test('the end of a hold that was not on leaves the rest as it runs', () {
    _with((time, state) {
      time.elapse(_second * 2);
      state.hold('menu', isOn: false);
      time.elapse(_second);
      expect(state.isShown, isFalse);
    });
  });

  test('a screen reader shows what hid, and keeps it until it goes', () {
    _with((time, state) {
      time.elapse(_rest);
      state.isScreenReaderOn = true;
      expect(state.isShown, isTrue);
      state
        ..noteUse()
        ..toggle()
        ..hold('menu', isOn: true)
        ..hold('menu', isOn: false);
      time.elapse(_rest * 2);
      expect(state.isShown, isTrue);
      state.isScreenReaderOn = false;
      time.elapse(_rest);
      expect(state.isShown, isFalse);
    });
  });

  test('a dispose leaves no timer, and a late hold does nothing', () {
    fakeAsync((time) {
      final state = VideoControlsVisibility()
        ..noteUse()
        ..dispose();
      expect(time.pendingTimers, isEmpty);
      // A button that leaves after its player lets go late.
      state.hold('volume', isOn: false);
      expect(time.pendingTimers, isEmpty);
    });
  });
}
