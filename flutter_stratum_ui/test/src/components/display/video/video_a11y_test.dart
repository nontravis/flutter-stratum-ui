import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/close_button_probe.dart';
import '../media/fake_picture.dart';

const _clip = 'Product tour';
const _kindAndName = 'Video, $_clip';
const _removeLabel = 'Remove video';
const _failedText = 'Video unavailable';
const _longLabel = 'This clip could not load';
const _readInFull = '$_kindAndName\n$_longLabel';
const _readFailed = '$_kindAndName\n$_failedText';

void _noop() {}

Finder get _subject => find.byType(StratumVideo);
Finder get _button => find.byType(StratumIconButton);

/// A Video with a remove action and a failed poster, so its text, its icon,
/// and its close button all show.
Widget _widget({
  ImageProvider? poster = const BrokenPicture(),
  String? label,
  bool showIcon = true,
  bool loading = false,
  StratumMediaLoadingLook loadingLook = StratumMediaLoadingLook.spinner,
  VoidCallback? onRemove = _noop,
  StratumMediaStyle? customStyle,
  ThemeMode? themeMode,
  Widget? child,
  double width = 200,
}) => SizedBox(
  width: width,
  child: StratumVideo(
    semanticLabel: _clip,
    poster: poster,
    label: label,
    showIcon: showIcon,
    loading: loading,
    loadingLook: loadingLook,
    onRemove: onRemove,
    customStyle: customStyle,
    themeMode: themeMode,
    child: child,
  ),
);

/// The ring color the close button paints: the last `drawDRRect` under its
/// focus border.
Color _ring(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _button, matching: find.byType(StratumFocusBorder)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// The surface color the box paints behind its poster.
Color _surface(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: _subject, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as StyleDecoration).color!;
}

bool _onCloseButton() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumIconButton>() !=
    null;

Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// The style an app passes to give the placeholder text and icon the
/// accessible primary colors of [theme] in place of the tertiary tokens.
StratumMediaStyle _accessibleStyle(StratumThemeData theme) => StratumMediaStyle(
  labelStyle: TextStyle(color: theme.color.text.defaults.primary),
  iconColor: theme.color.icon.defaults.primary,
);

void main() {
  tearDown(() {
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  group('StratumVideo accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      final theme = defaultThemeSet.light;
      await tester.pumpWidget(
        _pageHost(_widget(customStyle: _accessibleStyle(theme)), theme: theme),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(_failedText), findsOne);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches the close button first and '
        'changes its look, then the controls of the child', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget(child: const _Player())));
      final idle = _ring(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_onCloseButton(), isTrue);
      expect(_ring(tester), isNot(isSameColorAs(idle)));
      for (final control in ['Play', 'Pause']) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(FocusManager.instance.primaryFocus?.debugLabel, control);
      }
    });

    testWidgets('keyboard and focus: over a picture the focused close button '
        'shows two ring lines', (tester) async {
      // The least inset of the button, so its ring reaches the box's edge.
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final picture = await coloredPicture(tester, const Color(0xFFFF0000));
      for (final inset in [null, 0.0]) {
        await tester.pumpWidget(
          _keyboardHost(
            closeButtonPage(
              _widget(
                poster: picture,
                customStyle: StratumMediaStyle(closeInset: inset),
              ),
            ),
          ),
        );
        if (inset == null) await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        await expectTwoLineRing(tester, reason: 'inset $inset');
      }
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion one frame '
          'after the poster arrives ${reduced ? 'shows' : 'still fades'} it, '
          'the box keeps its size, and the spinner '
          '${reduced ? 'stops' : 'runs'}', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host(ImageProvider? poster) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: themedHost(_widget(poster: poster, onRemove: null)),
        );
        double posterOpacity() {
          final fades = find.ancestor(
            of: find.byType(RawImage),
            matching: find.byType(FadeTransition),
          );
          return fades.evaluate().isEmpty
              ? 1
              : tester.widget<FadeTransition>(fades.first).opacity.value;
        }

        await tester.pumpWidget(host(PendingPicture()));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.hasRunningAnimations, !reduced);

        await tester.pumpWidget(const SizedBox.shrink());
        final pending = PendingPicture();
        await tester.pumpWidget(host(pending));
        final before = tester.getRect(_subject);
        pending.arrive(await pictureOf(tester));
        await tester.pump();
        expect(tester.getRect(_subject), rectMoreOrLessEquals(before));
        expect(find.byType(RawImage), findsOne);
        expect(posterOpacity(), reduced ? 1 : 0);

        // A load that ends after a frame has passed: it never shows half
        // faded under reduced motion.
        await tester.pumpWidget(const SizedBox.shrink());
        final late = PendingPicture();
        await tester.pumpWidget(host(late));
        await tester.pump();
        late.arrive(await pictureOf(tester));
        await tester.pump();
        if (reduced && find.byType(RawImage).evaluate().isNotEmpty) {
          expect(posterOpacity(), 1);
        }
        await tester.pump();
        expect(find.byType(RawImage), findsOne);
        expect(posterOpacity(), reduced ? 1 : lessThan(1));
      });
    }

    testWidgets('text scale: twice the text size shows no overflow and the '
        'box keeps its size', (tester) async {
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(_widget(label: _longLabel)),
      );
      await tester.pumpWidget(host(1));
      await tester.pump(const Duration(milliseconds: 300));
      final size = tester.getSize(_subject);
      final labelAt1x = tester.getRect(find.text(_longLabel));
      await tester.pumpWidget(host(2));
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), size);
      final box = tester.getRect(_subject);
      final label = tester.getRect(find.text(_longLabel));
      expect(label.height, greaterThan(labelAt1x.height));
      expect(label.left, greaterThanOrEqualTo(box.left));
      expect(label.top, greaterThanOrEqualTo(box.top));
      expect(label.right, lessThanOrEqualTo(box.right));
      expect(label.bottom, lessThanOrEqualTo(box.bottom));
    });

    testWidgets('text scale: twice the text size hides the icon once the '
        'column would overflow the box', (tester) async {
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(_widget(label: _longLabel, width: 140)),
      );
      await tester.pumpWidget(host(1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(PhosphorIconsFill.filmStrip), findsOne);

      await tester.pumpWidget(host(2));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byIcon(PhosphorIconsFill.filmStrip), findsNothing);
      expect(find.text(_longLabel), findsOne);
    });

    testWidgets('text scale: a label taller than a small box clips at the box '
        'edge, the box keeps its size, and the node reads in full', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(_widget(label: _longLabel, width: 64)),
      );
      await tester.pumpWidget(host(1));
      await tester.pump(const Duration(milliseconds: 300));
      final size = tester.getSize(_subject);
      await tester.pumpWidget(host(2));
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), size);
      expect(
        tester.getRect(find.text(_longLabel)).height,
        greaterThan(size.height),
      );
      final clip = find
          .ancestor(of: find.text(_longLabel), matching: find.byType(ClipRRect))
          .first;
      expect(tester.widget<ClipRRect>(clip).clipBehavior, isNot(Clip.none));
      expect(tester.getRect(clip), tester.getRect(_subject));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_readInFull)).label,
        _readInFull,
      );
      handle.dispose();
    });

    testWidgets('target size: the close button target meets each platform '
        'size and takes a tap across all of it', (tester) async {
      final handle = tester.ensureSemantics();
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      for (final (platform, guideline) in [
        (TargetPlatform.android, androidTapTargetGuideline),
        (TargetPlatform.iOS, iOSTapTargetGuideline),
        (
          TargetPlatform.macOS,
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        var removals = 0;
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          themedHost(_widget(onRemove: () => removals++)),
        );

        await expectLater(tester, meetsGuideline(guideline));
        final box = tester.getRect(_subject);
        final area = tester.getRect(_button);
        expect(box.contains(area.topLeft), isTrue);
        expect(area.right, lessThanOrEqualTo(box.right));
        for (final corner in [
          area.topLeft + const Offset(1, 1),
          area.bottomRight - const Offset(1, 1),
        ]) {
          await tester.tapAt(corner);
        }
        expect(removals, 2, reason: platform.name);
      }
      handle.dispose();
    });

    testWidgets('screen reader: the kind then the name read as one image '
        'node, or as one group with a child, and the close button is a '
        'child button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pump(const Duration(milliseconds: 300));

      final image = tester.getSemantics(find.bySemanticsLabel(_readFailed));
      expect(image, matchesSemantics(label: _readFailed, isImage: true));
      final button = tester.getSemantics(find.bySemanticsLabel(_removeLabel));
      expect(
        button,
        matchesSemantics(
          label: _removeLabel,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(_ancestorsOf(button), contains(image));

      await tester.pumpWidget(themedHost(_widget(child: const _Player())));
      expect(find.semantics.byFlag(SemanticsFlag.isImage), findsNothing);
      final group = tester.getSemantics(find.bySemanticsLabel(_readFailed));
      expect(group, matchesSemantics(label: _readFailed));
      expect(
        _ancestorsOf(tester.getSemantics(find.bySemanticsLabel(_removeLabel))),
        contains(group),
      );
      expect(
        _ancestorsOf(tester.getSemantics(find.bySemanticsLabel('Play'))),
        contains(group),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a child whose own semantics merge upward '
        'stays its own node, and the group takes none of its role', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(
            child: Semantics(
              button: true,
              label: 'Play',
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final group = tester.getSemantics(find.bySemanticsLabel(_readFailed));
      expect(group, matchesSemantics(label: _readFailed));
      final play = tester.getSemantics(find.bySemanticsLabel('Play'));
      expect(play, matchesSemantics(label: 'Play', isButton: true));
      expect(_ancestorsOf(play), contains(group));
      handle.dispose();
    });

    for (final (name, build) in <(String, Widget Function())>[
      ('StratumVideo.semanticLabel', () => StratumVideo(semanticLabel: '')),
      (
        'StratumVideo.kindLabel',
        () => StratumVideo(semanticLabel: _clip, kindLabel: ''),
      ),
      (
        'StratumVideo.removeLabel',
        () => StratumVideo(semanticLabel: _clip, removeLabel: ''),
      ),
    ]) {
      test('an empty text prop asserts in debug builds: $name', () {
        expect(build, throwsAssertionNaming(name));
      });
    }

    testWidgets('screen reader: no remove name reads the built-in name, and '
        'the name reads after the kind word', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 200,
            child: StratumVideo(semanticLabel: _clip, onRemove: _noop),
          ),
        ),
      );

      expect(
        find.semantics.byFlag(SemanticsFlag.isImage).evaluate().single,
        matchesSemantics(label: _kindAndName, isImage: true),
      );
      expect(find.bySemanticsLabel(_removeLabel), findsOne);
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme with the style that replaces the tertiary tokens, and '
        'a forced mode draws the close button in that mode', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls.toList();
      expect(themes, hasLength(4));
      for (final theme in themes) {
        await tester.pumpWidget(
          _pageHost(
            _widget(customStyle: _accessibleStyle(theme)),
            theme: theme,
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(
          tester.widget<Text>(find.text(_failedText)).style?.color,
          isSameColorAs(theme.color.text.defaults.primary),
        );
        expect(
          tester.widget<Icon>(find.byIcon(PhosphorIconsFill.filmStrip)).color,
          isSameColorAs(theme.color.icon.defaults.primary),
        );
      }

      final dark = defaultThemeSet.dark!;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: _widget(themeMode: ThemeMode.dark)),
          ),
        ),
      );
      expectCloseButtonTone(tester, MediaTone.strong, dark);
      handle.dispose();
    });

    testWidgets('contrast in every theme: the close button glyph holds 4.5:1 '
        'over a white, a black, and a half white, half black picture in every '
        'bundled theme', (tester) async {
      const white = Color(0xFFFFFFFF);
      const black = Color(0xFF000000);
      final pictures = {
        'white': await coloredPicture(tester, white),
        'black': await coloredPicture(tester, black),
        // The colors meet under the middle of the button.
        'half white, half black': await coloredPicture(
          tester,
          white,
          right: black,
          split: 0.88,
        ),
      };
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls.toList();
      expect(themes, hasLength(4));
      for (final (index, theme) in themes.indexed) {
        for (final MapEntry(key: name, value: picture) in pictures.entries) {
          await tester.pumpWidget(
            themedHost(closeButtonPage(_widget(poster: picture)), theme: theme),
          );
          await settleCloseButton(tester);

          await expectReadableGlyph(tester, reason: '$name, theme $index');
        }
      }
    });

    testWidgets('color-only meaning: each state shows a non-color cue under '
        'high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(_failedText), findsOne);
      expect(find.byIcon(PhosphorIconsFill.filmStrip), findsOne);

      await tester.pumpWidget(_highContrastHost(_widget(showIcon: false)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(_failedText), findsOne);
      expect(find.byIcon(PhosphorIconsFill.filmStrip), findsNothing);

      await tester.pumpWidget(_highContrastHost(_widget(poster: null)));
      expect(find.byIcon(PhosphorIconsFill.filmStrip), findsOne);
      expect(find.byType(Text), findsNothing);

      await tester.pumpWidget(
        _highContrastHost(_widget(poster: PendingPicture())),
      );
      expect(find.byType(StratumSpinnerIndeterminate), findsOne);

      await tester.pumpWidget(
        _highContrastHost(
          _widget(
            poster: PendingPicture(),
            loadingLook: StratumMediaLoadingLook.skeleton,
          ),
        ),
      );
      expect(find.byType(SkeletonShape), findsOne);

      final shown = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(
        _highContrastHost(_widget(poster: shown, loading: true)),
      );
      expect(find.byType(ImageFiltered), findsOne);
    });

    testWidgets('pointer and drag: a tap, Enter, or Space on the close '
        'button removes the clip, and no drag is needed', (tester) async {
      var removals = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onRemove: () => removals++)),
      );

      await tester.tap(_button);
      expect(removals, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(removals, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(removals, 3);
    });

    testWidgets('theme look: the surface and the close button follow the '
        'theme with no custom style', (tester) async {
      Future<Color> surfaceIn(StratumThemeData theme) async {
        await tester.pumpWidget(_pageHost(_widget(), theme: theme));
        await tester.pumpAndSettle();
        expectCloseButtonTone(tester, MediaTone.strong, theme);
        return _surface(tester);
      }

      final light = defaultThemeSet.light;
      final highContrast = defaultThemeSet.highContrastLight!;
      expect(highContrast.opacity.mediaPlate, isNot(light.opacity.mediaPlate));
      final lightSurface = await surfaceIn(light);
      await surfaceIn(highContrast);
      final darkSurface = await surfaceIn(defaultThemeSet.dark!);
      expect(lightSurface, isNot(isSameColorAs(darkSurface)));
    });

    testWidgets('custom style: one field shows and the others keep the theme '
        'default', (tester) async {
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pump(const Duration(milliseconds: 300));
      final defaultIcon = tester
          .widget<Icon>(find.byIcon(PhosphorIconsFill.filmStrip))
          .color;
      final defaultSurface = _surface(tester);

      await tester.pumpWidget(
        themedHost(
          _widget(customStyle: const StratumMediaStyle(iconColor: red)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        tester.widget<Icon>(find.byIcon(PhosphorIconsFill.filmStrip)).color,
        isSameColorAs(red),
      );
      expect(_surface(tester), isSameColorAs(defaultSurface));
      expect(defaultIcon, isNot(isSameColorAs(red)));

      await tester.pumpWidget(
        themedHost(
          _widget(customStyle: const StratumMediaStyle(background: red)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(_surface(tester), isSameColorAs(red));
      expect(
        tester.widget<Icon>(find.byIcon(PhosphorIconsFill.filmStrip)).color,
        isSameColorAs(defaultIcon!),
      );
    });
  });
}

/// A stub player: two focusable buttons, play then pause.
class _Player extends StatefulWidget {
  const new();

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  final _play = FocusNode(debugLabel: 'Play');
  final _pause = FocusNode(debugLabel: 'Pause');

  @override
  void dispose() {
    _play.dispose();
    _pause.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Row(children: [_control('Play', _play), _control('Pause', _pause)]);

  Widget _control(String label, FocusNode node) => Semantics(
    button: true,
    label: label,
    focusable: true,
    onTap: () {},
    child: Focus(focusNode: node, child: const SizedBox(width: 40, height: 40)),
  );
}

/// The ancestors of [node], nearest first.
List<SemanticsNode> _ancestorsOf(SemanticsNode node) => [
  for (var up = node.parent; up != null; up = up.parent) up,
];
