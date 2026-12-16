import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart'
    show focusBorderOutsideReach;
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/icon_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/stratum_text.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons, ThemeMode;

import '../../common/fakes/fake_stratum_theme.dart';

const List<StratumDropdownOption<int>> _options = [
  StratumDropdownOption(value: 0, label: 'Newest first'),
  StratumDropdownOption(value: 1, label: 'Oldest first'),
];

/// [child] in an app with a navigator, where a sheet route can open.
Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, home) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: home!),
  ),
  home: Align(alignment: Alignment.topLeft, child: child),
);

Future<void> _openOnPhone(
  WidgetTester tester,
  Widget dropdown, {
  double? fieldWidth,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(
      fieldWidth == null
          ? dropdown
          : SizedBox(width: fieldWidth, child: dropdown),
    ),
  );
  await tester.tap(find.byWidget(dropdown));
  await tester.pumpAndSettle();
}

ModalLayoutType _openedType(WidgetTester tester) =>
    ModalLayoutScope.maybeOf(tester.element(find.byType(MenuList)))!.type;

void main() {
  final dropdowns = <(String, Widget Function(StratumMenuStyle?))>[
    (
      'StratumDropdown',
      (menuStyle) => StratumDropdown<int>(
        options: _options,
        semanticLabel: 'Sort by',
        menuStyle: menuStyle,
      ),
    ),
    (
      'StratumTagDropdown',
      (menuStyle) => StratumTagDropdown<int>(
        options: _options,
        semanticLabel: 'Sort by',
        menuStyle: menuStyle,
      ),
    ),
    (
      'StratumTextDropdown',
      (menuStyle) => StratumTextDropdown<int>(
        options: _options,
        semanticLabel: 'Sort by',
        menuStyle: menuStyle,
      ),
    ),
    (
      'StratumIconDropdown',
      (menuStyle) => StratumIconDropdown<int>(
        options: _options,
        icon: Icons.sort,
        semanticLabel: 'Sort by',
        menuStyle: menuStyle,
      ),
    ),
  ];

  for (final (name, build) in dropdowns) {
    group('$name on a phone window', () {
      testWidgets('a floating menuStyle opens a floating sheet', (
        tester,
      ) async {
        await _openOnPhone(tester, build(StratumMenuStyle.floating));

        expect(_openedType(tester), ModalLayoutType.floating);
      });

      testWidgets('no menuStyle opens the default bottom sheet', (
        tester,
      ) async {
        await _openOnPhone(tester, build(null));

        expect(_openedType(tester), ModalLayoutType.bottomSheet);
      });

      testWidgets('screen reader: the open sheet reads as a route named by the '
          'field label', (tester) async {
        final semantics = tester.ensureSemantics();
        await _openOnPhone(tester, build(null));

        final route = find.semantics
            .byPredicate((node) {
              final flags = node.getSemanticsData().flagsCollection;
              return flags.scopesRoute && flags.namesRoute;
            })
            .evaluate()
            .single;

        expect(route.label, 'Sort by');
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });

      for (final (sheetName, menuStyle) in <(String, StratumMenuStyle?)>[
        ('a bottom sheet', null),
        ('a floating sheet', StratumMenuStyle.floating),
      ]) {
        testWidgets('$sheetName shows rows as wide as the sheet body, '
            'whatever the width of the field', (tester) async {
          await _openOnPhone(
            tester,
            build(menuStyle),
            fieldWidth: name == 'StratumDropdown' ? 120 : null,
          );

          final row = find.widgetWithText(MenuItemRow, 'Newest first');
          final sheet = find.byType(ModalLayout);
          final reach = focusBorderOutsideReach(tester.element(sheet));
          final margin = menuStyle == StratumMenuStyle.floating ? 8 : 0;
          expect(
            tester.getSize(row).width,
            tester.getSize(sheet).width - 2 * margin - 2 * reach,
          );
        });
      }
    });
  }

  group('disabled dropdown on a phone window', () {
    final disabledDropdowns = <(String, Widget Function())>[
      (
        'StratumDropdown',
        () => const StratumDropdown<int>(
          options: _options,
          semanticLabel: 'Sort by',
          disabled: true,
        ),
      ),
      (
        'StratumTagDropdown',
        () => const StratumTagDropdown<int>(
          options: _options,
          semanticLabel: 'Sort by',
          disabled: true,
        ),
      ),
      (
        'StratumTextDropdown',
        () => const StratumTextDropdown<int>(
          options: _options,
          semanticLabel: 'Sort by',
          disabled: true,
        ),
      ),
      (
        'StratumIconDropdown',
        () => const StratumIconDropdown<int>(
          options: _options,
          icon: Icons.sort,
          semanticLabel: 'Sort by',
          disabled: true,
        ),
      ),
    ];
    for (final (name, build) in disabledDropdowns) {
      testWidgets(
        'a disabled $name takes no focus and opens no sheet by a tap',
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final dropdown = build();
          await tester.pumpWidget(_app(dropdown));

          await tester.tap(find.byWidget(dropdown), warnIfMissed: false);
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();

          final focused = FocusManager.instance.primaryFocus?.context;
          var isInside = false;
          focused?.visitAncestorElements((ancestor) {
            isInside = isInside || identical(ancestor.widget, dropdown);
            return !isInside;
          });
          expect(isInside, isFalse);
          expect(find.byType(ModalLayout), findsNothing);
        },
      );
    }
  });

  group('dropdown sheet title', () {
    Finder titleIn(String text) => find.descendant(
      of: find.byType(ModalLayout),
      matching: find.text(text),
    );

    Finder titles() => find.descendant(
      of: find.byType(ModalLayout),
      matching: find.byType(StratumText),
    );

    int headings() => find.semantics
        .byPredicate((node) => node.getSemanticsData().flagsCollection.isHeader)
        .evaluate()
        .length;

    final titled = <(String, Widget Function(String? label))>[
      (
        'StratumDropdown',
        (label) => StratumDropdown<int>(
          options: _options,
          label: label,
          semanticLabel: 'Sort by',
        ),
      ),
      (
        'StratumTagDropdown',
        (label) => StratumTagDropdown<int>(
          options: _options,
          label: label,
          semanticLabel: 'Sort by',
        ),
      ),
    ];
    for (final (name, build) in titled) {
      testWidgets('a $name with the label Country titles its sheet with it', (
        tester,
      ) async {
        await _openOnPhone(tester, build('Country'));

        expect(titleIn('Country'), findsOneWidget);
      });

      for (final (labelName, label) in <(String, String?)>[
        ('no label', null),
        ('an empty label', ''),
      ]) {
        testWidgets('a $name with $labelName shows no sheet title', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await _openOnPhone(tester, build(label));

          expect(titles(), findsNothing);
          expect(headings(), 0);
          semantics.dispose();
        });
      }
    }

    for (final menuStyle in [null, StratumMenuStyle.floating]) {
      testWidgets('a StratumDropdown ${menuStyle ?? 'bottom'} sheet draws '
          'its title in a 48 high row, centred', (tester) async {
        await _openOnPhone(
          tester,
          StratumDropdown<int>(
            options: _options,
            label: 'Country',
            menuStyle: menuStyle,
          ),
        );

        final row = find.ancestor(
          of: titles(),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ContainerLayout && widget.style?.minHeight == 64,
          ),
        );
        expect(tester.getSize(row).height, 64);
        expect(
          tester.getRect(titles()).center.dy,
          closeTo(tester.getRect(row).top + 12 + (64 - 12) / 2, 0.5),
        );
      });
    }

    testWidgets('a StratumTextDropdown shows no sheet title', (tester) async {
      final semantics = tester.ensureSemantics();
      await _openOnPhone(
        tester,
        const StratumTextDropdown<int>(
          options: _options,
          semanticLabel: 'Sort by',
        ),
      );

      expect(titles(), findsNothing);
      expect(headings(), 0);
      semantics.dispose();
    });

    testWidgets('a StratumIconDropdown shows no sheet title', (tester) async {
      final semantics = tester.ensureSemantics();
      await _openOnPhone(
        tester,
        const StratumIconDropdown<int>(
          options: _options,
          icon: Icons.sort,
          semanticLabel: 'Sort by',
        ),
      );

      expect(titles(), findsNothing);
      expect(headings(), 0);
      semantics.dispose();
    });
  });
}
