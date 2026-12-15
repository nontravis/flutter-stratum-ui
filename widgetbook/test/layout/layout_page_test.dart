import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/layout/layout_page.dart';

import '../support/catalog_theme.dart';

void main() {
  testWidgets('the scroll focus ring draws at the theme\'s focus '
      'width, not a fixed one', (tester) async {
    final themes = await loadDefaultThemeSet();
    late ScrollFocusStyle? style;
    late double tokenWidth;
    await tester.pumpWidget(
      MaterialApp(
        home: StratumThemeApplication(
          themes: themes,
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) {
              tokenWidth = context.theme.focus.outsideWidth;
              style = scrollFocusStylePresets[1].build(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    expect(scrollFocusStylePresets[1].name, 'Gray ring');
    expect(style?.focus?.width?.resolve({}), tokenWidth);
  });
}
