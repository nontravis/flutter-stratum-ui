import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_adapter.dart';

/// Makes every file drop area take no OS drag, for a widget test.
///
/// The native drop bridge does not load on the host Dart VM, so a test that
/// builds a drop zone throws without this. Call it once, such as in
/// `flutter_test_config.dart`; it lasts for the whole test process.
void useInertFileDropBridge() {
  defaultFileDropAdapter = const InertFileDropAdapter();
}
