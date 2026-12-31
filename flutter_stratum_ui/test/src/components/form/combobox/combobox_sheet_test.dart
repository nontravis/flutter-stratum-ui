import 'package:flutter/foundation.dart'
    show TargetPlatform, ValueListenable, debugDefaultTargetPlatformOverride;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/combobox/stratum_combobox_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart'
    show StratumMenuItemRadio;
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Country';
const _countries = [
  'Algeria',
  'Argentina',
  'Germany',
  'Niger',
  'Nigeria',
  'Norway',
];

final StratumLabels _en = lookupStratumLabels(const Locale('en'));

FutureOr<Iterable<String>> _matching(String query) => [
  for (final country in _countries)
    if (country.toLowerCase().contains(query.toLowerCase())) country,
];

/// A component given a window size that shows [child].
class _GivenWindow extends StratumStatelessWidget {
  const new({super.windowSize, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// A phone-sized window, restored when the test ends.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The page the combobox sits on, with the optional stops [afterNode] and
/// [secondAfterNode] below it.
Widget _page({
  StratumMenuStyle? menuStyle,
  WidgetSize? size,
  String? label = _label,
  ValueChanged<String>? onSelected,
  ValueChanged<String>? onChanged,
  FutureOr<Iterable<String>> Function(String query)? optionsBuilder,
  FocusNode? afterNode,
  FocusNode? secondAfterNode,
  bool disabled = false,
  WindowSize? givenWindowSize,
  bool useRootNavigator = true,
}) => Align(
  alignment: Alignment.topCenter,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _GivenWindow(
        windowSize: givenWindowSize,
        child: StratumCombobox<String>(
          optionsBuilder: optionsBuilder ?? _matching,
          label: label,
          menuStyle: menuStyle,
          size: size,
          disabled: disabled,
          useRootNavigator: useRootNavigator,
          onSelected: onSelected,
          onChanged: onChanged,
        ),
      ),
      if (afterNode != null)
        Focus(
          focusNode: afterNode,
          child: const SizedBox.square(dimension: 20),
        ),
      if (secondAfterNode != null)
        Focus(
          focusNode: secondAfterNode,
          child: const SizedBox.square(dimension: 20),
        ),
    ],
  ),
);

/// [build]'s page, disabled while [turnsDisabled] holds: through the combobox's
/// own prop, or with [byAncestor] through a disabled component above it.
Widget _togglable(
  ValueListenable<bool> turnsDisabled,
  Widget Function({required bool disabled}) build, {
  required bool byAncestor,
}) => ValueListenableBuilder<bool>(
  valueListenable: turnsDisabled,
  builder: (context, isOff, _) => byAncestor
      ? StratumDisabled(disabled: isOff, child: build(disabled: false))
      : build(disabled: isOff),
);

/// The app. A given [nestedUseRoot] puts the page in a nested navigator beside
/// [outsideNode], a stop of the root page, and opens the sheet on the root
/// navigator or on the nested one by its value.
Widget _app({
  StratumMenuStyle? menuStyle,
  WidgetSize? size,
  String? label = _label,
  ValueChanged<String>? onSelected,
  ValueChanged<String>? onChanged,
  ValueNotifier<bool>? turnsDisabled,
  bool byAncestor = false,
  ValueNotifier<bool>? isShown,
  FutureOr<Iterable<String>> Function(String query)? optionsBuilder,
  bool reducedMotion = false,
  double textScale = 1,
  ThemeMode themeMode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.system,
  FocusNode? afterNode,
  FocusNode? secondAfterNode,
  FocusNode? outsideNode,
  bool? nestedUseRoot,
  bool disabled = false,
  WindowSize? givenWindowSize,
  StratumScrollbarStyle? scrollbar,
  TextDirection textDirection = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: themeMode,
    highContrast: highContrast,
    componentPartDefaults: (_) => {StratumScrollbar: ?scrollbar},
    child: Directionality(
      textDirection: textDirection,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reducedMotion ? true : null,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
    ),
  ),
  home: ValueListenableBuilder<bool>(
    valueListenable: isShown ?? ValueNotifier(true),
    builder: (context, shown, _) {
      if (!shown) return const SizedBox();
      Widget page(bool useRootNavigator) {
        Widget build({required bool disabled}) => _page(
          menuStyle: menuStyle,
          size: size,
          label: label,
          onSelected: onSelected,
          onChanged: onChanged,
          optionsBuilder: optionsBuilder,
          afterNode: afterNode,
          secondAfterNode: secondAfterNode,
          disabled: disabled,
          givenWindowSize: givenWindowSize,
          useRootNavigator: useRootNavigator,
        );
        return turnsDisabled == null
            ? build(disabled: disabled)
            : _togglable(turnsDisabled, build, byAncestor: byAncestor);
      }

      final useRoot = nestedUseRoot;
      if (useRoot == null) return page(true);
      return Column(
        children: [
          if (outsideNode != null)
            Focus(
              focusNode: outsideNode,
              child: const SizedBox.square(dimension: 20),
            ),
          Expanded(
            child: Navigator(
              onGenerateRoute: (settings) => PageRouteBuilder<void>(
                settings: settings,
                pageBuilder: (_, _, _) => page(useRoot),
              ),
            ),
          ),
        ],
      );
    },
  ),
);

Finder get _sheet => find.byType(ModalLayout);

/// A scrollbar of [look] that stays in view while its list overflows.
StratumScrollbarStyle _alwaysShown(StratumScrollbarLook look) =>
    StratumScrollbarStyle(
      look: look,
      visibility: StratumScrollbarVisibility.always,
    );

/// The focus node of the open sheet's drag handle.
FocusNode _handleNode(WidgetTester tester) {
  final handle = find.byWidgetPredicate(
    (widget) =>
        widget is ContainerLayout && widget.semantics?.label == 'Dismiss',
  );
  return tester
      .widgetList<Focus>(
        find.descendant(of: handle, matching: find.byType(Focus)),
      )
      .map((focus) => focus.focusNode)
      .whereType<FocusNode>()
      .firstWhere((node) => node.canRequestFocus);
}

Finder get _pageField => find.descendant(
  of: find.byType(StratumCombobox<String>),
  matching: find.byType(EditableText),
);

Finder get _sheetField =>
    find.descendant(of: _sheet, matching: find.byType(EditableText));

Finder get _sheetRows =>
    find.descendant(of: _sheet, matching: find.byType(MenuItemRow));

String _pageText(WidgetTester tester) =>
    tester.widget<EditableText>(_pageField).controller.text;

bool _isFocused(WidgetTester tester, Finder field) =>
    tester.widget<EditableText>(field).focusNode.hasFocus;

/// The labels of the sheet's rows, in order.
List<String> _rowLabels(WidgetTester tester) => [
  for (final row in tester.widgetList<MenuItemRow>(_sheetRows))
    (row.item as StratumMenuItemRadio).label,
];

/// The index of the highlighted row of the sheet.
int _highlighted(WidgetTester tester) => tester
    .widgetList<MenuItemRow>(_sheetRows)
    .toList()
    .indexWhere((row) => row.isHighlighted ?? false);

Finder get _arrow => find.ancestor(
  of: find.byType(StratumCaret),
  matching: find.byType(StratumInkWell),
);

Future<void> _openByArrowButton(WidgetTester tester) async {
  await tester.tap(_arrow);
  await tester.pumpAndSettle();
}

Future<void> _openAndType(WidgetTester tester, String text) async {
  await _openByArrowButton(tester);
  await tester.enterText(_sheetField, text);
  await tester.pumpAndSettle();
}

/// Pumps single frames until [isDone] holds, failing after 30 frames rather
/// than waiting for ever.
Future<void> _pumpUntil(WidgetTester tester, bool Function() isDone) async {
  for (var frame = 0; frame < 30 && !isDone(); frame++) {
    await tester.pump();
  }
  expect(isDone(), isTrue, reason: 'the awaited widget never appeared');
}

Future<void> _focusPageByTab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}

Future<void> _pressCharacter(
  WidgetTester tester,
  LogicalKeyboardKey key,
  String character,
) async {
  await tester.sendKeyEvent(key, character: character);
  await tester.pumpAndSettle();
}

/// Presses Tab, with Shift held when [isBackward].
Future<void> _pressTab(WidgetTester tester, {bool isBackward = false}) async {
  if (isBackward) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (isBackward) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

/// The stops behind a sheet: one on the nested page, one outside its
/// navigator.
class _Stops {
  new() {
    addTearDown(after.dispose);
    addTearDown(outside.dispose);
  }

  final after = FocusNode();
  final outside = FocusNode();

  bool get hasFocus => after.hasFocus || outside.hasFocus;
}

/// Opens the sheet on a phone window, under a nested navigator and on the
/// root or nested navigator by [useRoot], with `ger` typed in its field.
Future<_Stops> _openNested(WidgetTester tester, {required bool useRoot}) async {
  _phone(tester);
  final stops = _Stops();
  await tester.pumpWidget(
    _app(
      afterNode: stops.after,
      outsideNode: stops.outside,
      nestedUseRoot: useRoot,
    ),
  );
  await _openAndType(tester, 'ger');
  expect(_isFocused(tester, _sheetField), isTrue);
  return stops;
}

Future<void> _pressAltUp(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await tester.pumpAndSettle();
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a ${direction.name} sheet row ends before a windows scrollbar '
        'on a narrow desktop window', (tester) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          textDirection: direction,
          scrollbar: _alwaysShown(StratumScrollbarLook.windows),
          optionsBuilder: (_) => [for (var i = 0; i < 40; i++) 'City $i'],
        ),
      );
      await _openByArrowButton(tester);

      final list = tester.getRect(
        find.descendant(of: _sheet, matching: find.byType(ListView)),
      );
      final row = tester.getRect(_sheetRows.first);
      expect(
        direction == TextDirection.ltr
            ? list.right - row.right
            : row.left - list.left,
        StratumScrollbarMetrics.of(StratumScrollbarLook.windows).barThickness,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  }

  group('Combobox below the tablet window size', () {
    testWidgets('the arrow button opens a ModalLayout with the text field '
        'above the matching rows', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(_sheet, findsOneWidget);
      expect(_sheetField, findsOneWidget);
      expect(_sheetRows, findsNWidgets(_countries.length));
      expect(
        tester.getTopLeft(_sheetField).dy,
        lessThan(tester.getTopLeft(_sheetRows.first).dy),
      );
    });

    testWidgets('caret: the sheet field draws it 1 point wide', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(
        tester.state<EditableTextState>(_sheetField).renderEditable.cursorWidth,
        1,
      );
      expect(
        tester
            .state<EditableTextState>(_sheetField)
            .renderEditable
            .cursorHeight,
        18,
      );
    });

    testWidgets(
      'keyboard and focus: focus sits in the sheet field, not the page field',
      (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app());

        await _openByArrowButton(tester);

        expect(_isFocused(tester, _sheetField), isTrue);
        expect(_isFocused(tester, _pageField), isFalse);
      },
    );

    testWidgets('screen reader: the sheet text field reads the field label as '
        'its name', (tester) async {
      _phone(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(tester.getSemantics(_sheetField).label, contains(_label));
      handle.dispose();
    });

    testWidgets('the sheet field starts with the page field text and typing '
        'narrows the rows and announces the count once', (tester) async {
      _phone(tester);
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_app());
      await _focusPageByTab(tester);
      await _pressCharacter(tester, LogicalKeyboardKey.keyN, 'n');
      expect(_sheet, findsOneWidget);
      expect(tester.widget<EditableText>(_sheetField).controller.text, 'n');
      announced.clear();

      await tester.enterText(_sheetField, 'ger');
      await tester.pumpAndSettle();

      expect(_rowLabels(tester), ['Algeria', 'Germany', 'Niger', 'Nigeria']);
      expect(announced, [_en.resultCountLabel(4)]);
      expect(_pageText(tester), 'ger');
    });

    testWidgets('Down Arrow moves the highlight to the next row and Enter '
        'picks it, closes the sheet and fills the page field', (tester) async {
      _phone(tester);
      final picked = <String>[];
      await tester.pumpWidget(_app(onSelected: picked.add));
      await _openAndType(tester, 'ger');
      expect(_highlighted(tester), 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_highlighted(tester), 1);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(picked, ['Germany']);
      expect(_pageText(tester), 'Germany');
    });

    testWidgets('Up Arrow moves the highlight back one row', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_highlighted(tester), 2);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();

      expect(_highlighted(tester), 1);
      expect(_sheet, findsOneWidget);
    });

    testWidgets('Alt+Up Arrow closes the sheet and keeps the typed text', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');

      await _pressAltUp(tester);

      expect(_sheet, findsNothing);
      expect(_pageText(tester), 'ger');
    });

    testWidgets('Esc closes the sheet, keeps the typed text and returns focus '
        'to the page field', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(_pageText(tester), 'ger');
      expect(_isFocused(tester, _pageField), isTrue);
    });

    testWidgets('a tap on the page field opens the sheet and raises the '
        'keyboard only in the sheet field', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await tester.tap(_pageField);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
      expect(tester.testTextInput.isVisible, isTrue);
      expect(_isFocused(tester, _sheetField), isTrue);
      expect(_isFocused(tester, _pageField), isFalse);
    });

    for (final (name, tap) in <(String, Finder Function())>[
      ('a tap on the page field', () => _pageField),
      ('a tap on the arrow button', () => _arrow),
    ]) {
      testWidgets('$name opens the sheet at once when no text matches the '
          'empty query', (tester) async {
        _phone(tester);
        await tester.pumpWidget(
          _app(optionsBuilder: (q) => q.isEmpty ? const [] : _matching(q)),
        );

        await tester.tap(tap());
        await tester.pumpAndSettle();

        expect(_sheet, findsOneWidget);
        expect(_sheetRows, findsNothing);
        expect(_isFocused(tester, _sheetField), isTrue);
        expect(tester.testTextInput.isVisible, isTrue);

        await tester.enterText(_sheetField, 'ger');
        await tester.pumpAndSettle();
        expect(_sheetRows, findsNWidgets(4));
      });
    }

    testWidgets('a tap on the page field opens the sheet with the spinner '
        'while the answer is pending', (tester) async {
      _phone(tester);
      final answer = Completer<Iterable<String>>();
      await tester.pumpWidget(_app(optionsBuilder: (_) => answer.future));

      await tester.tap(_pageField);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(_sheet, findsOneWidget);
      expect(
        find.descendant(
          of: _sheet,
          matching: find.byType(StratumSpinnerIndeterminate),
        ),
        findsOneWidget,
      );
      answer.complete(_countries);
      await tester.pumpAndSettle();
      expect(_sheetRows, findsNWidgets(_countries.length));
    });

    testWidgets('screen reader: the page field offers a tap action that opens '
        'the sheet', (tester) async {
      _phone(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app());

      final node = tester.getSemantics(_pageField);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      tester.semantics.tap(find.semantics.byLabel(_label).first);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
      handle.dispose();
    });

    testWidgets('a tap on the arrow button raises the keyboard only in the '
        'sheet field', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(tester.testTextInput.isVisible, isTrue);
      expect(_isFocused(tester, _sheetField), isTrue);
      expect(_isFocused(tester, _pageField), isFalse);
    });

    testWidgets('a page field focused by Tab shows no keyboard', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _focusPageByTab(tester);

      expect(_isFocused(tester, _pageField), isTrue);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(_sheet, findsNothing);
    });

    testWidgets('a typed character on the page field opens the sheet holding '
        'it with the caret after it', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _focusPageByTab(tester);

      await _pressCharacter(tester, LogicalKeyboardKey.keyG, 'g');

      expect(_sheet, findsOneWidget);
      final sheetField = tester.widget<EditableText>(_sheetField);
      expect(sheetField.controller.text, 'g');
      expect(sheetField.controller.selection.baseOffset, 1);
      expect(_isFocused(tester, _sheetField), isTrue);
    });

    testWidgets('Enter on the page field opens the sheet with the text '
        'unchanged', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
      expect(tester.widget<EditableText>(_sheetField).controller.text, 'ger');
    });

    for (final (name, keys, key, character, text)
        in <
          (String, List<LogicalKeyboardKey>, LogicalKeyboardKey, String, String)
        >[
          (
            'AltGr',
            [LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.altRight],
            LogicalKeyboardKey.keyQ,
            '@',
            '@',
          ),
          (
            'Option',
            [LogicalKeyboardKey.altLeft],
            LogicalKeyboardKey.keyA,
            'å',
            'å',
          ),
        ]) {
      testWidgets('$name with a character on the page field opens the sheet '
          'holding it', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app());
        await _focusPageByTab(tester);

        for (final held in keys) {
          await tester.sendKeyDownEvent(held);
        }
        await tester.sendKeyEvent(key, character: character);
        for (final held in keys.reversed) {
          await tester.sendKeyUpEvent(held);
        }
        await tester.pumpAndSettle();

        expect(_sheet, findsOneWidget);
        expect(tester.widget<EditableText>(_sheetField).controller.text, text);
      });
    }

    testWidgets('Meta+G on the page field opens nothing', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _focusPageByTab(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyG, character: 'g');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(_pageText(tester), isEmpty);
    });

    testWidgets('Backspace on the page field opens the sheet with the last '
        'character removed', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
      expect(tester.widget<EditableText>(_sheetField).controller.text, 'ge');
    });

    testWidgets('Delete on the page field opens the sheet with the character '
        'after the caret removed', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      tester.widget<EditableText>(_pageField).controller.selection =
          const TextSelection.collapsed(offset: 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(_sheetField).controller.text, 'gr');
    });

    testWidgets('a typed character replaces the selected range of the page '
        'field', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      tester.widget<EditableText>(_pageField).controller.selection =
          const TextSelection(baseOffset: 0, extentOffset: 2);

      await _pressCharacter(tester, LogicalKeyboardKey.keyN, 'n');

      final sheetField = tester.widget<EditableText>(_sheetField);
      expect(sheetField.controller.text, 'nr');
      expect(sheetField.controller.selection.baseOffset, 1);
    });

    testWidgets('Ctrl+G on the page field opens nothing', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _focusPageByTab(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyG);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(_pageText(tester), isEmpty);
    });

    testWidgets('a tap on the page field opens the sheet again after it '
        'closed', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing);

      await tester.tap(_pageField);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
    });

    testWidgets('Down Arrow in the page field opens the sheet again after Esc '
        'closed it', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
      expect(_rowLabels(tester), ['Algeria', 'Germany', 'Niger', 'Nigeria']);
    });

    testWidgets('the arrow button opens the sheet again after a pick and '
        'marks the picked row', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.tap(find.widgetWithText(MenuItemRow, 'Niger'));
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing);

      await tester.tap(_arrow);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
      expect(_rowLabels(tester), ['Niger', 'Nigeria']);
      final picked = tester.widget<MenuItemRow>(
        find.widgetWithText(MenuItemRow, 'Niger'),
      );
      expect(picked.isSelected, isTrue);
    });

    testWidgets('Up Arrow in the page field opens the sheet on the last row', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();

      expect(_highlighted(tester), 3);
    });

    testWidgets(
      'pointer and drag: a tap on a row picks it and closes the sheet',
      (tester) async {
        _phone(tester);
        final picked = <String>[];
        await tester.pumpWidget(_app(onSelected: picked.add));
        await _openAndType(tester, 'ger');

        await tester.tap(find.widgetWithText(MenuItemRow, 'Niger'));
        await tester.pumpAndSettle();

        expect(_sheet, findsNothing);
        expect(picked, ['Niger']);
        expect(_pageText(tester), 'Niger');
      },
    );

    for (final (source, isApp) in [('app', true), ('platform', false)]) {
      testWidgets('reduced motion: with $source reduced motion the sheet '
          'shows its rows at its place after one pump', (tester) async {
        if (!isApp) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        _phone(tester);
        await tester.pumpWidget(_app(reducedMotion: isApp));
        await tester.tap(_arrow);
        await _pumpUntil(tester, () => _sheet.evaluate().isNotEmpty);

        final first = tester.getRect(_sheet);
        expect(_sheetRows, findsNWidgets(_countries.length));
        await tester.pumpAndSettle();

        expect(first, tester.getRect(_sheet));
      });
    }

    testWidgets('the sheet shows its rows on its first frame at the height it '
        'settles at', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await tester.tap(_arrow);
      await _pumpUntil(tester, () => _sheet.evaluate().isNotEmpty);
      expect(_sheetRows, findsNWidgets(_countries.length));
      final first = tester.getSize(_sheet).height;

      await tester.pumpAndSettle();

      expect(tester.getSize(_sheet).height, first);
      expect(_sheetRows, findsNWidgets(_countries.length));
    });

    testWidgets('pointer and drag: a single tap on a row on the first frame '
        'picks it and closes the sheet', (tester) async {
      _phone(tester);
      final picked = <String>[];
      await tester.pumpWidget(
        _app(onSelected: picked.add, reducedMotion: true),
      );
      await tester.tap(_arrow);
      await _pumpUntil(tester, () => _sheetRows.evaluate().isNotEmpty);

      await tester.tap(find.widgetWithText(MenuItemRow, 'Germany'));
      await tester.pumpAndSettle();

      expect(picked, ['Germany']);
      expect(_pageText(tester), 'Germany');
      expect(_sheet, findsNothing);
    });

    testWidgets('the rows stay while the sheet slides out and focus returns '
        'to the page field once it is gone', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openByArrowButton(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));

      expect(_sheet, findsOneWidget);
      expect(_sheetRows, findsNWidgets(_countries.length));

      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(_isFocused(tester, _pageField), isTrue);
    });

    for (final (name, close) in <(String, Future<void> Function(WidgetTester))>[
      ('a tap on the scrim', (tester) => tester.tapAt(const Offset(195, 20))),
      (
        'a drag down',
        (tester) =>
            tester.drag(_sheet, const Offset(0, 600), warnIfMissed: false),
      ),
      ('the system back', (tester) => tester.binding.handlePopRoute()),
      (
        'a tap on the handle',
        (tester) async {
          final semantics = tester.ensureSemantics();
          final handle = tester.getSemantics(
            find.byWidgetPredicate(
              (widget) =>
                  widget is ContainerLayout &&
                  widget.semantics?.label == 'Dismiss',
            ),
          );
          tester.semantics.performAction(
            find.semantics.byPredicate((node) => node.id == handle.id),
            SemanticsAction.tap,
          );
          semantics.dispose();
        },
      ),
    ]) {
      testWidgets('$name closes the sheet, keeps the typed text and returns '
          'focus to the page field', (tester) async {
        _phone(tester);
        final picked = <String>[];
        await tester.pumpWidget(_app(onSelected: picked.add));
        await _openAndType(tester, 'ger');

        await close(tester);
        await tester.pumpAndSettle();

        expect(_sheet, findsNothing);
        expect(_pageText(tester), 'ger');
        expect(picked, isEmpty);
        expect(_isFocused(tester, _pageField), isTrue);
      });
    }

    for (final useRoot in [true, false]) {
      final host = 'with useRootNavigator $useRoot';

      testWidgets('keyboard and focus: Tab in the sheet field moves to the '
          'drag handle, keeps the text, and the sheet stays open $host', (
        tester,
      ) async {
        final stops = await _openNested(tester, useRoot: useRoot);

        await _pressTab(tester);

        expect(_sheet, findsOneWidget);
        expect(_handleNode(tester).hasPrimaryFocus, isTrue);
        expect(tester.widget<EditableText>(_sheetField).controller.text, 'ger');
        expect(stops.hasFocus, isFalse);
      });

      testWidgets('keyboard and focus: Shift+Tab in the sheet field wraps to '
          'the drag handle and the sheet stays open $host', (tester) async {
        final stops = await _openNested(tester, useRoot: useRoot);

        await _pressTab(tester, isBackward: true);

        expect(_sheet, findsOneWidget);
        expect(_handleNode(tester).hasPrimaryFocus, isTrue);
        expect(stops.hasFocus, isFalse);
        expect(_isFocused(tester, _pageField), isFalse);
      });

      for (final isBackward in [false, true]) {
        testWidgets('keyboard and focus: ${isBackward ? 'Shift+Tab' : 'Tab'} '
            'on the drag handle returns to the sheet field and never reaches '
            'the page $host', (tester) async {
          final stops = await _openNested(tester, useRoot: useRoot);
          _handleNode(tester).requestFocus();
          await tester.pump();

          await _pressTab(tester, isBackward: isBackward);

          expect(_sheet, findsOneWidget);
          expect(_isFocused(tester, _sheetField), isTrue);
          expect(stops.hasFocus, isFalse);
          expect(_isFocused(tester, _pageField), isFalse);
        });
      }

      testWidgets('keyboard and focus: Tab twice from the sheet field never '
          'reaches the page $host', (tester) async {
        final stops = await _openNested(tester, useRoot: useRoot);

        await _pressTab(tester);
        await _pressTab(tester);
        await tester.pumpAndSettle();

        expect(_sheet, findsOneWidget);
        expect(stops.hasFocus, isFalse);
        expect(_isFocused(tester, _pageField), isFalse);
      });

      testWidgets('keyboard and focus: Down Arrow after a Tab round trip '
          'still moves the highlight while focus stays in the field $host', (
        tester,
      ) async {
        await _openNested(tester, useRoot: useRoot);
        await _pressTab(tester);
        await _pressTab(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(_highlighted(tester), 1);
        expect(_isFocused(tester, _sheetField), isTrue);
      });

      testWidgets('keyboard and focus: typing after a Tab round trip still '
          'filters the sheet list $host', (tester) async {
        await _openNested(tester, useRoot: useRoot);
        await _pressTab(tester);
        await _pressTab(tester);

        tester.testTextInput.enterText('germ');
        await tester.pumpAndSettle();

        expect(_rowLabels(tester), ['Germany']);
        expect(_sheet, findsOneWidget);
      });

      testWidgets('keyboard and focus: focus stays in the sheet field while '
          'typing and arrows move the highlight, and returns to it from the '
          'handle by Tab $host', (tester) async {
        await _openNested(tester, useRoot: useRoot);

        tester.testTextInput.enterText('ger');
        await tester.pumpAndSettle();
        expect(_isFocused(tester, _sheetField), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(_highlighted(tester), 2);
        expect(_isFocused(tester, _sheetField), isTrue);

        await _pressTab(tester);
        await _pressTab(tester);

        expect(_isFocused(tester, _sheetField), isTrue);
      });
    }

    testWidgets('after a pick the sheet opens with its rows on the first frame '
        'and announces the new count once', (tester) async {
      _phone(tester);
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.tap(find.widgetWithText(MenuItemRow, 'Niger'));
      await tester.pumpAndSettle();
      announced.clear();

      await tester.tap(_arrow);
      await _pumpUntil(tester, () => _sheet.evaluate().isNotEmpty);
      expect(_sheetRows, findsNWidgets(2));
      final first = tester.getSize(_sheet).height;
      await tester.pumpAndSettle();

      expect(tester.getSize(_sheet).height, first);
      expect(announced, [_en.resultCountLabel(2)]);
    });

    testWidgets('Up Arrow keeps the last row highlighted on every frame while '
        'the sheet opens', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(reducedMotion: true));
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await _pumpUntil(tester, () => _sheetRows.evaluate().isNotEmpty);
      for (var i = 0; i < 8; i++) {
        expect(_highlighted(tester), 3, reason: 'frame $i');
        await tester.pump();
      }
    });

    testWidgets('Up Arrow opens the sheet on the last row on its first frame', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openAndType(tester, 'ger');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await _pumpUntil(tester, () => _sheetRows.evaluate().isNotEmpty);

      expect(_highlighted(tester), 3);
    });

    testWidgets('opening announces the count of the text now once', (
      tester,
    ) async {
      _phone(tester);
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_app());
      await _openByArrowButton(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      announced.clear();

      await _pressCharacter(tester, LogicalKeyboardKey.keyG, 'g');

      expect(_sheet, findsOneWidget);
      expect(announced, [_en.resultCountLabel(5)]);
    });

    testWidgets('text scale: the sheet renders at twice the text size with no '
        'overflow', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(textScale: 2));

      await _openAndType(tester, 'ger');

      expect(tester.takeException(), isNull);
      expect(_sheetRows, findsNWidgets(4));
    });

    testWidgets('target size: each row of the sheet meets the platform size', (
      tester,
    ) async {
      _phone(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast and labels: the open sheet passes the text contrast '
        'and labeled tap target guidelines', (tester) async {
      _phone(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    for (final (name, mode, contrast) in [
      ('light', ThemeMode.light, StratumHighContrastMode.off),
      ('dark', ThemeMode.dark, StratumHighContrastMode.off),
      ('high contrast light', ThemeMode.light, StratumHighContrastMode.on),
      ('high contrast dark', ThemeMode.dark, StratumHighContrastMode.on),
    ]) {
      testWidgets('contrast in every theme: the open sheet passes the text '
          'contrast guideline in the $name theme', (tester) async {
        _phone(tester);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_app(themeMode: mode, highContrast: contrast));

        await _openByArrowButton(tester);

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('text scale: at twice the text size a long list scrolls to its '
        'last row with no overflow', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _app(
          textScale: 2,
          optionsBuilder: (_) => [for (var i = 0; i < 30; i++) 'Option $i'],
        ),
      );

      await _openByArrowButton(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Option 29'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Option 29'),
        200,
        scrollable: find
            .descendant(of: _sheet, matching: find.byType(Scrollable))
            .last,
      );
      expect(find.text('Option 29').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('color-only meaning: the picked row shows a selected radio '
        'under high contrast', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(highContrast: StratumHighContrastMode.on));
      await _openAndType(tester, 'ger');
      await tester.tap(find.widgetWithText(MenuItemRow, 'Germany'));
      await tester.pumpAndSettle();

      await _openByArrowButton(tester);

      final picked = tester.widget<MenuItemRow>(
        find.widgetWithText(MenuItemRow, 'Germany'),
      );
      expect((picked.item as StratumMenuItemRadio).value, isTrue);
      expect(
        find.descendant(
          of: find.widgetWithText(MenuItemRow, 'Germany'),
          matching: find.byType(StratumRadio<bool>),
        ),
        findsOneWidget,
      );
    });

    testWidgets('mouse cursor: a row of the sheet shows the cursor a plain '
        'tap surface shows', (tester) async {
      _phone(tester);
      final plain = await plainInkWellCursor(tester, themedHost);
      await tester.pumpWidget(withCursorSentinel(_app()));
      await _openByArrowButton(tester);

      expect(
        await cursorAt(
          tester,
          tester.getCenter(find.widgetWithText(MenuItemRow, 'Germany')),
        ),
        plain,
      );
    });

    testWidgets('mouse cursor: a sheet-mode box shows the enabled tap cursor, '
        'and a disabled one the forbidden cursor', (tester) async {
      _phone(tester);
      Future<(SystemMouseCursor, SystemMouseCursor)> overBox({
        required bool disabled,
      }) async {
        await tester.pumpWidget(withCursorSentinel(_app(disabled: disabled)));
        final text = tester.getRect(_pageField);
        return (
          await cursorAt(tester, text.center),
          await cursorAt(tester, text.centerLeft - const Offset(4, 0)),
        );
      }

      expect(await overBox(disabled: false), (
        enabledTapCursor,
        enabledTapCursor,
      ));
      expect(await overBox(disabled: true), (
        SystemMouseCursors.forbidden,
        SystemMouseCursors.forbidden,
      ));
    });

    testWidgets('loading state: the sheet field shows a spinner while the '
        'answer to typed text is pending', (tester) async {
      _phone(tester);
      final answer = Completer<Iterable<String>>();
      await tester.pumpWidget(
        _app(
          optionsBuilder: (query) =>
              query == 'ger' ? answer.future : _matching(query),
        ),
      );
      final spinner = find.descendant(
        of: _sheet,
        matching: find.byType(StratumSpinnerIndeterminate),
      );
      await _openByArrowButton(tester);
      expect(spinner, findsNothing);

      await tester.enterText(_sheetField, 'ger');
      await tester.pump();
      await tester.pump();
      expect(spinner, findsOneWidget);

      answer.complete(['Germany']);
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      expect(_rowLabels(tester), ['Germany']);
    });

    testWidgets('empty state: text no option matches shows the no results row '
        'in the sheet', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openAndType(tester, 'zzz');

      expect(
        find.descendant(of: _sheet, matching: find.text(_en.noResultsLabel)),
        findsOneWidget,
      );
    });

    testWidgets(
      'the sheet body draws no Menu surface and its rows span the sheet body',
      (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app());

        await _openByArrowButton(tester);

        final theme = StratumTheme.of(tester.element(_sheet));
        final drawsSurface = tester
            .widgetList<ContainerLayout>(
              find.descendant(
                of: _sheet,
                matching: find.byType(ContainerLayout),
              ),
            )
            .any((box) => box.style?.dropShadow == theme.shadow.level3);
        expect(drawsSurface, isFalse);
        final reach = focusBorderOutsideReach(tester.element(_sheet));
        expect(
          tester.getSize(_sheetRows.first).width,
          tester.getSize(_sheet).width - 2 * reach,
        );
      },
    );

    testWidgets('on the default surface the popup stays anchored', (
      tester,
    ) async {
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(_sheet, findsNothing);
      expect(find.byType(MenuItemRow), findsWidgets);
    });

    for (final menuStyle in StratumMenuStyle.values) {
      testWidgets('a ${menuStyle.name} menuStyle on the default surface '
          'changes nothing: the popup stays anchored', (tester) async {
        await tester.pumpWidget(_app(menuStyle: menuStyle));

        await _openByArrowButton(tester);

        expect(_sheet, findsNothing);
        expect(find.byType(MenuItemRow), findsWidgets);
      });
    }

    testWidgets('a floating sheet type opens a floating sheet', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(menuStyle: StratumMenuStyle.floating));

      await _openByArrowButton(tester);

      expect(
        ModalLayoutScope.maybeOf(tester.element(_sheetField))!.style,
        ModalLayoutStyle.float,
      );
    });

    testWidgets('with no sheet type the list opens in a bottom sheet', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(
        ModalLayoutScope.maybeOf(tester.element(_sheetField))!.style,
        ModalLayoutStyle.bottomSheet,
      );
    });

    testWidgets('removing the combobox while its sheet is up closes the sheet '
        'with no error', (tester) async {
      _phone(tester);
      final isShown = ValueNotifier(true);
      addTearDown(isShown.dispose);
      await tester.pumpWidget(_app(isShown: isShown));
      await _openAndType(tester, 'ger');

      isShown.value = false;
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('removing the combobox in the frame its sheet opens leaves no '
        'error', (tester) async {
      _phone(tester);
      final isShown = ValueNotifier(true);
      addTearDown(isShown.dispose);
      await tester.pumpWidget(_app(isShown: isShown));

      final navigator = Navigator.of(tester.element(_pageField));
      await tester.tap(_arrow);
      await _pumpUntil(tester, navigator.canPop);
      isShown.value = false;
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('closing the sheet in the frame it opens leaves the page '
        'field closed', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      final navigator = Navigator.of(tester.element(_pageField));

      await tester.tap(_arrow);
      await _pumpUntil(tester, navigator.canPop);
      navigator.pop();
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(tester.takeException(), isNull);
      await _openByArrowButton(tester);
      expect(_sheet, findsOneWidget);
    });
  });
  group('Combobox sheet pointer presses', () {
    Finder handle() => find.byWidgetPredicate(
      (widget) =>
          widget is ContainerLayout && widget.semantics?.label == 'Dismiss',
    );

    Offset padding(WidgetTester tester) {
      final frame = tester.getRect(
        find.descendant(of: _sheet, matching: find.byType(StratumFieldFrame)),
      );
      final sheet = tester.getRect(_sheet);
      return Offset((sheet.left + frame.left) / 2, frame.center.dy);
    }

    testWidgets('a mouse press held on the drag handle keeps the rows and '
        'the sheet height', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openByArrowButton(tester);
      final height = tester.getSize(_sheet).height;

      final gesture = await tester.startGesture(
        tester.getCenter(handle()),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(0, 3));
      await tester.pump(const Duration(milliseconds: 500));

      expect(_sheetRows, findsNWidgets(_countries.length));
      expect(tester.getSize(_sheet).height, height);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(_sheetRows, findsNWidgets(_countries.length));
      expect(tester.getRect(_sheet).bottom, 844);
    });

    testWidgets('a mouse press on the Body padding keeps the rows', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openByArrowButton(tester);

      final gesture = await tester.startGesture(
        padding(tester),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(_sheetRows, findsNWidgets(_countries.length));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_sheetRows, findsNWidgets(_countries.length));
    });

    testWidgets('a row tap after the field lost focus still picks the '
        'value', (tester) async {
      _phone(tester);
      final picked = <String>[];
      await tester.pumpWidget(_app(onSelected: picked.add));
      await _openByArrowButton(tester);

      final press = await tester.startGesture(
        padding(tester),
        kind: PointerDeviceKind.mouse,
      );
      await press.up();
      await tester.pumpAndSettle();
      expect(_isFocused(tester, _sheetField), isFalse);

      await tester.tap(find.widgetWithText(MenuItemRow, 'Germany'));
      await tester.pumpAndSettle();

      expect(picked, ['Germany']);
      expect(_pageText(tester), 'Germany');
    });
  });

  group('Combobox sheet body padding', () {
    for (final (name, menuStyle, edge) in <(String, StratumMenuStyle, double)>[
      ('floating sheet', StratumMenuStyle.floating, 8),
      ('bottom sheet', StratumMenuStyle.bottomSheet, 0),
    ]) {
      testWidgets('a $name insets its rows by the body padding and its '
          'field by the search row padding more', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app(menuStyle: menuStyle));
        await _openByArrowButton(tester);

        final theme = StratumTheme.of(tester.element(_sheet));
        final layout = tester.getRect(_sheet);
        final surfaceLeft = layout.left + edge;
        final surfaceRight = layout.right - edge;
        final firstRow = tester.getRect(_sheetRows.first);
        final side = focusBorderOutsideReach(tester.element(_sheet));
        expect(firstRow.left - surfaceLeft, side);
        expect(surfaceRight - firstRow.right, side);
        final field = tester.getRect(
          find.descendant(of: _sheet, matching: find.byType(StratumFieldFrame)),
        );
        expect(field.left - surfaceLeft, side + theme.space.sm);
        expect(surfaceRight - field.right, side + theme.space.sm);
      });
    }
  });

  group('Combobox sheet focus ring', () {
    FullWidgetState ringOfFirstRow(WidgetTester tester) => tester
        .widget<StratumFocusBorder>(
          find
              .descendant(
                of: _sheetRows.first,
                matching: find.byType(StratumFocusBorder),
              )
              .first,
        )
        .state;

    testWidgets('a sheet opened by touch highlights the first row with no '
        'focus ring', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(_highlighted(tester), 0);
      expect(ringOfFirstRow(tester), FullWidgetState.normal);
    });

    testWidgets('a sheet opened by the keyboard after one opened by touch '
        'draws the focus ring on the first row', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openByArrowButton(tester);
      expect(ringOfFirstRow(tester), FullWidgetState.normal);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
      expect(ringOfFirstRow(tester), FullWidgetState.focused);
    });

    testWidgets('a sheet opened by the keyboard draws the focus ring on the '
        'first row', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _focusPageByTab(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();

      expect(_highlighted(tester), 0);
      expect(ringOfFirstRow(tester), FullWidgetState.focused);
    });
  });

  group('Combobox sheet search field', () {
    Finder frame() =>
        find.descendant(of: _sheet, matching: find.byType(StratumFieldFrame));

    testWidgets('the sheet field is a large shaded field', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      final field = tester.widget<StratumFieldFrame>(frame());
      expect(field.size, WidgetSize.large);
      expect(field.style, StratumFieldStyle.shaded);
      expect(
        tester.getSize(frame()).height,
        StratumComboboxMetrics.of(WidgetSize.large).height,
      );
    });

    testWidgets('the sheet field pads its search icon 12 from the box start '
        'and 8 before the text, at 24 px in a 48 px box', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      final theme = StratumTheme.of(tester.element(_sheet));
      final box = tester.getRect(frame());
      final icon = tester.getRect(
        find.descendant(
          of: frame(),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Icon &&
                widget.icon == PhosphorIconsRegular.magnifyingGlass,
          ),
        ),
      );
      expect(icon.size, const Size.square(24));
      expect(icon.left - box.left, theme.space.sm);
      expect(tester.getRect(_sheetField).left - icon.right, theme.space.xs2);
      expect(box.height, 48);
    });

    testWidgets('the sheet field leads with the search icon', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      final icon = find.descendant(
        of: frame(),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              widget.icon == PhosphorIconsRegular.magnifyingGlass,
        ),
      );
      expect(icon, findsOneWidget);
      expect(
        tester.getTopLeft(icon).dx,
        lessThan(tester.getTopLeft(_sheetField).dx),
      );
    });
  });

  group('Combobox sheet row size', () {
    testWidgets('a small combobox draws large rows in its sheet', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      _phone(tester);
      await tester.pumpWidget(_app(size: WidgetSize.small));

      await _openByArrowButton(tester);

      final sizes = tester
          .widgetList<MenuItemRow>(_sheetRows)
          .map((row) => row.size);
      expect(sizes, hasLength(_countries.length));
      expect(sizes, everyElement(WidgetSize.large));
    });
  });

  group('Combobox sheet fill', () {
    for (final (mode, set) in [
      (ThemeMode.light, defaultThemeSet.light),
      (ThemeMode.dark, defaultThemeSet.dark!),
    ]) {
      for (final menuStyle in StratumMenuStyle.values) {
        testWidgets('a ${menuStyle.name} combobox sheet fills with the popover '
            'background in ${mode.name}', (tester) async {
          _phone(tester);
          await tester.pumpWidget(_app(menuStyle: menuStyle, themeMode: mode));

          await _openByArrowButton(tester);

          final theme = StratumTheme.of(tester.element(_sheet));
          final fill = tester
              .widgetList<AnimatedStyledBox>(
                find.descendant(
                  of: _sheet,
                  matching: find.byType(AnimatedStyledBox),
                ),
              )
              .firstWhere((box) => box.style?.dropShadow == theme.shadow.level4)
              .style!
              .backgroundColor;
          expect(fill, set.color.background.control.popover);
        });
      }
    }
  });

  group('Combobox sheet title', () {
    Finder titleIn(String text) =>
        find.descendant(of: _sheet, matching: find.text(text));

    int headings() => find.semantics
        .byPredicate((node) => node.getSemanticsData().flagsCollection.isHeader)
        .evaluate()
        .length;

    testWidgets('a Combobox with the label Country titles its sheet with it', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(titleIn(_label), findsOneWidget);
    });

    testWidgets('screen reader: the sheet title reads as a heading', (
      tester,
    ) async {
      _phone(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(headings(), 1);
      semantics.dispose();
    });

    for (final (labelName, label) in <(String, String?)>[
      ('no label', null),
      ('an empty label', ''),
    ]) {
      testWidgets('a Combobox with $labelName shows no sheet title', (
        tester,
      ) async {
        _phone(tester);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(_app(label: label));

        await _openByArrowButton(tester);

        expect(titleIn(_label), findsNothing);
        expect(headings(), 0);
        semantics.dispose();
      });
    }
  });

  group('Combobox presentation by window', () {
    testWidgets('a landscape phone window opens a bottom sheet', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app());

      await _openByArrowButton(tester);

      expect(
        ModalLayoutScope.maybeOf(tester.element(_sheetField))!.style,
        ModalLayoutStyle.bottomSheet,
      );
    });

    testWidgets('a combobox given the mobile window size on a tablet window '
        'opens a bottom sheet', (tester) async {
      await tester.pumpWidget(_app(givenWindowSize: WindowSize.mobile));

      await _openByArrowButton(tester);

      expect(
        ModalLayoutScope.maybeOf(tester.element(_sheetField))!.style,
        ModalLayoutStyle.bottomSheet,
      );
    });
  });

  group('Combobox disabled below the tablet window size', () {
    testWidgets(
      'a disabled combobox takes no focus and opens no sheet by the arrow '
      'button, a tap, or a screen reader tap',
      (tester) async {
        _phone(tester);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_app(disabled: true));

        await tester.tap(_arrow, warnIfMissed: false);
        await tester.pumpAndSettle();
        await tester.tap(_pageField, warnIfMissed: false);
        await tester.pumpAndSettle();
        await _focusPageByTab(tester);

        expect(_isFocused(tester, _pageField), isFalse);
        expect(_sheet, findsNothing);
        expect(
          tester
              .getSemantics(_pageField)
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isFalse,
        );
        handle.dispose();
      },
    );

    for (final (source, byAncestor) in [
      ('its own prop', false),
      ('a disabled ancestor', true),
    ]) {
      testWidgets('an open sheet closes when $source disables the combobox, '
          'with no report and no focus back on the field', (tester) async {
        _phone(tester);
        final turnsDisabled = ValueNotifier(false);
        addTearDown(turnsDisabled.dispose);
        final typed = <String>[];
        final picked = <String>[];
        await tester.pumpWidget(
          _app(
            turnsDisabled: turnsDisabled,
            byAncestor: byAncestor,
            onChanged: typed.add,
            onSelected: picked.add,
          ),
        );
        await _focusPageByTab(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        await tester.enterText(_sheetField, 'ger');
        await tester.pumpAndSettle();
        expect(_sheet, findsOneWidget);

        turnsDisabled.value = true;
        await tester.pumpAndSettle();

        expect(_sheet, findsNothing);
        expect(find.byType(MenuItemRow), findsNothing);
        expect(typed, ['ger']);
        expect(picked, isEmpty);
        expect(_isFocused(tester, _pageField), isFalse);
      });
    }

    testWidgets('after a disable closed the sheet, a tap on the field in a '
        'widened window shows the list again', (tester) async {
      _phone(tester);
      final turnsDisabled = ValueNotifier(false);
      addTearDown(turnsDisabled.dispose);
      await tester.pumpWidget(_app(turnsDisabled: turnsDisabled));
      await _openByArrowButton(tester);
      tester.view.physicalSize = const Size(800, 600);
      await tester.pumpAndSettle();
      turnsDisabled.value = true;
      await tester.pumpAndSettle();
      turnsDisabled.value = false;
      await tester.pumpAndSettle();

      await tester.tap(_pageField);
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(find.byType(MenuItemRow), findsWidgets);
    });
  });

  group('Combobox list presentation when the window narrows', () {
    testWidgets('an anchored list open when the window narrows is closed '
        'before the sheet opens, so one list shows', (tester) async {
      await tester.pumpWidget(_app());
      await _openByArrowButton(tester);
      expect(_sheet, findsNothing);
      expect(find.byType(MenuItemRow), findsWidgets);

      _phone(tester);
      await tester.pumpAndSettle();
      await tester.tap(_pageField);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
      expect(_sheetRows, findsNWidgets(_countries.length));
      expect(find.byType(MenuItemRow), findsNWidgets(_countries.length));
    });

    testWidgets('a sheet open when the window widens stays the only list, and '
        'closing it opens no anchored list', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app());
      await _openByArrowButton(tester);

      tester.view.physicalSize = const Size(800, 600);
      await tester.pumpAndSettle();

      expect(_sheet, findsOneWidget);
      expect(find.byType(MenuItemRow), findsNWidgets(_countries.length));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(_isFocused(tester, _pageField), isTrue);
      expect(_sheet, findsNothing);
      expect(find.byType(MenuItemRow), findsNothing);

      await _openByArrowButton(tester);

      expect(_sheet, findsNothing);
      expect(find.byType(MenuItemRow), findsWidgets);
    });
  });
}
