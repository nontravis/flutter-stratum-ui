import 'dart:async' show FutureOr;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../common/fakes/fake_stratum_theme.dart';

FutureOr<Iterable<String>> _matching(String query) => [
  for (final city in const ['Bangkok', 'Berlin', 'Bern', 'Boston'])
    if (city.toLowerCase().contains(query.toLowerCase())) city,
];

Widget _app(Widget field) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: child!),
  ),
  home: Align(
    alignment: Alignment.topCenter,
    child: SizedBox(width: 320, child: field),
  ),
);

void _desktop(WidgetTester tester) {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  FocusVisibility.resetForTesting();
  addTearDown(() {
    tester.view.reset();
    debugDefaultTargetPlatformOverride = null;
  });
}

Finder get _editable => find.byType(EditableText);

RenderEditable _render(WidgetTester tester) =>
    tester.renderObject<RenderEditable>(
      find.descendant(
        of: _editable,
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_Editable',
        ),
      ),
    );

bool _hasFocus(WidgetTester tester) =>
    tester.widget<EditableText>(_editable).focusNode.hasFocus;

/// Types [text], then drag-selects it with the mouse.
Future<void> _typeAndDragSelect(WidgetTester tester, String text) async {
  await tester.tap(_editable);
  await tester.pumpAndSettle();
  await tester.enterText(_editable, text);
  await tester.pumpAndSettle();
  final box = tester.getRect(_editable);
  final drag = await tester.startGesture(
    box.centerLeft + const Offset(1, 0),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump(const Duration(milliseconds: 50));
  await drag.moveTo(box.center);
  await tester.pump();
  await drag.moveTo(box.centerRight - const Offset(1, 0));
  await tester.pump();
  await drag.up();
  await tester.pumpAndSettle();
}

Future<void> _mouseTap(WidgetTester tester, Offset at) async {
  final tap = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
  await tap.up();
  await tester.pumpAndSettle();
}

Future<void> _tapOutside(WidgetTester tester) async {
  expect(_render(tester).selection!.isCollapsed, isFalse, reason: 'selected');
  expect(_hasFocus(tester), isTrue);
  await _mouseTap(tester, const Offset(640, 700));
  expect(_hasFocus(tester), isFalse, reason: 'a tap outside unfocuses');
}

void main() {
  for (final (name, field) in <(String, Widget)>[
    (
      'combobox',
      const StratumCombobox<String>(optionsBuilder: _matching, label: 'City'),
    ),
    ('text input', const StratumTextInput(label: 'City')),
  ]) {
    testWidgets('$name: an unfocused field keeps its selection and paints no '
        'highlight', (tester) async {
      _desktop(tester);
      await tester.pumpWidget(_app(field));
      await _typeAndDragSelect(tester, 'Bern');
      final selected = _render(tester).selection!;

      await _tapOutside(tester);

      expect(_render(tester).selection, selected);
      expect(_render(tester).selectionColor, isNull);
    });

    testWidgets('$name: a refocused field paints its kept selection again', (
      tester,
    ) async {
      _desktop(tester);
      await tester.pumpWidget(_app(field));
      await _typeAndDragSelect(tester, 'Bern');
      final selected = _render(tester).selection!;
      await _tapOutside(tester);

      tester.widget<EditableText>(_editable).focusNode.requestFocus();
      await tester.pumpAndSettle();

      expect(_render(tester).selection, selected);
      expect(_render(tester).selectionColor, isNotNull);
    });
  }
}
