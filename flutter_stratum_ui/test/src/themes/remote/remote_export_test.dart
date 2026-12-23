// Imports the package barrel on purpose, to prove these symbols are public.
// ignore_for_file: stratum_lint/stratum_no_own_barrel_import
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the package exports the remote theme API', () {
    final theme = StratumRemoteTheme(
      id: 'brand',
      bytes: Uint8List(0),
      checksum: 'sha256:x',
    );

    expect(theme.maxEntries, StratumRemoteTheme.defaultMaxEntries);
    expect(StratumRemoteThemeErrorCode.invalidId.key, 'invalid_id');
    expect(StratumRemoteThemeException, isNotNull);
  });
}
