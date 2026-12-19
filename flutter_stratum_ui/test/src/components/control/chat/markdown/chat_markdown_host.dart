import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../common/fakes/fake_stratum_theme.dart';

const double hostWidth = 320;

/// [child] in a [hostWidth] wide column at [textScale], on the page color of
/// [theme], else of [fakeTheme].
///
/// With [themes], the app runs in [themeMode] on that set instead, and
/// [ambient] sits between the app and [child] as a Material theme the app did
/// not build from its tokens.
Widget markdownHost(
  Widget child, {
  double textScale = 1,
  StratumThemeData? theme,
  StratumThemeSet? themes,
  ThemeMode themeMode = ThemeMode.light,
  ThemeData? ambient,
}) {
  final active = themes == null
      ? (theme ?? fakeTheme)
      : (themeMode == ThemeMode.dark ? themes.dark! : themes.light);
  final page = Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: Overlay.wrap(
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: ColoredBox(
            color: active.color.background.defaults.normal,
            child: SingleChildScrollView(
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: hostWidth,
                  child: ambient == null
                      ? child
                      : Theme(data: ambient, child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (themes == null) return themedHost(theme: active, page);
  return StratumThemeApplication(
    themes: themes,
    themeMode: themeMode,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: page),
    ),
  );
}

/// Gives the test view room for a tall document.
void tallView(WidgetTester tester, {double height = 4000}) {
  tester.view.physicalSize = Size(800, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
