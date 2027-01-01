import 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
import 'package:stratum_ui_widgetbook/feedback/indeterminate_progress_bar.stories.dart'
    show StratumIndeterminateProgressBarComponent;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/feedback/loading_more/loading_more.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/badge.stories.dart'
    show StratumBadgeComponent;
import 'package:stratum_ui_widgetbook/feedback/loading_more.stories.dart'
    show StratumLoadingMoreComponent;
import 'package:stratum_ui_widgetbook/feedback/spinner_indeterminate.stories.dart'
    show StratumSpinnerIndeterminateComponent;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_themes.dart';
import 'package:stratum_ui_widgetbook/shell/component_size_addon.dart';
import 'package:stratum_ui_widgetbook/shell/stratum_theme_addon.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';
import '../support/open_story.dart';
import '../support/story_examples.dart';

/// Story args of [_ProbeStory].
class _NoArgs extends StoryArgs<_SizeProbe> {
  const _NoArgs();

  @override
  List<Arg?> get list => const [];
}

/// A story that builds a [_SizeProbe] reporting to [onRead].
class _ProbeStory extends Story<_SizeProbe, _NoArgs> {
  _ProbeStory(String name, ValueChanged<WidgetSize> onRead)
    : super(
        name: name,
        args: const _NoArgs(),
        builder: (_, _) => _SizeProbe(onRead),
      );
}

/// Reads the default widget size of the theme above it.
class _SizeProbe extends StatelessWidget {
  const _SizeProbe(this.onRead);

  final ValueChanged<WidgetSize> onRead;

  @override
  Widget build(BuildContext context) {
    onRead(context.defaultWidgetSize());
    return const SizedBox(width: 10, height: 10);
  }
}

/// Reads the theme application nearest above it.
class _ApplicationProbe extends StatelessWidget {
  const _ApplicationProbe(this.onRead);

  final ValueChanged<StratumThemeApplication?> onRead;

  @override
  Widget build(BuildContext context) {
    onRead(
      context.dependOnInheritedWidgetOfExactType<StratumThemeApplication>(),
    );
    return const SizedBox(width: 10, height: 10);
  }
}

/// A [MaterialApp] whose home puts [child] under [application] and then the
/// size addon at [size].
Widget _sized(
  StratumThemeApplication Function(Widget child) application,
  WidgetSize size,
  Widget probe,
) => MaterialApp(
  home: application(
    Builder(
      builder: (context) => ComponentSizeAddon().apply(context, probe, size),
    ),
  ),
);

Component _probePage(String name, ValueChanged<WidgetSize> onRead) => Component(
  name: name,
  path: CatalogSection.foundation.label,
  stories: [_ProbeStory('${name}Story', onRead)],
);

final _pages = <Component>[
  StratumBadgeComponent,
  StratumLoadingMoreComponent,
  StratumSpinnerIndeterminateComponent,
];

final _badge = _pages.singleWhere((page) => page.name == 'Badge');

/// Expects every Badge on screen that sets no `size:` to draw at [size], and
/// at least one such Badge to show.
void _expectBadgesAt(WidgetTester tester, WidgetSize size, String reason) {
  final unsized = tester
      .elementList(find.byType(StratumBadge))
      .where((element) => (element.widget as StratumBadge).size == null)
      .toList();
  expect(unsized, isNotEmpty, reason: reason);
  for (final element in unsized) {
    expect(element.defaultWidgetSize(), size, reason: reason);
  }
}

void main() {
  test('the toolbar offers every component size and starts at '
      'medium', () {
    final addon = ComponentSizeAddon();

    expect(addon.initialValue, WidgetSize.medium);
    expect(
      (addon.field as ObjectDropdownField<WidgetSize>).values,
      WidgetSize.values,
    );
  });

  testWidgets('a component that sets no size draws at the toolbar size on '
      'every window size', (tester) async {
    for (final window in [WindowSize.mobile, WindowSize.desktop]) {
      WidgetSize? read;
      await openStory<_SizeProbe>(
        tester,
        '${CatalogSection.foundation.label}/Probe/ProbeStory',
        toolbar: {
          'viewport': {'name': window.name},
          'component-size': {'size': 'large'},
        },
        catalog: [_probePage('Probe', (size) => read = size)],
      );

      expect(read, WidgetSize.large, reason: window.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants and Accessibility stories follow the toolbar '
      'size', (tester) async {
    const toolbar = {
      'component-size': {'size': 'huge'},
    };

    await openStory<StratumBadge>(
      tester,
      '${_badge.fullPath}/${StoryNames.variants}',
      catalog: [_badge],
      toolbar: toolbar,
    );
    _expectBadgesAt(tester, WidgetSize.huge, StoryNames.variants);

    for (final name in [StoryNames.targetSize, StoryNames.everyTheme]) {
      await openAccessibilityScenario<StratumBadge>(
        tester,
        _badge,
        name,
        toolbar: toolbar,
      );
      _expectBadgesAt(tester, WidgetSize.huge, name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  test('a link naming no component size opens at medium', () {
    expect(
      ComponentSizeAddon().valueFromQueryGroup(QueryGroup({'size': 'giant'})),
      WidgetSize.medium,
    );
  });

  testWidgets('switching the theme keeps the component size', (tester) async {
    final set = await loadDefaultThemeSet();
    final themes = catalogThemes({'default': set});
    final themeAddon = stratumThemeAddon(themes);
    final sizeAddon = ComponentSizeAddon();
    final seen = <WidgetSize>[];

    Widget chain(CatalogTheme theme) => MaterialApp(
      home: Builder(
        builder: (context) => themeAddon.apply(
          context,
          Builder(
            builder: (context) => sizeAddon.apply(
              context,
              _SizeProbe(seen.add),
              WidgetSize.large,
            ),
          ),
          theme,
        ),
      ),
    );

    await tester.pumpWidget(chain(themes['default · Light']!));
    expect(seen.last, WidgetSize.large);

    await tester.pumpWidget(chain(themes['default · Dark']!));
    expect(seen.last, WidgetSize.large);
  });

  testWidgets('moving to another page keeps the component size', (
    tester,
  ) async {
    final reads = <String, WidgetSize>{};
    final catalog = [
      _probePage('Alpha', (size) => reads['Alpha'] = size),
      _probePage('Beta', (size) => reads['Beta'] = size),
    ];
    await openStory<_SizeProbe>(
      tester,
      '${CatalogSection.foundation.label}/Alpha/AlphaStory',
      toolbar: {
        'component-size': {'size': 'large'},
      },
      catalog: catalog,
    );
    expect(reads['Alpha'], WidgetSize.large);

    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BetaStory'));
    await tester.pumpAndSettle();

    expect(reads['Beta'], WidgetSize.large);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a default set on the application above the toolbar size '
      'reaches the story', (tester) async {
    final set = await loadDefaultThemeSet();
    Map<Type, WidgetStyle> defaults(StratumTheme theme) => {};
    Map<Type, Object> partDefaults(StratumTheme theme) => {};
    const systemStyle = SystemStyle(statusBarColor: Color(0xFF123456));
    StratumThemeApplication? seen;

    await tester.pumpWidget(
      _sized(
        (child) => StratumThemeApplication(
          themes: set,
          themeMode: ThemeMode.dark,
          highContrast: StratumHighContrastMode.on,
          componentDefaults: defaults,
          componentPartDefaults: partDefaults,
          systemStyle: systemStyle,
          child: child,
        ),
        WidgetSize.large,
        _ApplicationProbe((application) => seen = application),
      ),
    );

    expect(seen!.themeMode, ThemeMode.dark);
    expect(seen!.highContrast, StratumHighContrastMode.on);
    expect(seen!.componentDefaults, same(defaults));
    expect(seen!.componentPartDefaults, same(partDefaults));
    expect(seen!.systemStyle, systemStyle);
  });

  group('the toolbar size reaches', () {
    const cases = [
      (ThemeMode.light, StratumHighContrastMode.on, 'high-contrast light'),
      (ThemeMode.dark, StratumHighContrastMode.on, 'high-contrast dark'),
      (ThemeMode.dark, StratumHighContrastMode.off, 'dark'),
    ];
    for (final (mode, contrast, label) in cases) {
      testWidgets('the $label data', (tester) async {
        final set = await loadDefaultThemeSet();
        WidgetSize? read;

        await tester.pumpWidget(
          _sized(
            (child) => StratumThemeApplication(
              themes: set,
              themeMode: mode,
              highContrast: contrast,
              child: child,
            ),
            WidgetSize.large,
            _SizeProbe((size) => read = size),
          ),
        );

        expect(read, WidgetSize.large);
      });
    }
  });

  test('a theme set with no dark or high-contrast data stays without '
      'them', () async {
    final set = await loadDefaultThemeSet();

    final sized = withDefaultSize(
      StratumThemeSet(light: set.light),
      WidgetSize.large,
    );

    expect(
      sized.light.defaultWidgetSize.valueFor(WindowSize.mobile),
      WidgetSize.large,
    );
    expect(sized.dark, isNull);
    expect(sized.highContrastLight, isNull);
    expect(sized.highContrastDark, isNull);
  });

  testWidgets('an empty Playground size knob follows the toolbar size', (
    tester,
  ) async {
    await openStory<StratumBadge>(
      tester,
      '${_badge.fullPath}/${StoryNames.playground}',
      catalog: [_badge],
      toolbar: const {
        'component-size': {'size': 'huge'},
      },
    );

    _expectBadgesAt(tester, WidgetSize.huge, StoryNames.playground);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a size the knob picks wins over the toolbar size', (
    tester,
  ) async {
    await openStory<StratumBadge>(
      tester,
      '${_badge.fullPath}/${StoryNames.playground}',
      catalog: [_badge],
      knobs: const {'size': 'small'},
      toolbar: const {
        'component-size': {'size': 'huge'},
      },
    );

    final sizes = _resolvedSizes<StratumBadge>(tester, (badge) => badge.size);
    expect(sizes, isNotEmpty);
    expect(sizes, everyElement(WidgetSize.small));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a Variants cell that sets its size keeps it under any toolbar '
      'size, and a cell that sets none follows it', (tester) async {
    Future<List<String>> cellsUnder(String size) async {
      await openStory<StratumBadge>(
        tester,
        '${_badge.fullPath}/${StoryNames.variants}',
        catalog: [_badge],
        toolbar: {
          'component-size': {'size': size},
        },
      );
      return [
        for (final element in tester.elementList(find.byType(StratumBadge)))
          _cellLine(tester, element),
      ];
    }

    final underMedium = await cellsUnder('medium');
    final underExtraHuge = await cellsUnder('extraHuge');

    bool isSet(String line) => !line.contains('|unset|');
    expect(underMedium.where(isSet), isNotEmpty);
    expect(underExtraHuge.where(isSet), underMedium.where(isSet));
    final followers = underExtraHuge.where((line) => !isSet(line));
    expect(followers, isNotEmpty);
    expect(followers, everyElement(endsWith('|extraHuge')));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an Example story that pins no size draws at the toolbar '
      'size', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final page = StratumIndeterminateProgressBarComponent;
    final scenario = storyExamples(
      page.stories.singleWhere((story) => story.name == StoryNames.example),
    ).firstWhere((each) => each is! ExampleGalleryScenario);
    await openScenario<StratumIndeterminateProgressBar>(
      tester,
      '${page.fullPath}/${StoryNames.example}',
      scenario.name,
      catalog: [page],
      toolbar: const {
        'component-size': {'size': 'huge'},
      },
    );

    final sizes = _resolvedSizes<StratumIndeterminateProgressBar>(
      tester,
      (bar) => bar.size,
    );
    expect(sizes, isNotEmpty);
    expect(sizes, everyElement(WidgetSize.huge));
    await tester.pumpWidget(const SizedBox());
  });

  group('an empty size knob on a component with its own size default', () {
    _defineOwnDefaultTests<StratumLoadingMore>(
      'Loading more',
      WidgetSize.small,
    );
    _defineOwnDefaultTests<StratumSpinnerIndeterminate>(
      'Spinner indeterminate',
      WidgetSize.medium,
    );
  });
}

/// Tests that [page]'s Playground keeps its own size [own] under a larger
/// toolbar size, and draws a size the knob picks.
void _defineOwnDefaultTests<T extends StratumStatelessWidget>(
  String page,
  WidgetSize own,
) {
  Future<WidgetSize> resolvedWith(
    WidgetTester tester,
    Map<String, String> knobs,
  ) async {
    final component = _pages.singleWhere((c) => c.name == page);
    await openStory<T>(
      tester,
      '${component.fullPath}/${StoryNames.playground}',
      catalog: [component],
      knobs: knobs,
      toolbar: const {
        'component-size': {'size': 'huge'},
      },
    );
    final size = _resolvedSizes<T>(tester, (widget) => widget.size).first;
    await tester.pumpWidget(const SizedBox());
    return size;
  }

  testWidgets('$page keeps its own size under a larger toolbar size', (
    tester,
  ) async {
    expect(await resolvedWith(tester, const {}), own);
  });

  testWidgets('$page draws a size the knob picks', (tester) async {
    expect(
      await resolvedWith(tester, const {'size': 'large'}),
      WidgetSize.large,
    );
  });
}

/// The size each [T] on screen resolves to: its own `size`, else the default of
/// the theme above it.
List<WidgetSize> _resolvedSizes<T extends Widget>(
  WidgetTester tester,
  WidgetSize? Function(T widget) sizeOf,
) => [
  for (final element in tester.elementList(find.byType(T)))
    sizeOf(element.widget as T) ?? element.defaultWidgetSize(),
];

/// `caption|set size or unset|resolved size` of the Variants cell holding the
/// badge at [badge].
String _cellLine(WidgetTester tester, Element badge) {
  late Element cell;
  badge.visitAncestorElements((ancestor) {
    if (ancestor.widget is! ColumnLayout) return true;
    cell = ancestor;
    return false;
  });
  final caption =
      find
              .descendant(
                of: find.byElementPredicate(
                  (element) => identical(element, cell),
                ),
                matching: find.byType(Text),
              )
              .evaluate()
              .last
              .widget
          as Text;
  final set = (badge.widget as StratumBadge).size;
  final resolved = set ?? badge.defaultWidgetSize();
  return '${caption.data}|${set?.name ?? 'unset'}|${resolved.name}';
}
