// ignore_for_file: implementation_imports, invalid_use_of_internal_member
import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk show InkWell;
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/navigation/tabs.stories.dart' as tabs;
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_focus_mode.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/src/core/navigation/navigation_panel.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/src/core/workbench/workbench.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';

Future<Uint8List> _shot(WidgetTester tester, Rect area) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final size = view.size;
  final bytes = await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  });
  final width = size.width.toInt();
  final out = <int>[];
  for (var y = area.top.floor(); y < area.bottom.ceil(); y++) {
    for (var x = area.left.floor(); x < area.right.ceil(); x++) {
      final i = (y * width + x) * 4;
      out.addAll(bytes!.sublist(i, i + 3));
    }
  }
  return Uint8List.fromList(out);
}

int _differing(Uint8List a, Uint8List b) {
  var count = 0;
  for (var i = 0; i < a.length; i += 3) {
    if (a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2]) count++;
  }
  return count;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _pumpCatalog(WidgetTester tester, String story) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final set = await loadDefaultThemeSet();
  final path = '${tabs.StratumTabsComponent.fullPath}/$story';
  final config = catalogConfig(
    components: [tabs.StratumTabsComponent],
    themes: {'default': set},
    initialRoute: Uri(path: '/', queryParameters: {'path': path}).toString(),
  );
  CatalogFocusMode.install();
  addTearDown(CatalogFocusMode.uninstall);
  await tester.pumpWidget(WidgetbookApp(key: UniqueKey(), config: config));
  await _settle(tester);
}

bool _focusIsOnPanelRow(WidgetTester tester) =>
    _isRowNode(FocusManager.instance.primaryFocus);

bool _isRowNode(FocusNode? node) {
  final context = node?.context;
  if (context == null) return false;
  var onRow = false;
  var inPanel = false;
  context.visitAncestorElements((element) {
    if (element.widget is sdk.InkWell) onRow = true;
    if (element.widget is NavigationPanel) inPanel = true;
    return true;
  });
  return onRow && inPanel;
}

Future<void> _typeKey(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
  await _settle(tester);
}

Future<void> _pressStage(WidgetTester tester) async {
  final pointer = TestPointer(1, PointerDeviceKind.mouse);
  await tester.sendEventToBinding(pointer.down(const Offset(900, 700)));
  await tester.sendEventToBinding(pointer.up());
  await _settle(tester);
}

void main() {
  testWidgets(
    'the navigation panel draws its focus highlight after a key and hides it '
    'after a pointer press',
    (tester) async {
      await _pumpCatalog(tester, StoryNames.example);
      final panel = tester.getRect(find.byType(NavigationPanel));
      final unfocused = await _shot(tester, panel);

      FocusManager.instance.rootScope.descendants
          .firstWhere((node) => _isRowNode(node) && node.rect.width > 100)
          .requestFocus();
      await _typeKey(tester);
      expect(_focusIsOnPanelRow(tester), isTrue);
      expect(_differing(unfocused, await _shot(tester, panel)), greaterThan(0));

      await _pressStage(tester);
      expect(_focusIsOnPanelRow(tester), isTrue);
      expect(_differing(unfocused, await _shot(tester, panel)), 0);

      await _typeKey(tester);
      expect(_differing(unfocused, await _shot(tester, panel)), greaterThan(0));
    },
  );

  testWidgets(
    'a stage component shows its ring on a key that moves no focus after a '
    'press',
    (tester) async {
      await _pumpCatalog(tester, StoryNames.example);
      final scene = tester.getRect(find.byKey(exampleSceneKey));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settle(tester);
      var inScene = false;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((e) {
        if (e.widget.key == exampleSceneKey) inScene = true;
        return !inScene;
      });
      expect(inScene, isTrue);

      await _pressStage(tester);
      final hidden = await _shot(tester, scene);
      await _typeKey(tester);

      expect(_differing(hidden, await _shot(tester, scene)), greaterThan(0));
    },
  );

  testWidgets(
    'the selected story and its knob values survive a key, a press, and a key',
    (tester) async {
      await _pumpCatalog(tester, StoryNames.playground);
      final state = WidgetbookState.of(tester.element(find.byType(Workbench)));
      // The knob below writes into a story every test of the isolate shares.
      addTearDown(state.story!.resetArgs);
      state.updateQueryGroup('direction', QueryGroup({'value': 'vertical'}));
      await _settle(tester);
      final story = state.story;
      String? direction() => state.story!.args.safeList
          .firstWhere((arg) => arg.name == 'direction')
          .toQueryGroup()
          ?.toParam();

      await _typeKey(tester);
      await _pressStage(tester);
      await _typeKey(tester);

      expect(state.story, same(story));
      expect(direction(), QueryGroup({'value': 'vertical'}).toParam());
    },
  );
}
