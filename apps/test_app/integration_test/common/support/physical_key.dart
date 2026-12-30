import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _physicalKeys = <LogicalKeyboardKey, PhysicalKeyboardKey>{
  LogicalKeyboardKey.tab: PhysicalKeyboardKey.tab,
  LogicalKeyboardKey.arrowRight: PhysicalKeyboardKey.arrowRight,
  LogicalKeyboardKey.arrowDown: PhysicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowLeft: PhysicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.delete: PhysicalKeyboardKey.delete,
  LogicalKeyboardKey.enter: PhysicalKeyboardKey.enter,
  LogicalKeyboardKey.escape: PhysicalKeyboardKey.escape,
  LogicalKeyboardKey.keyK: PhysicalKeyboardKey.keyK,
  LogicalKeyboardKey.metaLeft: PhysicalKeyboardKey.metaLeft,
};

PhysicalKeyboardKey _physicalKeyOf(LogicalKeyboardKey key) {
  final physicalKey = _physicalKeys[key];
  if (physicalKey == null) {
    throw ArgumentError.value(key, 'key', 'has no physical key listed here');
  }
  return physicalKey;
}

/// Sends keys with their physical key.
///
/// `flutter_test` finds a missing physical key through a key's `debugName`,
/// which is null in a profile build, so a device run needs it passed.
extension PhysicalKeySending on WidgetTester {
  Future<bool> sendPhysicalKeyEvent(
    LogicalKeyboardKey key, {
    String? platform,
  }) => sendKeyEvent(key, platform: platform, physicalKey: _physicalKeyOf(key));

  Future<bool> sendPhysicalKeyDownEvent(
    LogicalKeyboardKey key, {
    String? platform,
  }) => sendKeyDownEvent(
    key,
    platform: platform,
    physicalKey: _physicalKeyOf(key),
  );

  Future<bool> sendPhysicalKeyUpEvent(
    LogicalKeyboardKey key, {
    String? platform,
  }) =>
      sendKeyUpEvent(key, platform: platform, physicalKey: _physicalKeyOf(key));
}
