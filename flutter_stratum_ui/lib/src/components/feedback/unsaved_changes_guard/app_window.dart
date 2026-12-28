import 'package:flutter/services.dart';

// An app without the plugin, such as one in a test, answers null.
const _channel = OptionalMethodChannel('stratum_ui/app_window');

/// Whether the macOS app has a window to show a question in, a minimized or
/// hidden one included; true with no plugin to say.
Future<bool> hasOpenAppWindow() async =>
    await _channel.invokeMethod<bool>('hasOpenWindow') ?? true;

/// Tells the macOS runner that a question waits in the window, so that it can
/// bring a minimized or hidden one to the front.
Future<void> reportCloseQuestion() =>
    _channel.invokeMethod<void>('closeQuestionAsked');
