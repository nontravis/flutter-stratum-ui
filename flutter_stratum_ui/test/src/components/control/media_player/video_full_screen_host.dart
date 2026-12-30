import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/system/system_style_fakes.dart';
import 'media_player_host.dart';

/// [child] on a page of an app whose theme sits above its navigator, as a
/// real app's does, so a route pushed over the page has it too.
Widget fullScreenApp(
  Widget child, {
  SystemStyle? systemStyle,
  GlobalKey<NavigatorState>? navigatorKey,
  double width = 320,
  StratumThemeSet? themes,
  ThemeMode themeMode = ThemeMode.light,
}) => systemStyleApp(
  themes: themes,
  themeMode: themeMode,
  systemStyle: systemStyle,
  navigatorKey: navigatorKey,
  home: Material(
    child: HitOnlyRegion(
      child: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  ),
);

/// The button that opens full screen.
Finder get enterButton => button('Full screen');

/// The button that leaves it.
Finder get exitButton => button('Exit full screen');

/// Presses the full screen button, and waits for the route.
Future<void> enterFullScreen(WidgetTester tester) async {
  await tester.tap(enterButton);
  await tester.pumpAndSettle();
}
