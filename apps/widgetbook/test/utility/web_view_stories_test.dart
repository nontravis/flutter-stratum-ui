@TestOn('browser')
library;

import 'package:flutter_stratum_ui/src/components/common/model/web_view/web_view_navigation_decision.dart';
import 'package:flutter_stratum_ui/src/components/common/model/web_view/web_view_source.dart';
import 'package:flutter_stratum_ui/src/components/common/web_view/stratum_web_view.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/callback_report.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:stratum_ui_widgetbook/utility/web_view.stories.dart';
// ignore: implementation_imports, the scope has no public export.
import 'package:widgetbook/src/core/state/widgetbook_scope.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/knob_probe.dart';
import 'web_view_theme_yaml.g.dart';
import '../support/story_examples.dart';

/// Each Example scenario with the Thai text its scene draws once.
const _exampleScenes = {
  'E-commerce - help center article': 'นโยบายการคืนสินค้า',
  'Insurance - read the policy terms before buying':
      'เงื่อนไขกรมธรรม์ประกันเดินทาง',
  'Ticketing - venue guide from the organizer': 'คู่มือสถานที่จัดงาน',
};

/// The package default theme, parsed from its embedded yaml: the browser run
/// has neither `dart:io` nor an asset bundle.
final _defaultThemes = StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: const StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: defaultThemeYaml,
    ),
  ),
);

/// The app a scenario is built under: the default theme, in Thai.
Widget _themedThaiApp(BuildContext context, Widget child) =>
    StratumThemeApplication(
      themes: _defaultThemes,
      themeMode: ThemeMode.light,
      child: MaterialApp(
        locale: const Locale('th'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en'), Locale('th')],
        home: Scaffold(body: child),
      ),
    );

void main() {
  test('slot, bool, and style params take their kit '
      'knobs', () {
    final source = $Playground.args.sourceArg;

    expect($Playground.args.javaScriptEnabledArg, isA<BoolArg>());
    expect(source, isA<RequiredPresetArg<StratumWebViewSource>>());
    expect(
      [
        for (final p
            in (source as RequiredPresetArg<StratumWebViewSource>).values)
          p.name,
      ],
      ['HTML sample', 'example.com'],
    );
  });

  testWidgets('the Playground passes each navigationPolicy preset through', (
    tester,
  ) async {
    final policy =
        $Playground.args.navigationPolicyArg
            as PresetArg<StratumNavigationDecision Function(Uri url)>;
    final initial = policy.value;
    addTearDown(() => policy.value = initial);
    final built = <StratumWebView>[];
    for (final preset in policy.values) {
      policy.value = preset;
      await tester.pumpWidget(
        probeApp(
          child: CallbackReport(
            child: Builder(
              builder: (context) {
                built.add($Playground.builder(context, $Playground.args));
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
    }

    expect(built.first.onMessage, isNotNull);
    expect(built.first.onPageStarted, isNotNull);
    expect(built.first.onPageFinished, isNotNull);
    expect(built.first.onError, isNotNull);
    expect(built.first.onNavigationRequest, isNull, reason: 'None');
    expect(
      built.last.onNavigationRequest?.call(Uri.parse('https://example.com')),
      StratumNavigationDecision.prevent,
      reason: 'Prevent all',
    );
  });

  for (final (language, text) in const [('th', 'สวัสดี'), ('en', 'Hello')]) {
    testWidgets('the HTML sample greets in $language under '
        'that toolbar language', (tester) async {
      final sources =
          $Playground.args.sourceArg as RequiredPresetArg<StratumWebViewSource>;
      late StratumWebViewSource built;
      await tester.pumpWidget(
        probeApp(
          locale: Locale(language),
          child: Builder(
            builder: (context) {
              built = sources.values.first.valueOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(built, StratumWebViewSource.html('<p>$text</p>'));
    });
  }

  testWidgets('the Playground lays out in a bounded story '
      'area', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 600,
            child: Builder(
              builder: (context) => $Playground.setup(
                context,
                Builder(
                  builder: (inner) =>
                      $Playground.builder(inner, $Playground.args),
                ),
                $Playground.args,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(StratumWebView), findsOneWidget);
  });

  for (final (index, MapEntry(key: name, value: text))
      in _exampleScenes.entries.indexed) {
    testWidgets('each Example scenario draws its own scene in '
        'Thai: $name', (tester) async {
      final example = storyExamples($Example)[index];
      expect(example.name, name);

      await tester.pumpWidget(
        Builder(
          builder: (context) => _themedThaiApp(
            context,
            CallbackReport(child: Builder(builder: example.scene)),
          ),
        ),
      );
      await tester.pump();

      expect(find.text(text), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the Web view "Real uses" page draws every Example scene in '
      'Thai', (tester) async {
    final scenario = $Example.scenarios.single;
    expect(scenario.name, realUsesScenarioName);

    await tester.pumpWidget(
      Builder(
        builder: (context) => scenario.buildWithConfig(
          context,
          Config(appBuilder: _themedThaiApp),
        ),
      ),
    );
    await tester.pump();

    for (final text in _exampleScenes.values) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('each Web view Accessibility scenario draws the web view', (
    tester,
  ) async {
    for (final scenario in $Accessibility.scenarios) {
      await tester.pumpWidget(
        Builder(
          builder: (context) => scenario.buildWithConfig(
            context,
            Config(appBuilder: _themedThaiApp),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(StratumWebView), findsWidgets, reason: scenario.name);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
  });

  group('on the mobile window', () {
    // The catalog's mobile toolbar size, which the catalog-wide matrices
    // cannot open for a page that needs a browser.
    const mobile = Size(390, 844);

    void useMobileWindow(WidgetTester tester) {
      tester.view.physicalSize = mobile;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    // Widgetbook reads the browser's own URL fragment before the route it is
    // given, so a catalog open cannot reach a page in a Chrome test run; the
    // Docs blocks draw under a state that holds the page instead.
    testWidgets('the Docs page blocks draw with no error', (tester) async {
      useMobileWindow(tester);
      // ignore: invalid_use_of_internal_member, no public way builds a state.
      final state = WidgetbookState(
        config: catalogConfig(
          components: [StratumWebViewComponent],
          themes: {'default': _defaultThemes},
        ),
      )..updatePath(StratumWebViewComponent.docsPath);
      final blocks = StratumWebViewComponent.docsBuilder!(const []);
      await tester.pumpWidget(
        Builder(
          builder: (context) => _themedThaiApp(
            context,
            WidgetbookScope(
              state: state,
              child: SingleChildScrollView(child: Column(children: blocks)),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(blocks, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Playground draws the web view with no error', (
      tester,
    ) async {
      useMobileWindow(tester);
      await tester.pumpWidget(
        Builder(
          builder: (context) => _themedThaiApp(
            context,
            Builder(
              builder: (context) => $Playground.setup(
                context,
                Builder(
                  builder: (inner) =>
                      $Playground.builder(inner, $Playground.args),
                ),
                $Playground.args,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(StratumWebView), findsOneWidget);
    });

    testWidgets('Variants draws one grid with no error', (tester) async {
      useMobileWindow(tester);
      await tester.pumpWidget(
        Builder(
          builder: (context) => _themedThaiApp(
            context,
            Builder(
              builder: (context) => $Variants.setup(
                context,
                Builder(
                  builder: (inner) => $Variants.builder(inner, $Variants.args),
                ),
                $Variants.args,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(VariantsGrid), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
