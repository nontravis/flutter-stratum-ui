import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/icon_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons, ThemeMode;

import '../../common/fakes/fake_stratum_theme.dart';

const List<StratumDropdownOption<int>> _options = [
  StratumDropdownOption(value: 0, label: 'Newest first'),
  StratumDropdownOption(value: 1, label: 'Oldest first'),
];

final _appKey = GlobalKey<NavigatorState>();
final _stageKey = GlobalKey<NavigatorState>();

/// [child] on a navigator of its own inside an app, so a sheet route has a
/// nearest navigator and a root one to open on.
Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  navigatorKey: _appKey,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, home) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: home!),
  ),
  home: Navigator(
    key: _stageKey,
    onGenerateRoute: (_) => PageRouteBuilder<void>(
      pageBuilder: (_, _, _) =>
          Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

Future<void> _open(WidgetTester tester, Widget menu) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(menu));
  // A combobox opens by its arrow button; the others by a tap on themselves.
  await tester.tap(
    menu is StratumCombobox<String>
        ? find.ancestor(
            of: find.byType(StratumCaret),
            matching: find.byType(StratumInkWell),
          )
        : find.byWidget(menu),
  );
  await tester.pumpAndSettle();
  expect(find.byType(ModalLayout), findsOneWidget);
}

FutureOr<Iterable<String>> _matching(String query) => ['Algeria', 'Norway'];

void main() {
  final trigger = StratumInkWell(
    onTap: () {},
    child: const SizedBox.square(dimension: 48),
  );
  // Each menu twice: built with the parameter omitted, then with false.
  final menus = <(String, Widget Function(), Widget Function())>[
    (
      'StratumPopupMenu',
      () => StratumPopupMenu(
        triggerLabel: 'Edit',
        items: const [StratumMenuItem.action(label: 'Copy')],
        child: trigger,
      ),
      () => StratumPopupMenu(
        triggerLabel: 'Edit',
        useRootNavigator: false,
        items: const [StratumMenuItem.action(label: 'Copy')],
        child: trigger,
      ),
    ),
    (
      'StratumCombobox',
      () => const StratumCombobox<String>(
        optionsBuilder: _matching,
        label: 'Country',
      ),
      () => const StratumCombobox<String>(
        optionsBuilder: _matching,
        label: 'Country',
        useRootNavigator: false,
      ),
    ),
    (
      'StratumDropdown',
      () => const StratumDropdown<int>(
        options: _options,
        semanticLabel: 'Sort by',
      ),
      () => const StratumDropdown<int>(
        options: _options,
        semanticLabel: 'Sort by',
        useRootNavigator: false,
      ),
    ),
    (
      'StratumTagDropdown',
      () => const StratumTagDropdown<int>(
        options: _options,
        semanticLabel: 'Sort by',
      ),
      () => const StratumTagDropdown<int>(
        options: _options,
        semanticLabel: 'Sort by',
        useRootNavigator: false,
      ),
    ),
    (
      'StratumTextDropdown',
      () => const StratumTextDropdown<int>(
        options: _options,
        semanticLabel: 'Sort by',
      ),
      () => const StratumTextDropdown<int>(
        options: _options,
        semanticLabel: 'Sort by',
        useRootNavigator: false,
      ),
    ),
    (
      'StratumIconDropdown',
      () => const StratumIconDropdown<int>(
        options: _options,
        icon: Icons.sort,
        semanticLabel: 'Sort by',
      ),
      () => const StratumIconDropdown<int>(
        options: _options,
        icon: Icons.sort,
        semanticLabel: 'Sort by',
        useRootNavigator: false,
      ),
    ),
  ];

  for (final (name, byDefault, onNearest) in menus) {
    group('$name sheet navigator', () {
      testWidgets('opens on the root navigator by default', (tester) async {
        await _open(tester, byDefault());

        expect(_appKey.currentState!.canPop(), isTrue);
        expect(_stageKey.currentState!.canPop(), isFalse);
      });

      testWidgets('opens on the nearest navigator when asked', (tester) async {
        await _open(tester, onNearest());

        expect(_appKey.currentState!.canPop(), isFalse);
        expect(_stageKey.currentState!.canPop(), isTrue);
      });
    });
  }
}
