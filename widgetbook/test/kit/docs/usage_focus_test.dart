import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../support/catalog_theme.dart';

class _NoArgs extends StoryArgs<_Stub> {
  const _NoArgs();

  @override
  List<Arg?> get list => const [];
}

class _Stub extends StatelessWidget {
  const _Stub();

  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 20);
}

class _StubStory extends Story<_Stub, _NoArgs> {
  _StubStory()
    : super(name: 'Story', args: const _NoArgs(), builder: (_, _) => _Stub());
}

const _pushedText = 'pushed route';

/// Opens the story of a stub page, then its docs node from the keyboard, the
/// docs holding one box per usage of [usages].
Future<void> _openDocsFromStory(
  WidgetTester tester,
  List<CatalogUsage> usages,
) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final set = await loadDefaultThemeSet();
  final component = Component(
    name: 'Stub',
    path: 'Foundation',
    docsBuilder: (_) => [
      WidgetDocBlock(
        ColumnLayout(children: [for (final usage in usages) UsageBox(usage)]),
      ),
    ],
    stories: [_StubStory()],
  );
  final route = Uri(
    path: '/',
    queryParameters: {'path': '${component.fullPath}/Story'},
  ).toString();
  await tester.pumpWidget(
    WidgetbookApp(
      key: UniqueKey(),
      config: Config(
        components: catalogConfig(
          components: [component],
          themes: {'default': set},
        ).components,
        addons: catalogAddons({'default': set}),
        initialRoute: route,
      ),
    ),
  );
  await tester.pumpAndSettle();

  Focus.of(tester.element(find.text('Docs'))).requestFocus();
  await tester.pump();
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();

  expect(find.byType(UsageBox), findsNWidgets(usages.length));
}

/// Whether [node] sits inside a widget of type [T].
bool _inside<T extends Widget>(WidgetTester tester, FocusNode? node) {
  final context = node?.context;
  return context != null &&
      find
          .ancestor(
            of: find.byElementPredicate((e) => e == context),
            matching: find.byType(T),
          )
          .evaluate()
          .isNotEmpty;
}

/// The label of the usage button the keyboard focus sits on, or null.
String? _focusedButton(WidgetTester tester) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  final button = find.ancestor(
    of: find.byElementPredicate((e) => e == context),
    matching: find.byType(TextButton),
  );
  if (!_inside<UsageBox>(tester, FocusManager.instance.primaryFocus)) {
    return null;
  }
  if (button.evaluate().isEmpty) return null;
  return tester
      .widget<Text>(
        find.descendant(of: button.first, matching: find.byType(Text)),
      )
      .data;
}

void main() {
  RunUsage run() => RunUsage(code: 'show()', run: (_) {});

  testWidgets('opening the docs leaves keyboard focus outside every preview', (
    tester,
  ) async {
    await _openDocsFromStory(tester, [run(), run()]);

    expect(
      _inside<UsagePreview>(tester, FocusManager.instance.primaryFocus),
      isFalse,
    );
  });

  testWidgets('Tab reaches each Run and its Copy, one example after the '
      'other', (tester) async {
    await _openDocsFromStory(tester, [run(), run()]);

    Focus.of(tester.element(find.text('Run').first)).requestFocus();
    await tester.pump();
    final reached = [_focusedButton(tester)!];
    for (var i = 0; i < 30 && reached.length < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final label = _focusedButton(tester);
      if (label != null) reached.add(label);
    }

    expect(reached, ['Run', 'Copy', 'Run', 'Copy']);
  });

  testWidgets('a route that Run opens still takes the focus', (tester) async {
    await _openDocsFromStory(tester, [
      RunUsage(
        code: 'show()',
        run: (context) => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const Text(_pushedText)),
        ),
      ),
    ]);

    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();

    expect(find.text(_pushedText), findsOneWidget);
    final focus = FocusManager.instance.primaryFocus;
    expect(
      find
          .ancestor(
            of: find.text(_pushedText),
            matching: find.byWidgetPredicate((w) => w is FocusScope),
          )
          .evaluate()
          .map((e) => (e.widget as FocusScope).focusNode)
          .toSet()
          .intersection({focus, ...?focus?.ancestors}),
      isNotEmpty,
    );
  });
}
