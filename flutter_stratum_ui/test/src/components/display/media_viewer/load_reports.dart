import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';
import 'package:meta/meta.dart' show isTest;

/// A widget test whose file loads may fail: it drops the report of each failed
/// load, and every other error still fails the test.
@isTest
void testFailedLoads(String description, WidgetTesterCallback body) {
  testWidgets(description, (tester) async {
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      final context = details.context?.toDescription();
      if (context != 'while loading a media viewer file') {
        onError?.call(details);
      }
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = onError;
    }
  });
}
