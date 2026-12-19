import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show RenderAnimatedOpacity, RenderRepaintBoundary, RendererBinding;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/app_store_button/stratum_app_store_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_app_store.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/app_store_button/app_store_button.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/brand_artwork.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/generated/stratum_store_badges.g.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:vector_graphics/vector_graphics.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart'
    show sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

/// The badge widths at the medium height, 40 px, in the Figma set.
const _mediumWidths = <StratumAppStore, double>{
  StratumAppStore.googlePlay: 135,
  StratumAppStore.appStore: 120,
  StratumAppStore.macAppStore: 156,
  StratumAppStore.galaxyStore: 147,
  StratumAppStore.appGallery: 133,
};

const _storeLabels = <StratumAppStore, String>{
  StratumAppStore.googlePlay: 'Get it on Google Play',
  StratumAppStore.appStore: 'Download on the App Store',
  StratumAppStore.macAppStore: 'Download on the Mac App Store',
  StratumAppStore.galaxyStore: 'Available on Galaxy Store',
  StratumAppStore.appGallery: 'Explore it on AppGallery',
};

void _noop() {}

Finder get _subject => find.byType(StratumAppStoreButton);
Finder get _art => find.byType(BrandArtwork);

Widget _widget({
  StratumAppStore store = StratumAppStore.googlePlay,
  String? semanticLabel,
  StratumAppStoreBadgeStyle style = StratumAppStoreBadgeStyle.brand,
  WidgetSize? size,
  double? customHeight,
  bool disabled = false,
  ThemeMode? themeMode,
  bool inert = false,
  VoidCallback? onPressed,
  StratumAppStoreButtonMetrics? metrics,
}) => StratumAppStoreButton(
  store: store,
  semanticLabel: semanticLabel,
  style: style,
  size: size,
  customHeight: customHeight,
  disabled: disabled,
  themeMode: themeMode,
  onPressed: inert ? null : onPressed ?? _noop,
  metrics: metrics,
);

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// [child] read in [locale]'s built-in language.
Widget _localeHost(Locale locale, Widget child) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  ),
);

/// Runs [body] with [defaultTargetPlatform] overridden to [platform].
Future<void> _withTargetPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// A widget test run on a desktop platform, whose tap target of 24 px leaves
/// the drawn height as the layout height.
void _desktopTest(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(
  description,
  (tester) => _withTargetPlatform(TargetPlatform.macOS, () => body(tester)),
);

List<BrandArtworkLayer> _layers(WidgetTester tester) =>
    tester.widget<BrandArtwork>(_art).layers;

/// The rect of the artwork, the badge a person sees.
Rect _badge(WidgetTester tester) => tester.getRect(_art);

/// The color and width of the border the badge draws over its artwork.
Border? _border(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
  )) {
    if (box.decoration case BoxDecoration(:final Border border?)) {
      return border;
    }
  }
  return null;
}

/// The color of the hover or press overlay the tap surface lays over the
/// badge, or null while none paints.
Color? _overlay(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
  )) {
    if (box.position != DecorationPosition.foreground) continue;
    if (box.decoration case BoxDecoration(:final color?)) return color;
  }
  return null;
}

/// The red channel of the inner pixel of the badge farthest from [plate], so
/// the drawn words color reads whether it is darker or lighter than the plate.
///
/// Renders in [theme] on its page and retries, bounded, until the artwork
/// has decoded and drawn something over the plate.
Future<int> _wordsRed(
  WidgetTester tester,
  StratumAppStoreBadgeStyle style,
  StratumThemeData theme,
  int plate,
) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: _pageHost(
        _widget(style: style, store: StratumAppStore.appStore),
        theme: theme,
      ),
    ),
  );
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  for (var attempt = 0; attempt < 40; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    final badge = tester.getRect(_art);
    final origin = boundary.localToGlobal(Offset.zero);
    final image = (await tester.runAsync(boundary.toImage))!;
    final data = (await tester.runAsync(image.toByteData))!;
    final bytes = data.buffer.asUint8List();
    var farthest = plate;
    for (
      var y = (badge.top - origin.dy + 6).round();
      y < (badge.bottom - origin.dy - 6).round();
      y++
    ) {
      for (
        var x = (badge.left - origin.dx + 6).round();
        x < (badge.right - origin.dx - 6).round();
        x++
      ) {
        final red = bytes[(y * image.width + x) * 4];
        if ((red - plate).abs() > (farthest - plate).abs()) farthest = red;
      }
    }
    image.dispose();
    if (farthest != plate) return farthest;
  }
  return plate;
}

/// The last `drawDRRect` of the ring the badge's tap surface paints: its
/// paint color and its outer rect, or null before any ring paints.
({Color color, Rect bounds}) _ring(WidgetTester tester) {
  late Color color;
  late Rect bounds;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
        bounds = (arguments.first as RRect).outerRect;
      }
      return true;
    }),
  );
  return (color: color, bounds: bounds);
}

/// Every node of the semantics tree, parents first.
List<SemanticsNode> _semanticsNodes(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

Iterable<SemanticsNode> _linkNodes(WidgetTester tester) =>
    _semanticsNodes(tester)
        .where((node) => node.getSemanticsData().flagsCollection.isLink);

Iterable<SemanticsNode> _buttonNodes(WidgetTester tester) =>
    _semanticsNodes(tester)
        .where((node) => node.getSemanticsData().flagsCollection.isButton);

/// The product of every animated opacity of the subtree now.
double _fadeNow(WidgetTester tester) => tester.allRenderObjects
    .whereType<RenderAnimatedOpacity>()
    .toSet()
    .fold(1.0, (product, render) => product * render.opacity.value);

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_subject));
  return gesture;
}

/// The layers a badge of [store] and [style] draws, bottom first, each with
/// the theme token that tints it, or null for a layer that keeps its colors.
List<BrandArtworkLayer> _expectedLayers(
  StratumAppStore store,
  StratumAppStoreBadgeStyle style,
  StratumThemeData theme,
) {
  final color = theme.color;
  final brand = style == StratumAppStoreBadgeStyle.brand;
  final plateTint = brand
      ? color.background.defaults.normalInverse
      : color.background.control.input;
  final wordsTint = brand
      ? color.background.defaults.normal
      : color.icon.defaults.primary;
  final (plate, fixed, words) = switch ((store, brand)) {
    (StratumAppStore.googlePlay, true) => (
      StratumStoreBadges.googlePlayBrandPlate,
      StratumStoreBadges.googlePlayBrandFixed,
      StratumStoreBadges.googlePlayBrandPrimary,
    ),
    (StratumAppStore.googlePlay, false) => (
      StratumStoreBadges.googlePlayOutlinePlate,
      null,
      StratumStoreBadges.googlePlayOutlinePrimary,
    ),
    (StratumAppStore.appStore, true) => (
      StratumStoreBadges.appstoreBrandPlate,
      null,
      StratumStoreBadges.appstoreBrandPrimary,
    ),
    (StratumAppStore.appStore, false) => (
      StratumStoreBadges.appstoreOutlinePlate,
      null,
      StratumStoreBadges.appstoreOutlinePrimary,
    ),
    (StratumAppStore.macAppStore, true) => (
      StratumStoreBadges.macAppstoreBrandPlate,
      null,
      StratumStoreBadges.macAppstoreBrandPrimary,
    ),
    (StratumAppStore.macAppStore, false) => (
      StratumStoreBadges.macAppstoreOutlinePlate,
      null,
      StratumStoreBadges.macAppstoreOutlinePrimary,
    ),
    (StratumAppStore.galaxyStore, true) => (
      StratumStoreBadges.galaxyStoreBrandPlate,
      StratumStoreBadges.galaxyStoreBrandFixed,
      StratumStoreBadges.galaxyStoreBrandPrimary,
    ),
    (StratumAppStore.galaxyStore, false) => (
      StratumStoreBadges.galaxyStoreOutlinePlate,
      null,
      StratumStoreBadges.galaxyStoreOutlinePrimary,
    ),
    (StratumAppStore.appGallery, true) => (
      StratumStoreBadges.appgalleryBrandPlate,
      StratumStoreBadges.appgalleryBrandFixed,
      StratumStoreBadges.appgalleryBrandPrimary,
    ),
    (StratumAppStore.appGallery, false) => (
      StratumStoreBadges.appgalleryOutlinePlate,
      null,
      StratumStoreBadges.appgalleryOutlinePrimary,
    ),
  };
  return [
    (artwork: plate, tint: plateTint),
    if (fixed != null) (artwork: fixed, tint: null),
    (artwork: words, tint: wordsTint),
  ];
}

Matcher _layersLike(List<BrandArtworkLayer> expected) =>
    predicate<List<BrandArtworkLayer>>((actual) {
      if (actual.length != expected.length) return false;
      for (var i = 0; i < expected.length; i++) {
        if (actual[i].artwork != expected[i].artwork) return false;
        final tint = actual[i].tint;
        final want = expected[i].tint;
        if ((tint == null) != (want == null)) return false;
        if (tint != null && !isSameColorAs(want!).matches(tint, {})) {
          return false;
        }
      }
      return true;
    }, 'draws the artwork layers of the badge with their token tints');

double _contrast(Color a, Color b) {
  final high = math.max(a.computeLuminance(), b.computeLuminance());
  final low = math.min(a.computeLuminance(), b.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

void main() {
  group('StratumAppStoreButton accessibility gate', () {
    _desktopTest('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_widget()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    _desktopTest('keyboard and focus: Tab reaches the badge and a ring '
        'appears around its rect', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      final idle = _ring(tester).color;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final ring = _ring(tester);
      expect(ring.color, isNot(isSameColorAs(idle)));
      final badge = _badge(tester);
      expect(ring.bounds.width, greaterThan(badge.width));
      expect(ring.bounds.height, greaterThan(badge.height));
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      _desktopTest('reduced motion: with $source reduced motion a hover and '
          'a press leave the badge, its layers, and its overlay where they '
          'were, one frame later and settled', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: themedHost(_widget()),
          ),
        );
        final idle = _badge(tester);
        final box = tester.getRect(_subject);
        final layers = _layers(tester);
        final border = _border(tester);
        void expectUnchanged() {
          expect(_badge(tester), idle);
          expect(tester.getRect(_subject), box);
          expect(_layers(tester), _layersLike(layers));
          expect(_border(tester), border);
          expect(_fadeNow(tester), 1);
          expect(_overlay(tester), isNull);
        }

        final gesture = await _hover(tester);
        await tester.pump();
        expectUnchanged();
        await gesture.down(tester.getCenter(_subject));
        await tester.pump();
        expectUnchanged();
        await tester.pumpAndSettle();
        expectUnchanged();
        await gesture.up();
        await tester.pump();
        expectUnchanged();
      });
    }

    _desktopTest('text scale: twice the text size leaves the badge rect '
        'unchanged', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final idle = _badge(tester);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget()),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_badge(tester), idle);
    });

    testWidgets('target size: every target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    _desktopTest('screen reader: the node reads as one labeled link', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Get it on Google Play')),
        matchesSemantics(
          label: 'Get it on Google Play',
          isLink: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(_linkNodes(tester), hasLength(1));
      expect(_buttonNodes(tester), isEmpty);
      handle.dispose();
    });

    testWidgets('mouse cursor: a mouse on the badge shows the hand cursor, '
        'and none of its own when disabled', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final cursor = RendererBinding.instance.mouseTracker;
        await tester.pumpWidget(themedHost(withCursorSentinel(_widget())));
        await _hover(tester);
        await tester.pumpAndSettle();
        expect(cursor.debugDeviceActiveCursor(1), SystemMouseCursors.click);
        await tester.pumpWidget(
          themedHost(withCursorSentinel(_widget(inert: true))),
        );
        await tester.pump();
        expect(cursor.debugDeviceActiveCursor(1), sentinelCursor);
        await tester.pumpWidget(
          themedHost(
            withCursorSentinel(_widget(disabled: true, onPressed: _noop)),
          ),
        );
        await tester.pump();
        expect(cursor.debugDeviceActiveCursor(1), sentinelCursor);
      });
    });

    _desktopTest('contrast in every theme: text contrast passes and each '
        'badge word and mark reads at 3:1 on its plate in every bundled '
        'theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      final short = <String>[];
      for (final theme in themes) {
        final page = theme.color.background.defaults.normal;
        for (final style in StratumAppStoreBadgeStyle.values) {
          await tester.pumpWidget(
            _pageHost(_widget(style: style), theme: theme),
          );
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          final layers = _layers(tester);
          final plate = Color.alphaBlend(layers.first.tint!, page);
          final words = Color.alphaBlend(layers.last.tint!, plate);
          final ratio = _contrast(words, plate);
          if (ratio < 3) short.add('${style.name} $ratio');
        }
      }
      expect(short, isEmpty);
      handle.dispose();
    });

    _desktopTest('color-only meaning: each store shows its own artwork and '
        'a disabled badge reads disabled under high contrast', (tester) async {
      final handle = tester.ensureSemantics();
      final drawn = <List<String>>[];
      for (final store in StratumAppStore.values) {
        await tester.pumpWidget(_highContrastHost(_widget(store: store)));
        drawn.add([for (final layer in _layers(tester)) layer.artwork.name]);
      }
      expect({for (final names in drawn) names.first}, hasLength(5));
      await tester.pumpWidget(_highContrastHost(_widget(inert: true)));
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Get it on Google Play'))
            .getSemanticsData()
            .flagsCollection
            .isEnabled
            .name,
        'isFalse',
      );
      handle.dispose();
    });

    _desktopTest('pointer and drag: a single tap completes the action', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(themedHost(_widget(onPressed: () => presses++)));
      await tester.tap(_subject);
      expect(presses, 1);
    });

    _desktopTest('theme look: the token-bound layers follow the light, dark, '
        'and high-contrast themes', (tester) async {
      for (final style in StratumAppStoreBadgeStyle.values) {
        final drawn = <StratumThemeData, List<BrandArtworkLayer>>{};
        for (final theme in [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls) {
          await tester.pumpWidget(
            _pageHost(_widget(style: style), theme: theme),
          );
          await tester.pumpAndSettle();
          expect(
            _layers(tester),
            _layersLike(
              _expectedLayers(StratumAppStore.googlePlay, style, theme),
            ),
            reason: '${style.name} in ${theme.hashCode}',
          );
          drawn[theme] = _layers(tester);
        }
        final light = drawn[defaultThemeSet.light]!;
        final dark = drawn[defaultThemeSet.dark]!;
        expect(
          [
            for (var i = 0; i < light.length; i++)
              if (light[i].tint != null) light[i].tint,
          ],
          isNot([
            for (var i = 0; i < dark.length; i++)
              if (dark[i].tint != null) dark[i].tint,
          ]),
          reason: style.name,
        );
      }
    });

    _desktopTest('custom style: the metrics height shows and the artwork '
        'keeps the theme look', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(metrics: const StratumAppStoreButtonMetrics(height: 60)),
        ),
      );
      final badge = _badge(tester);
      expect(badge.height, 60);
      expect(badge.width, closeTo(135 * 60 / 40, 0.01));
      expect(
        _layers(tester),
        _layersLike(
          _expectedLayers(
            StratumAppStore.googlePlay,
            StratumAppStoreBadgeStyle.brand,
            fakeTheme,
          ),
        ),
      );
      await tester.pumpWidget(
        themedHost(
          _widget(
            customHeight: 50,
            metrics: const StratumAppStoreButtonMetrics(height: 60),
          ),
        ),
      );
      expect(_badge(tester).height, 50);
    });
  });

  group('StratumAppStoreButton looks', () {
    for (final store in StratumAppStore.values) {
      for (final style in StratumAppStoreBadgeStyle.values) {
        for (final size in [
          WidgetSize.medium,
          WidgetSize.large,
          WidgetSize.huge,
        ]) {
          _desktopTest('${store.name} ${style.name} at ${size.name} draws its '
              'artwork layers at the drawn height with the aspect kept', (
            tester,
          ) async {
            await tester.pumpWidget(
              themedHost(_widget(store: store, style: style, size: size)),
            );
            expect(
              _layers(tester),
              _layersLike(_expectedLayers(store, style, fakeTheme)),
            );
            final height = switch (size) {
              WidgetSize.medium => 40.0,
              WidgetSize.large => 48.0,
              _ => 56.0,
            };
            final badge = _badge(tester);
            expect(badge.height, height);
            expect(
              badge.width,
              closeTo(_mediumWidths[store]! * height / 40, 0.01),
            );
          });
        }
      }
    }

    _desktopTest('the badge draws the theme border over its artwork in '
        'every bundled theme', (tester) async {
      for (final theme in [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls) {
        for (final (style, color) in [
          (
            StratumAppStoreBadgeStyle.brand,
            theme.color.border.defaults.inverse,
          ),
          (
            StratumAppStoreBadgeStyle.outline,
            theme.color.icon.defaults.primary,
          ),
        ]) {
          await tester.pumpWidget(
            _pageHost(_widget(style: style), theme: theme),
          );
          await tester.pumpAndSettle();
          final border = _border(tester)!;
          expect(border.top.color, isSameColorAs(color), reason: style.name);
          expect(border.top.width, theme.border.md);
        }
      }
    });

    for (final (name, bundled) in [
      ('light', defaultThemeSet.light),
      ('dark', defaultThemeSet.dark),
    ]) {
      _desktopTest('the outline words draw the token color alone in the '
          '$name theme, with no opacity baked into the artwork', (
        tester,
      ) async {
        final theme = bundled;
        if (theme == null) fail('the $name theme is not bundled');
        final colors = theme.color;
        final plate = Color.alphaBlend(
          colors.background.control.input,
          colors.background.defaults.normal,
        );
        final words = Color.alphaBlend(colors.icon.defaults.primary, plate);
        final drawn = await _wordsRed(
          tester,
          StratumAppStoreBadgeStyle.outline,
          theme,
          (plate.r * 255).round(),
        );
        expect(drawn, closeTo((words.r * 255).round(), 4));
      });
    }

    _desktopTest('under right-to-left text the badge keeps its place and its '
        'artwork is not mirrored', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final ltr = _badge(tester);
      await tester.pumpWidget(
        themedHost(_widget(), textDirection: TextDirection.rtl),
      );
      expect(_badge(tester), ltr);
      for (final graphic in tester.widgetList<VectorGraphic>(
        find.byType(VectorGraphic),
      )) {
        expect(graphic.matchTextDirection, isFalse);
      }
      for (final transform in tester.widgetList<Transform>(
        find.descendant(of: _subject, matching: find.byType(Transform)),
      )) {
        expect(transform.transform.storage[0], greaterThan(0));
      }
    });

    for (final (name, host) in <(String, Widget Function(Widget))>[
      (
        'a 400 px tight width',
        (badge) => themedHost(SizedBox(width: 400, child: badge)),
      ),
      (
        'a column that stretches its children',
        (badge) => themedHost(
          SizedBox(
            width: 400,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [badge],
            ),
          ),
        ),
      ),
    ]) {
      _desktopTest('under $name the badge keeps its drawn size centered and '
          'so does its hit area', (tester) async {
        await tester.pumpWidget(host(_widget()));
        final badge = _badge(tester);
        expect(badge.size, const Size(135, 40));
        expect(badge.center.dx, closeTo(400, 0.5));
        final hit = tester.getSize(
          find.descendant(of: _subject, matching: find.byType(StratumInkWell)),
        );
        expect(hit.width, 135);
      });
    }
  });

  group('StratumAppStoreButton style', () {
    _desktopTest('the unset style draws the brand look', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      expect(
        _layers(tester),
        _layersLike(
          _expectedLayers(
            StratumAppStore.googlePlay,
            StratumAppStoreBadgeStyle.brand,
            fakeTheme,
          ),
        ),
      );
      expect(
        tester.widget<StratumAppStoreButton>(_subject).style,
        StratumAppStoreBadgeStyle.brand,
      );
    });
  });

  group('StratumAppStoreButton size', () {
    _desktopTest('medium draws 40 px, large 48 px, and huge 56 px tall', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(size: WidgetSize.medium)));
      expect(_badge(tester).height, 40);
      await tester.pumpWidget(themedHost(_widget(size: WidgetSize.large)));
      expect(_badge(tester).height, 48);
      await tester.pumpWidget(themedHost(_widget(size: WidgetSize.huge)));
      expect(_badge(tester).height, 56);
    });

    for (final (size, height) in const [
      (WidgetSize.extraTiny, 40.0),
      (WidgetSize.tiny, 40.0),
      (WidgetSize.small, 40.0),
      (WidgetSize.extraHuge, 56.0),
    ]) {
      _desktopTest('an undrawn ${size.name} size takes the nearest drawn '
          'step, ${height.toInt()} px', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        expect(_badge(tester).height, height);
      });
    }

    for (final drawn in [
      WidgetSize.medium,
      WidgetSize.large,
      WidgetSize.huge,
    ]) {
      _desktopTest('an unset size takes the theme default, ${drawn.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _widget(),
            theme: fakeTheme.copyWith(
              defaultWidgetSize: StratumByWindowSize.all(drawn),
            ),
          ),
        );
        expect(
          _badge(tester).height,
          StratumAppStoreButtonMetrics.of(drawn).height,
        );
      });
    }

    _desktopTest('a customHeight keeps the artwork aspect, so the width '
        'follows', (tester) async {
      for (final height in [24.0, 32.0, 52.0, 56.0, 80.0]) {
        await tester.pumpWidget(
          themedHost(
            _widget(store: StratumAppStore.macAppStore, customHeight: height),
          ),
        );
        final badge = _badge(tester);
        expect(badge.height, height);
        expect(badge.width, closeTo(156 * height / 40, 0.01));
      }
    });

    for (final (platform, minimum) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
      (TargetPlatform.macOS, 24.0),
    ]) {
      testWidgets('a customHeight under the drawn height keeps the hit area '
          'at the ${platform.name} minimum', (tester) async {
        await _withTargetPlatform(platform, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(store: StratumAppStore.appStore, customHeight: 20),
            ),
          );
          expect(_badge(tester).height, 20);
          final hit = tester.getSize(
            find.descendant(
              of: _subject,
              matching: find.byType(StratumInkWell),
            ),
          );
          expect(hit.height, greaterThanOrEqualTo(minimum));
          expect(hit.width, greaterThanOrEqualTo(minimum));
        });
      });
    }
  });

  group('StratumAppStoreButton disabled', () {
    for (final (input, inert) in [
      ('a null onPressed', true),
      ('disabled true with a callback', false),
    ]) {
      _desktopTest('$input draws at half opacity, runs nothing on a tap, '
          'Enter, or Space, and reads disabled', (tester) async {
        final handle = tester.ensureSemantics();
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(
            _widget(inert: inert, disabled: !inert, onPressed: () => presses++),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _fadeNow(tester),
          closeTo(
            StratumThemeApplication.of(tester.element(_subject))
                .opacity
                .disabled,
            0.001,
          ),
        );
        await tester.tap(_subject, warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(presses, 0);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Get it on Google Play')),
          matchesSemantics(
            label: 'Get it on Google Play',
            isLink: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        handle.dispose();
      });
    }

    _desktopTest('the same input on an enabled badge runs the callback, so '
        'the disabled check above can fail', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      await tester.pumpAndSettle();
      expect(_fadeNow(tester), 1);
      await tester.tap(_subject);
      expect(presses, 1);
    });

    for (final grayscale in [false, true]) {
      _desktopTest('a disabled badge is ${grayscale ? '' : 'not '}gray under '
          'a theme with disabledGrayscale $grayscale', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(inert: true),
            theme: fakeTheme.copyWith(disabledGrayscale: grayscale),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.allRenderObjects.whereType<RenderGrayLook>().first.gray,
          grayscale ? 1 : 0,
        );
      });
    }

    _desktopTest('an enabled badge keeps its brand colors under a gray '
        'disabled theme', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(),
          theme: fakeTheme.copyWith(disabledGrayscale: true),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.allRenderObjects.whereType<RenderGrayLook>().first.gray, 0);
    });
  });

  group('StratumAppStoreButton label', () {
    for (final store in StratumAppStore.values) {
      for (final locale in const [Locale('en'), Locale('th'), Locale('ja')]) {
        _desktopTest('${store.name} reads as one link named '
            '"${_storeLabels[store]}" under ${locale.languageCode}', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_localeHost(locale, _widget(store: store)));
          final links = _linkNodes(tester).toList();
          expect(links, hasLength(1));
          expect(links.single.label, _storeLabels[store]);
          handle.dispose();
        });
      }
    }

    _desktopTest('a semanticLabel replaces the built-in label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(semanticLabel: 'Our app on Google Play')),
      );
      final links = _linkNodes(tester).toList();
      expect(links, hasLength(1));
      expect(links.single.label, 'Our app on Google Play');
      expect(find.bySemanticsLabel('Get it on Google Play'), findsNothing);
      handle.dispose();
    });

    test('an empty semanticLabel asserts in debug builds', () {
      expect(
        () => StratumAppStoreButton(
          store: StratumAppStore.appStore,
          semanticLabel: '',
          onPressed: _noop,
        ),
        throwsAssertionNaming('StratumAppStoreButton.semanticLabel'),
      );
    });
  });

  group('StratumAppStoreButton activation', () {
    _desktopTest('Enter and Space each call onPressed once', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 2);
    });

    _desktopTest('a tap opens nothing itself: no route is pushed', (
      tester,
    ) async {
      var pushes = 0;
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          Navigator(
            observers: [_PushCounter(() => pushes++)],
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) =>
                  Center(child: _widget(onPressed: () => presses++)),
            ),
          ),
        ),
      );
      final initial = pushes;
      await tester.tap(_subject);
      await tester.pumpAndSettle();
      expect(presses, 1);
      expect(pushes, initial);
    });
  });
}

class _PushCounter extends NavigatorObserver {
  new(this._onPush);

  final VoidCallback _onPush;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _onPush();
}
