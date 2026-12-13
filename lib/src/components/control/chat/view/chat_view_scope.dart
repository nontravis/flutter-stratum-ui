import 'package:flutter/widgets.dart';

/// Marks the subtree of a `StratumChatView`, which announces a failed send
/// itself, so a `StratumChatStatus` below it stays silent.
///
/// Internal: no barrel exports this file.
class ChatViewScope extends InheritedWidget {
  const new({super.key, required super.child});

  /// Whether a [ChatViewScope] is above [context]; registers no dependency.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ChatViewScope>() != null;

  @override
  bool updateShouldNotify(ChatViewScope oldWidget) => false;
}
