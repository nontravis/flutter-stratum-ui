import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/circle_avatar.stories.dart'
    as circle;
import 'package:stratum_ui_widgetbook/display/squared_avatar.stories.dart'
    as squared;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' show Component;

import '../support/catalog_theme.dart';
import '../support/open_story.dart';
import '../support/sections/display_pages.dart';
import '../support/semantics_probe.dart';

const _circlePage = 'Circle avatar';
const _squaredPage = 'Squared avatar';

const _sizes = [
  WidgetSize.tiny,
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
  WidgetSize.extraHuge,
];

/// Long enough for a failed picture to reach its avatar; the skeleton's
/// shimmer never settles, so no test waits for every frame to end.
const _settle = Duration(milliseconds: 500);

final _catalog = <Component>[
  circle.StratumCircleAvatarComponent,
  squared.StratumSquaredAvatarComponent,
];

Component _page(String name) => _catalog.singleWhere(
  (component) =>
      component.name == name && component.path == CatalogFolder.avatar,
);

/// The looks the avatars of one Variants story draw.
class _Looks {
  const _Looks({
    required this.styles,
    required this.colors,
    required this.sizes,
    required this.states,
    required this.hasDisabled,
  });

  final Set<StratumAvatarStyle> styles;
  final Set<StratumBadgeColor?> colors;
  final Set<WidgetSize?> sizes;
  final Set<FullWidgetState> states;
  final bool hasDisabled;
}

_Looks _circleLooks(WidgetTester tester) {
  final avatars = tester.widgetList<StratumCircleAvatar>(
    find.byType(StratumCircleAvatar),
  );
  return _Looks(
    styles: {for (final item in avatars) item.style},
    colors: {for (final item in avatars) item.badgeColor},
    sizes: {for (final item in avatars) item.size},
    states: {for (final item in avatars) item.state},
    hasDisabled: avatars.any((item) => item.disabled),
  );
}

_Looks _squaredLooks(WidgetTester tester) {
  final avatars = tester.widgetList<StratumSquaredAvatar>(
    find.byType(StratumSquaredAvatar),
  );
  return _Looks(
    styles: {for (final item in avatars) item.style},
    colors: {for (final item in avatars) item.badgeColor},
    sizes: {for (final item in avatars) item.size},
    states: {for (final item in avatars) item.state},
    hasDisabled: avatars.any((item) => item.disabled),
  );
}

Future<void> _pumpVariants(
  WidgetTester tester,
  Widget Function(BuildContext context) variants,
) async {
  final set = await loadDefaultThemeSet();
  await tester.pumpWidget(
    StratumThemeApplication(
      themes: set,
      themeMode: ThemeMode.light,
      child: Localizations(
        locale: const Locale('en'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(1200, 6000)),
            child: Builder(builder: variants),
          ),
        ),
      ),
    ),
  );
}

/// The tests both avatar pages share, each proving the page named
/// [pageName] draws its own avatar [T].
void _pageTests<T extends Widget>({
  required String pageName,
  required Widget Function(BuildContext context) variants,
  required _Looks Function(WidgetTester tester) looks,
  required List<String> highContrastLabels,
  required int exampleScenarioCount,
}) {
  final stories = _page(pageName).stories;
  final path = _page(pageName).fullPath;

  test('the Accessibility story holds the nine scenarios', () {
    final story = stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Example story holds $exampleScenarioCount scenarios of '
      'different app types', () {
    final story = stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(exampleScenarioCount));
    expect({
      for (final scenario in story.scenarios) scenario.name.split(' - ').first,
    }, hasLength(exampleScenarioCount));
  });

  testWidgets('each Accessibility scenario draws an avatar', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<T>(tester, _page(pageName), name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its '
      'cue', (tester) async {
    await openAccessibilityScenario<T>(
      tester,
      _page(pageName),
      StoryNames.highContrast,
    );

    for (final label in highContrastLabels) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Example scene draws its avatars with no '
      'error', (tester) async {
    final story = stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );
    for (final scenario in story.scenarios) {
      await openScenario<T>(
        tester,
        '$path/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      await tester.pump(_settle);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style, color, size, '
      'and state', (tester) async {
    await _pumpVariants(tester, variants);

    final drawn = looks(tester);
    expect(drawn.styles, containsAll(StratumAvatarStyle.values));
    expect(drawn.colors, containsAll(StratumBadgeColor.values));
    expect(drawn.sizes, containsAll(_sizes));
    expect(
      drawn.states,
      containsAll(const [FullWidgetState.hovered, FullWidgetState.pressed]),
    );
    expect(drawn.hasDisabled, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Playground without pressable draws an avatar with no '
      'press action', (tester) async {
    final handle = tester.ensureSemantics();
    await openStory<T>(
      tester,
      '$path/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(hasTapAction(tester, find.byType(T)), isFalse);
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground reports onPressed when the avatar is '
      'pressed', (tester) async {
    await openStory<T>(
      tester,
      '$path/${StoryNames.playground}',
      knobs: {'pressable': 'true'},
      catalog: _catalog,
    );

    await tester.tap(find.byType(T));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground with decorative and onPressed both set builds '
      'a pressable avatar the screen reader reads', (tester) async {
    await openStory<T>(
      tester,
      '$path/${StoryNames.playground}',
      knobs: {'decorative': 'true', 'pressable': 'true'},
      catalog: _catalog,
    );

    expect(tester.takeException(), isNull);
    expect(_isHidden(tester.widget<T>(find.byType(T))), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground state knob forces the hovered and '
      'pressed look', (tester) async {
    for (final state in [FullWidgetState.hovered, FullWidgetState.pressed]) {
      await openStory<T>(
        tester,
        '$path/${StoryNames.playground}',
        knobs: {'state': state.name, 'pressable': 'true'},
        catalog: _catalog,
      );

      expect(_stateOf(tester.widget<T>(find.byType(T))), state);
      await tester.pumpWidget(const SizedBox());
    }
  });
}

bool _isHidden(Widget avatar) => switch (avatar) {
  StratumCircleAvatar(:final contributesSemantics) => !contributesSemantics,
  StratumSquaredAvatar(:final contributesSemantics) => !contributesSemantics,
  _ => throw ArgumentError('Not an avatar: $avatar'),
};

FullWidgetState _stateOf(Widget avatar) => switch (avatar) {
  StratumCircleAvatar(:final state) => state,
  StratumSquaredAvatar(:final state) => state,
  _ => throw ArgumentError('Not an avatar: $avatar'),
};

void main() {
  test('the Circle avatar and Squared avatar pages sit in one Avatar folder '
      'inside Display', () {
    expect(CatalogFolder.avatar, startsWith(CatalogSection.display.label));
    expect(
      {
        for (final name in [_circlePage, _squaredPage]) _page(name).path,
      },
      {CatalogFolder.avatar},
    );
  });

  test('no page named Avatar sits directly under Display', () {
    expect(
      displayPages.where(
        (component) =>
            component.name == 'Avatar' &&
            component.path == CatalogSection.display.label,
      ),
      isEmpty,
    );
  });

  test('neither avatar Playground offers a shape knob', () {
    for (final name in [_circlePage, _squaredPage]) {
      final playground = _page(name).stories
          .singleWhere((story) => story.name == StoryNames.playground);

      expect(
        [for (final arg in playground.args.safeList) arg.name],
        isNot(contains('shape')),
        reason: name,
      );
    }
  });

  group('Circle avatar', () {
    _pageTests<StratumCircleAvatar>(
      pageName: _circlePage,
      variants: (context) => circle.$Variants.setup(
        context,
        const SizedBox.shrink(),
        circle.$Variants.args,
      ),
      looks: _circleLooks,
      highContrastLabels: const [
        'online · The status dot, and the word online a screen reader reads',
        '6 new messages · The digit 6 in the counter at the top corner',
      ],
      exampleScenarioCount: 3,
    );

    testWidgets('the social feed scene shows the initials of the picture that '
        'fails, and the payee scene draws its avatars as skeleton '
        'shapes', (tester) async {
      final path = '${_page(_circlePage).fullPath}/${StoryNames.example}';
      final avatars = find.byType(StratumCircleAvatar);

      await openScenario<StratumCircleAvatar>(
        tester,
        path,
        'Social feed - profile picture that fails to load',
        catalog: _catalog,
      );
      await tester.pump(_settle);
      expect(
        find.descendant(of: avatars, matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: avatars, matching: find.byType(RawImage)),
        findsNothing,
      );

      await openScenario<StratumCircleAvatar>(
        tester,
        path,
        'Banking - payee list while it loads',
        catalog: _catalog,
      );
      await tester.pump(_settle);
      expect(avatars, findsNWidgets(3));
      expect(
        find.descendant(of: avatars, matching: find.byType(Text)),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the Playground draws the circle avatar alone', (tester) async {
      await openStory<StratumCircleAvatar>(
        tester,
        '${_page(_circlePage).fullPath}/${StoryNames.playground}',
        catalog: _catalog,
      );

      expect(find.byType(StratumSquaredAvatar), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('Squared avatar', () {
    _pageTests<StratumSquaredAvatar>(
      pageName: _squaredPage,
      variants: (context) => squared.$Variants.setup(
        context,
        const SizedBox.shrink(),
        squared.$Variants.args,
      ),
      looks: _squaredLooks,
      highContrastLabels: const [
        'online · The status dot, and the word online a screen reader reads',
        '6 new messages · The digit 6 in the counter at the top corner',
      ],
      exampleScenarioCount: 3,
    );

    testWidgets('the delivery scene shows the initials of the logo that fails '
        'and of the shop with no logo', (tester) async {
      final avatars = find.byType(StratumSquaredAvatar);

      await openScenario<StratumSquaredAvatar>(
        tester,
        '${_page(_squaredPage).fullPath}/${StoryNames.example}',
        'Food delivery - shop logo that fails to load',
        catalog: _catalog,
      );
      await tester.pump(_settle);

      expect(avatars, findsNWidgets(2));
      expect(
        find.descendant(of: avatars, matching: find.byType(Text)),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: avatars, matching: find.byType(RawImage)),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the Playground draws the squared avatar alone', (
      tester,
    ) async {
      await openStory<StratumSquaredAvatar>(
        tester,
        '${_page(_squaredPage).fullPath}/${StoryNames.playground}',
        catalog: _catalog,
      );

      expect(find.byType(StratumCircleAvatar), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
