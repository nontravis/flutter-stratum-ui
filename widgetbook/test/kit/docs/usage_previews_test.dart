import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/dart_code_view.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../support/catalog_pages.dart';
import '../../support/catalog_theme.dart';

/// One usage example of one page, named by its page and place in the list.
class _Example {
  const _Example(this.page, this.index, this.usage);

  final String page;
  final int index;
  final CatalogUsage usage;

  String get name => '$page #${index + 1}';
}

/// Every example a page's Usage section draws, except the ones that only
/// draw in a browser (`webview_flutter` has no VM platform) and the setup
/// examples, which show code alone.
List<_Example> _examples() => [
  for (final component in components)
    if (!needsBrowser('${component.path}/${component.name}'))
      for (final block
          in component.docsBuilder?.call([]).whereType<UsageDocBlock>() ??
              const <UsageDocBlock>[])
        for (final (index, usage) in block.docs.usage.indexed)
          if (usage is! SetupUsage)
            _Example('${component.path}/${component.name}', index, usage),
];

/// One way a Developer's browser and toolbar can differ from the default:
/// the width of the window and the toolbar settings in the link.
///
/// [appliesTo] fails unless a context inside the stage shows the setting, so
/// a misspelled toolbar key cannot leave a test running the default.
class _Setting {
  const _Setting(
    this.name, {
    this.width = 1200,
    this.toolbar = const {},
    this.appliesTo = _anything,
  });

  final String name;
  final double width;
  final Map<String, Map<String, String>> toolbar;
  final void Function(BuildContext stage) appliesTo;
}

void _anything(BuildContext stage) {}

final _settings = [
  const _Setting('the default toolbar'),
  const _Setting('a 360 px window', width: 360),
  _Setting(
    '200% text',
    toolbar: const {
      'text-scale': {'factor': '2'},
    },
    appliesTo: (stage) => expect(MediaQuery.textScalerOf(stage).scale(10), 20),
  ),
  _Setting(
    'right to left',
    toolbar: const {
      'right-to-left': {'enabled': 'true'},
    },
    appliesTo: (stage) => expect(Directionality.of(stage), TextDirection.rtl),
  ),
  _Setting(
    'Thai',
    toolbar: const {
      'locale': {'name': 'th'},
    },
    appliesTo: (stage) =>
        expect(Localizations.localeOf(stage).languageCode, 'th'),
  ),
  _Setting(
    'the dark theme',
    toolbar: const {
      'theme': {'name': 'default · Dark'},
    },
    appliesTo: (stage) => expect(Theme.of(stage).brightness, Brightness.dark),
  ),
];

Future<void> _openUsage(
  WidgetTester tester,
  CatalogUsage usage,
  _Setting setting,
) async {
  tester.view.physicalSize = Size(setting.width, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final set = await loadDefaultThemeSet();
  final component = Component(
    name: 'Stub',
    path: 'Foundation',
    docsBuilder: (_) => [WidgetDocBlock(UsageBox(usage))],
    stories: <Story<Widget, StoryArgs<Widget>>>[],
  );
  final route = Uri(
    path: '/',
    queryParameters: {
      'path': component.docsPath,
      for (final MapEntry(:key, :value) in setting.toolbar.entries)
        key: QueryGroup(value).toParam(),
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
        initialRoute: route,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(resetDartCodeViewCache);

  for (final setting in _settings) {
    for (final example in _examples()) {
      testWidgets('a usage example of ${example.name} draws its preview '
          'without an exception under ${setting.name}', (tester) async {
        await _openUsage(tester, example.usage, setting);
        expect(tester.takeException(), isNull);
        setting.appliesTo(
          tester.element(
            find
                .descendant(
                  of: find.byType(UsagePreview),
                  matching: find.byType(Center),
                )
                .first,
          ),
        );

        if (example.usage is RunUsage) {
          await tester.tap(
            find.text(setting.name == 'Thai' ? 'ลองรัน' : 'Run'),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
        }

        await tester.pumpWidget(const SizedBox());
        await tester.pump(noticeCloseTime);
      });
    }
  }
}
