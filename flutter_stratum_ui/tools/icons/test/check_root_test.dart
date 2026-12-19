import 'dart:io';

import 'package:stratum_icons_tool/check_root.dart';
import 'package:test/test.dart';

void main() {
  test(
    'keeps an output that climbs out of the package inside the temp dir',
    () {
      final temp = Directory.systemTemp.createTempSync('stratum_check_root_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final root = checkRoot(temp);
      final output = File('${root.path}/../apps/widgetbook/catalog.g.dart')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('x');

      final inside = output.resolveSymbolicLinksSync();
      final tempPath = temp.resolveSymbolicLinksSync();
      expect(inside, startsWith('$tempPath${Platform.pathSeparator}'));
    },
  );
}
