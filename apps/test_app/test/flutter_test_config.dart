import 'dart:async';

import 'package:flutter_stratum_ui/testing.dart';

/// Lets a fixture with a drop zone build here, where the native side of
/// `desktop_drop` is not linked.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  useInertFileDropBridge();
  await testMain();
}
