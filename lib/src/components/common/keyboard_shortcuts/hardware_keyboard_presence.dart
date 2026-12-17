import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';

/// Whether a hardware keyboard is in use, one per process.
///
/// On a desktop, always. On iOS and Android, what the package's plugin
/// reports, none until it answers or with no plugin; a simulator or an
/// emulator can report a keyboard that is not there. On the web, at the
/// start and after a hardware key, not after a touch nor a soft key.
/// Follows the platform from its first listener to its last.
@internal
final class HardwareKeyboardPresence extends ChangeNotifier
    implements ValueListenable<bool> {
  new _();

  static final HardwareKeyboardPresence instance = ._();

  /// Stops following the platform and forgets every listener count, so a
  /// failed test that skipped its unmount leaves the next one a fresh start.
  @visibleForTesting
  static void debugReset() => instance._stop();

  static const _channel = MethodChannel('stratum_ui/hardware_keyboard');

  static bool get _followsPlugin =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  int _listenerCount = 0;

  /// Counts the starts, so an answer to an earlier start is dropped.
  int _start = 0;

  /// Whether the plugin reported a change since the start, which outdates
  /// its answer to the start-up question.
  bool _hasReportedChange = false;

  /// Whether a keyboard is in use while following; null while not.
  bool? _value;

  /// Whether a keyboard is in use; with no listener, the start value of the
  /// platform.
  @override
  bool get value => _value ?? !_followsPlugin;

  /// Whether the caps show under [visibility].
  bool showsHintsUnder(StratumShortcutHintVisibility visibility) =>
      switch (visibility) {
        .auto => value,
        .always => true,
        .never => false,
      };

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    if (_listenerCount++ == 0) _follow();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (_listenerCount > 0 && --_listenerCount == 0) _stop();
  }

  void _follow() {
    _start++;
    _value = !_followsPlugin;
    if (kIsWeb) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
      HardwareKeyboard.instance.addHandler(_onKey);
    } else if (_followsPlugin) {
      _hasReportedChange = false;
      _channel.setMethodCallHandler(_onPluginCall);
      unawaited(_askPlugin(_start));
    }
  }

  void _stop() {
    _listenerCount = 0;
    if (_value == null) return;
    _value = null;
    if (kIsWeb) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
      HardwareKeyboard.instance.removeHandler(_onKey);
    } else {
      _channel.setMethodCallHandler(null);
    }
  }

  void _set(bool isInUse) {
    if (isInUse == _value) return;
    _value = isInUse;
    notifyListeners();
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent && event.kind == PointerDeviceKind.touch) {
      _set(false);
    }
  }

  bool _onKey(KeyEvent event) {
    if (isHardwareKeyEvent(event)) _set(true);
    return false;
  }

  /// Whether [event] comes from an identified physical key, as a hardware
  /// keyboard's events do; a soft keyboard's go through the input method as
  /// unidentified or process keys.
  @visibleForTesting
  static bool isHardwareKeyEvent(KeyEvent event) =>
      PhysicalKeyboardKey.findKeyByCode(event.physicalKey.usbHidUsage) !=
          null &&
      !_softKeyboardKeys.contains(event.logicalKey);

  static final Set<LogicalKeyboardKey> _softKeyboardKeys = {
    LogicalKeyboardKey.process,
    LogicalKeyboardKey.unidentified,
  };

  Future<void> _onPluginCall(MethodCall call) async {
    if (call.method != 'keyboardConnected') return;
    final isConnected = call.arguments;
    if (isConnected is! bool) return;
    _hasReportedChange = true;
    _set(isConnected);
  }

  /// Asks the plugin once whether a keyboard is connected; with no plugin
  /// to answer, none is.
  Future<void> _askPlugin(int start) async {
    try {
      final isConnected = await _channel.invokeMethod<bool>(
        'isKeyboardConnected',
      );
      if (start != _start || _value == null || _hasReportedChange) return;
      _set(isConnected ?? false);
    } on MissingPluginException {
      // No plugin: no keyboard, which the start value already holds.
    } on PlatformException catch (exception, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: exception,
          stack: stack,
          library: 'flutter_stratum_ui',
          context: ErrorDescription('while asking for a hardware keyboard'),
        ),
      );
    }
  }
}
