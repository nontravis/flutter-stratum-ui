// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/placeholder_page/placeholder_page.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/dart_code_view.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_contrast.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_pane.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/sample_text.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../support/catalog_theme.dart';
import '../../support/knob_probe.dart';

/// Records the `text` of every `Clipboard.setData` call.
List<String> _recordClipboard(WidgetTester tester) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

/// Makes every `Clipboard.setData` call throw a [PlatformException].
void _failClipboard(WidgetTester tester) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        throw PlatformException(code: 'unavailable');
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
}

/// Records every [debugPrint] message until the test ends.
List<String> _recordDebugPrint() {
  final logged = <String>[];
  final original = debugPrint;
  debugPrint = (message, {wrapWidth}) => logged.add(message ?? '');
  addTearDown(() => debugPrint = original);
  return logged;
}

/// Records every `announce` message of [SystemChannels.accessibility].
List<String> _recordAnnouncements(WidgetTester tester) {
  final announced = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        announced.add((map['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return announced;
}

class _Stub extends StatelessWidget {
  const _Stub();

  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 20);
}

class _NoArgs extends StoryArgs<_Stub> {
  const _NoArgs();

  @override
  List<Arg?> get list => const [];
}

class _StubStory extends Story<_Stub, _NoArgs> {
  _StubStory()
    : super(name: 'Story', args: const _NoArgs(), builder: (_, _) => _Stub());
}

void _setView(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpBoxes(
  WidgetTester tester,
  List<CatalogUsage> usages, {
  double width = 1200,
}) async {
  _setView(tester, width);
  final set = await loadDefaultThemeSet();
  await tester.pumpWidget(
    probeApp(
      child: StratumThemeApplication(
        themes: set,
        themeMode: ThemeMode.light,
        child: SingleChildScrollView(
          child: ColumnLayout(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, usage) in usages.indexed)
                UsageBox(usage, number: index + 1),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Opens the docs node of a stub page whose only block is a [UsageBox] of
/// [usage], with the toolbar set to [language] and [theme], and the docs pane
/// drawn in [paneMode].
Future<void> _openUsage(
  WidgetTester tester,
  CatalogUsage usage, {
  String language = 'en',
  String theme = 'default · Light',
  sdk.ThemeMode paneMode = sdk.ThemeMode.light,
}) async {
  _setView(tester, 1200);
  final set = await loadDefaultThemeSet();
  final component = Component(
    name: 'Stub',
    path: 'Foundation',
    docsBuilder: (_) => [WidgetDocBlock(UsageBox(usage))],
    stories: [_StubStory()],
  );
  final route = Uri(
    path: '/',
    queryParameters: {
      'path': component.docsPath,
      'locale': QueryGroup({'name': language}).toParam(),
      'theme': QueryGroup({'name': theme}).toParam(),
    },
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
        themeMode: paneMode,
        initialRoute: route,
      ),
    ),
  );
  await tester.pumpAndSettle();

  expect(find.byType(UsageBox), findsOneWidget);
}

/// The contrast of the [text] button's label in [state] against [surface] with
/// the button's overlay for that state blended in.
double _labelContrast(
  WidgetTester tester,
  String text,
  WidgetState state,
  Color surface,
) {
  final style = tester
      .widget<TextButton>(find.widgetWithText(TextButton, text))
      .style!;
  final overlay = style.overlayColor!.resolve({state})!;
  return contrastRatio(
    style.foregroundColor!.resolve({state})!,
    Color.alphaBlend(overlay, surface),
  );
}

ShowUsage _show({String code = 'Stub()', bool fill = false}) =>
    ShowUsage(code: code, build: (_) => const _Stub(), fill: fill);

void main() {
  setUp(resetDartCodeViewCache);

  for (final width in [360.0, 1200.0]) {
    testWidgets('a show example draws its preview above its code at '
        '${width.toInt()} px', (tester) async {
      await _pumpBoxes(tester, [_show()], width: width);

      final preview = find.descendant(
        of: find.byType(UsagePreview),
        matching: find.byType(_Stub),
      );
      expect(preview, findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(UsagePreview)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(DartCodeView)).dy),
      );
      expect(
        tester.getTopLeft(find.byType(UsagePreview)).dy,
        lessThan(tester.getTopLeft(find.byType(DartCodeView)).dy),
      );
    });
  }

  testWidgets("copy puts only that example's code on the clipboard", (
    tester,
  ) async {
    final copied = _recordClipboard(tester);
    await _pumpBoxes(tester, [_show(code: 'A()'), _show(code: 'B()')]);

    await tester.tap(find.text('Copy').at(1));
    await tester.pump();

    expect(copied, ['B()']);
    final button = tester.getTopRight(
      find.widgetWithText(TextButton, 'Copy').at(1),
    );
    final box = tester.getTopRight(find.byType(DartCodeView).at(1));
    expect((button - box).distance, lessThan(0.01));
  });

  for (final (language, copy, copied) in [
    ('en', 'Copy', 'Copied'),
    ('th', 'คัดลอก', 'คัดลอกแล้ว'),
  ]) {
    testWidgets('a tap on Copy shows and announces the confirmation: '
        '$language', (tester) async {
      final recorded = _recordClipboard(tester);
      final announced = _recordAnnouncements(tester);
      await _openUsage(tester, _show(code: 'A()'), language: language);

      expect(find.text(copied), findsNothing);
      await tester.tap(find.text(copy));
      await tester.pump();

      expect(recorded, ['A()']);
      expect(find.text(copied), findsOneWidget);
      expect(announced, [copied]);
    });
  }

  testWidgets('the Copied confirmation goes after its display time and the '
      'action reads Copy again', (tester) async {
    _recordClipboard(tester);
    await _openUsage(tester, _show());

    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(find.text('Copied'), findsOneWidget);

    await tester.pump(usageCopiedDuration - const Duration(milliseconds: 1));
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.text('Copied'), findsNothing);
    expect(find.text('Copy'), findsOneWidget);
  });

  for (final (language, copy, failed) in [
    ('en', 'Copy', 'Copy failed'),
    ('th', 'คัดลอก', 'คัดลอกไม่สำเร็จ'),
  ]) {
    testWidgets('a failed copy shows, announces, and logs the failure instead '
        'of Copied, then clears: $language', (tester) async {
      _failClipboard(tester);
      final announced = _recordAnnouncements(tester);
      final logged = _recordDebugPrint();
      await _openUsage(tester, _show(), language: language);

      await tester.tap(find.text(copy));
      await tester.pump();

      expect(find.text('Copied'), findsNothing);
      expect(find.text('คัดลอกแล้ว'), findsNothing);
      expect(find.text(failed), findsOneWidget);
      expect(announced, [failed]);
      expect(logged, hasLength(1));

      await tester.pump(usageCopiedDuration - const Duration(milliseconds: 1));
      expect(find.text(failed), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text(failed), findsNothing);
    });
  }

  testWidgets('a later copy replaces the failed message and restarts the '
      'time', (tester) async {
    _failClipboard(tester);
    await _openUsage(tester, _show());
    await tester.tap(find.text('Copy'));
    await tester.pump();
    await tester.pump(usageCopiedDuration - const Duration(seconds: 1));
    expect(find.text('Copy failed'), findsOneWidget);

    _recordClipboard(tester);
    await tester.tap(find.text('Copy'));
    await tester.pump();

    expect(find.text('Copy failed'), findsNothing);
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(usageCopiedDuration - const Duration(seconds: 1));
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Copied'), findsNothing);
  });

  testWidgets('a second copy restarts the Copied time', (tester) async {
    _recordClipboard(tester);
    await _openUsage(tester, _show());

    await tester.tap(find.text('Copy'));
    await tester.pump();
    await tester.pump(usageCopiedDuration - const Duration(seconds: 1));
    await tester.tap(find.text('Copy'));
    await tester.pump();
    await tester.pump(usageCopiedDuration - const Duration(seconds: 1));

    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Copied'), findsNothing);
  });

  testWidgets('a box removed while Copied shows leaves no timer running', (
    tester,
  ) async {
    _recordClipboard(tester);
    await _pumpBoxes(tester, [_show()]);
    await tester.tap(find.text('Copy'));
    await tester.pump();

    await tester.pumpWidget(probeApp(child: const SizedBox()));

    // The test binding fails the test when a timer is still pending here.
    expect(tester.takeException(), isNull);
  });

  testWidgets('the buttons of a page with one example carry the plain action '
      'name', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await _openUsage(tester, RunUsage(code: 'a()', run: (_) {}));

      String label(String text) =>
          tester.getSemantics(find.widgetWithText(TextButton, text)).label;
      expect([label('Run'), label('Copy')], ['Run', 'Copy']);
    } finally {
      handle.dispose();
    }
  });

  for (final (language, example, copy, run) in [
    ('en', 'Example', 'Copy', 'Run'),
    ('th', 'ตัวอย่าง', 'คัดลอก', 'ลองรัน'),
  ]) {
    testWidgets('each Copy and Run button of a page names its example to a '
        'screen reader: $language', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        final set = await loadDefaultThemeSet();
        _setView(tester, 1200);
        final component = Component(
          name: 'Stub',
          path: 'Foundation',
          docsBuilder: (_) => [
            WidgetDocBlock(
              ColumnLayout(
                children: [
                  UsageBox(RunUsage(code: 'a()', run: (_) {}), number: 1),
                  UsageBox(RunUsage(code: 'b()', run: (_) {}), number: 2),
                ],
              ),
            ),
          ],
          stories: [_StubStory()],
        );
        await tester.pumpWidget(
          WidgetbookApp(
            key: UniqueKey(),
            config: Config(
              components: catalogConfig(
                components: [component],
                themes: {'default': set},
              ).components,
              addons: catalogAddons({'default': set}),
              initialRoute: Uri(
                path: '/',
                queryParameters: {
                  'path': component.docsPath,
                  'locale': QueryGroup({'name': language}).toParam(),
                },
              ).toString(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        String label(String text, int at) => tester
            .getSemantics(find.widgetWithText(TextButton, text).at(at))
            .label;
        expect(
          [label(run, 0), label(copy, 0), label(run, 1), label(copy, 1)],
          [
            '$run: $example 1',
            '$copy: $example 1',
            '$run: $example 2',
            '$copy: $example 2',
          ],
        );
      } finally {
        handle.dispose();
      }
    });
  }

  testWidgets('a setup example shows code and no preview', (tester) async {
    await _pumpBoxes(tester, [
      SetupUsage(code: 'Stub()', source: () => const _Stub()),
    ]);

    expect(find.byType(UsagePreview), findsNothing);
    expect(find.byType(DartCodeView), findsOneWidget);
  });

  testWidgets('a setup example adds no gap above its code', (tester) async {
    await _pumpBoxes(tester, [
      SetupUsage(code: 'Stub()', source: () => const _Stub()),
    ]);

    expect(
      tester.getTopLeft(find.byType(DartCodeView)).dy,
      tester.getTopLeft(find.byType(UsageBox)).dy,
    );
  });

  testWidgets('the preview stage is wider than the mobile viewport', (
    tester,
  ) async {
    await _openUsage(tester, _show());

    final band = find.descendant(
      of: find.byType(UsagePreview),
      matching: find.byWidgetPredicate(
        (w) => w is Padding && w.padding == const EdgeInsets.all(12),
      ),
    );
    expect(tester.getSize(band).width, greaterThan(390));
  });

  testWidgets('the first code line sits below the Copy button', (tester) async {
    final code = 'Stub(${'argument: 1, ' * 12})';
    await _pumpBoxes(tester, [_show(code: code)], width: 360);

    final button = tester.getRect(find.widgetWithText(TextButton, 'Copy'));
    final text = tester.getRect(find.byType(SelectableText));

    expect(text.top, greaterThanOrEqualTo(button.bottom));
  });

  for (final scale in [2.0, 3.0, 4.0]) {
    testWidgets('the first code line sits below the Copy button at $scale '
        'times the text size', (tester) async {
      final code = 'Stub(${'argument: 1, ' * 12})';
      _setView(tester, 360);
      await tester.pumpWidget(
        probeApp(
          child: MediaQuery(
            data: const MediaQueryData().copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            child: SingleChildScrollView(child: UsageBox(_show(code: code))),
          ),
        ),
      );
      await tester.pump();

      final button = tester.getRect(find.widgetWithText(TextButton, 'Copy'));
      final text = tester.getRect(find.byType(SelectableText));

      expect(text.top, greaterThanOrEqualTo(button.bottom));
    });
  }

  testWidgets('a screen-filling preview sits on a fixed-height stage', (
    tester,
  ) async {
    await _pumpBoxes(tester, [
      ShowUsage(
        code: 'StratumPlaceholderPage(title: "x")',
        build: (_) => const StratumPlaceholderPage(title: 'x'),
        fill: true,
      ),
    ]);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(UsagePreview)).height,
      usagePreviewFillHeight + 2,
    );
  });

  testWidgets('Run runs the call and its result appears in the stage', (
    tester,
  ) async {
    await _openUsage(
      tester,
      RunUsage(
        code: 'show()',
        run: (context) => Overlay.of(context).insert(
          OverlayEntry(
            builder: (_) =>
                const Positioned(top: 0, left: 0, child: Text('ran')),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Run'));
    await tester.pump();
    await tester.tap(find.text('Run'));
    await tester.pump();

    expect(find.text('ran'), findsNWidgets(2));
    final stage = tester.getRect(find.byType(UsagePreview));
    for (final element in find.text('ran').evaluate()) {
      final rect = tester.getRect(find.byElementPredicate((e) => e == element));
      expect(stage.contains(rect.topLeft), isTrue);
      expect(stage.contains(rect.bottomRight), isTrue);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets("the preview follows the toolbar's language and theme", (
    tester,
  ) async {
    final set = await loadDefaultThemeSet();
    await _openUsage(
      tester,
      ShowUsage(
        code: 'Text(close)',
        build: (context) => Text(SampleTexts.close.of(context)),
      ),
      language: 'th',
      theme: 'default · Dark',
    );

    expect(find.text('ปิด'), findsOneWidget);
    final band = find.descendant(
      of: find.byType(UsagePreview),
      matching: find.byWidgetPredicate(
        (w) => w is Padding && w.padding == const EdgeInsets.all(12),
      ),
    );
    expect(band, findsOneWidget);
    final fills = find
        .ancestor(of: band, matching: find.byType(ContainerLayout))
        .evaluate()
        .map((e) => (e.widget as ContainerLayout).style?.backgroundColor);
    expect(
      fills,
      contains(
        set
            .pick(dark: true, highContrast: false)
            .color
            .background
            .defaults
            .normal,
      ),
    );
  });

  for (final paneMode in [sdk.ThemeMode.light, sdk.ThemeMode.dark]) {
    testWidgets('the Copy label reads at 4.5:1 or more on the code surface in '
        'a ${paneMode.name} pane', (tester) async {
      await _openUsage(tester, _show(), paneMode: paneMode);

      final surface = docsPaneLook(tester.element(find.byType(DartCodeView)))
          .codeSurface;
      final label = tester.widget<RichText>(
        find.descendant(
          of: find.widgetWithText(TextButton, 'Copy'),
          matching: find.byType(RichText),
        ),
      );
      expect(
        contrastRatio(label.text.style!.color!, surface),
        greaterThanOrEqualTo(docsMinContrast),
      );
    });
  }

  for (final (theme, paneMode) in [
    ('default · Light', sdk.ThemeMode.dark),
    ('default · Dark', sdk.ThemeMode.light),
  ]) {
    testWidgets('the Run label reads at 4.5:1 or more on the stage in the '
        '$theme theme under a ${paneMode.name} pane', (tester) async {
      await _openUsage(
        tester,
        RunUsage(code: 'show()', run: (_) {}),
        theme: theme,
        paneMode: paneMode,
      );

      final set = await loadDefaultThemeSet();
      final fill = set
          .pick(dark: theme.endsWith('Dark'), highContrast: false)
          .color
          .background
          .defaults
          .normal;
      final label = tester.widget<RichText>(
        find.descendant(
          of: find.widgetWithText(TextButton, 'Run'),
          matching: find.byType(RichText),
        ),
      );
      expect(
        contrastRatio(label.text.style!.color!, fill),
        greaterThanOrEqualTo(docsMinContrast),
      );
    });
  }

  for (final state in [
    WidgetState.hovered,
    WidgetState.focused,
    WidgetState.pressed,
  ]) {
    testWidgets('the Copy label reads at 4.5:1 or more on the code surface '
        'while ${state.name}', (tester) async {
      await _openUsage(tester, _show());

      final surface = docsPaneLook(tester.element(find.byType(DartCodeView)))
          .codeSurface;
      expect(
        _labelContrast(tester, 'Copy', state, surface),
        greaterThanOrEqualTo(docsMinContrast),
      );
    });

    for (final theme in ['default · Light', 'default · Dark']) {
      testWidgets('the Run label reads at 4.5:1 or more on the stage while '
          '${state.name} in the $theme theme', (tester) async {
        await _openUsage(
          tester,
          RunUsage(code: 'show()', run: (_) {}),
          theme: theme,
        );

        final set = await loadDefaultThemeSet();
        final surface = set
            .pick(dark: theme.endsWith('Dark'), highContrast: false)
            .color
            .background
            .defaults
            .normal;
        expect(
          _labelContrast(tester, 'Run', state, surface),
          greaterThanOrEqualTo(docsMinContrast),
        );
      });
    }
  }

  for (final (language, run, copy) in [
    ('th', 'ลองรัน', 'คัดลอก'),
    ('en', 'Run', 'Copy'),
  ]) {
    testWidgets("the labels follow the toolbar's language: $language", (
      tester,
    ) async {
      await _openUsage(
        tester,
        RunUsage(code: 'show()', run: (_) {}),
        language: language,
      );

      expect(find.text(run), findsOneWidget);
      expect(find.text(copy), findsOneWidget);
    });
  }
}
