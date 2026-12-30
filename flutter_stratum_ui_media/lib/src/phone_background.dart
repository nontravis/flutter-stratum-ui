import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Runs [onLeave] when an app on Android or iOS goes to the background; a
/// desktop app or a browser tab out of sight plays on.
@internal
class PhoneBackground with WidgetsBindingObserver {
  /// Needs a widget binding, and listens until [dispose].
  new({required this.onLeave, this.isWeb = kIsWeb}) {
    WidgetsBinding.instance.addObserver(this);
    watching++;
  }

  /// How many listen.
  @visibleForTesting
  static int watching = 0;

  final VoidCallback onLeave;
  final bool isWeb;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final isPhone =
        !isWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (isPhone && state == AppLifecycleState.paused) onLeave();
  }

  void dispose() {
    if (WidgetsBinding.instance.removeObserver(this)) watching--;
  }
}
