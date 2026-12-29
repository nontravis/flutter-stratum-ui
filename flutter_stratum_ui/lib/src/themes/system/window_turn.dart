import 'package:flutter/services.dart';

// An app without the plugin, such as one in a test, answers null.
const _channel = OptionalMethodChannel('stratum_ui/window_turn');

/// Turns the iOS window back to landscape or portrait after a rotation lock
/// is lifted, unless the way the phone is held already turns it.
Future<void> turnWindowBack({required bool isLandscape}) =>
    _channel.invokeMethod<void>('turnBack', isLandscape);
