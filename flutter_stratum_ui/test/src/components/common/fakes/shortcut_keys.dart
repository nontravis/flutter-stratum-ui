import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Presses Command and K, the primary chord of K under macOS, and draws one
/// frame.
Future<void> pressCommandK(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  await tester.pump();
}
