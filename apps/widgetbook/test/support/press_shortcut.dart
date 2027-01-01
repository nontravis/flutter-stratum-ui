import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';

/// Presses [key] with the primary modifier of the test platform, Android, and
/// lets what it closes go; [withShift] holds Shift too. A loading row never
/// settles, so it pumps by time.
Future<void> pressShortcut(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool withShift = false,
}) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  if (withShift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  if (withShift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}
