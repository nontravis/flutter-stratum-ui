import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_icon.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:skeletonizer/skeletonizer.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _tile = Size(32, 40);
const _label = 'PDF file';

Finder get _subject => find.byType(StratumFileIcon);

/// The page shape that clips the mark of the icon.
Finder get _pageClip =>
    find.descendant(of: _subject, matching: find.byType(ClipPath)).first;

/// Expects [clip] to be a page whose top-right corner is cut off.
void _expectCutCorner(WidgetTester tester, Finder clip, {String? reason}) {
  final size = tester.getSize(clip.first);
  final path = tester.widget<ClipPath>(clip.first).clipper!.getClip(size);
  expect(path.contains(size.center(Offset.zero)), isTrue, reason: reason);
  expect(path.contains(const Offset(2, 2)), isTrue, reason: reason);
  expect(path.contains(Offset(2, size.height - 2)), isTrue, reason: reason);
  expect(path.contains(Offset(size.width - 1.5, 1.5)), isFalse, reason: reason);
}

Widget _icon(
  String file, {
  StratumFileStyle style = StratumFileStyle.outline,
  bool loading = false,
  String? semanticsLabel,
  WidgetStyle? customStyle,
}) => StratumFileIcon(
  file: file,
  style: style,
  loading: loading,
  semanticsLabel: semanticsLabel,
  customStyle: customStyle,
);

/// [child] on the page background of [theme], else [fakeTheme], so contrast
/// reads real colors.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] on the page background of the default theme that [mode] and
/// [highContrast] pick.
Widget _modeHost(
  Widget child, {
  required ThemeMode mode,
  required StratumHighContrastMode highContrast,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  highContrast: highContrast,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Builder(
      builder: (context) => ColoredBox(
        color: StratumTheme.of(context).color.background.defaults.normal,
        child: Center(child: child),
      ),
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

/// How many semantics nodes the tree holds under the test host.
int _semanticsNodeCount(WidgetTester tester) {
  var count = 0;
  void visit(SemanticsNode node) {
    count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  final root = owner.rootSemanticsNode;
  if (root != null) visit(root);
  return count;
}

/// The page clip drawn beside [label] in its mark.
Finder _pageClipOf(Finder label) => find.descendant(
  of: find.ancestor(of: label, matching: find.byType(Stack)).first,
  matching: find.byType(ClipPath),
);

/// The fill of the page drawn beside [label] in its mark.
Color? _tileFill(WidgetTester tester, Finder label) {
  final decorations = tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: _pageClipOf(label),
          matching: find.byType(DecoratedBox),
        ),
      )
      .map((box) => box.decoration)
      .whereType<StyleDecoration>();
  return decorations.first.color;
}

/// The fill of the chip behind [label], the nearest box around it.
Color _chipFill(WidgetTester tester, Finder label) {
  final chip = tester.widget<DecoratedBox>(
    find.ancestor(of: label, matching: find.byType(DecoratedBox)).first,
  );
  return (chip.decoration as StyleDecoration).color!;
}

/// Whether [label] paints over the page instead of under its clip.
bool _labelUnclipped(WidgetTester tester, Finder label) =>
    find
        .ancestor(of: label, matching: find.byType(ClipPath))
        .evaluate()
        .isEmpty &&
    _pageClipOf(label).evaluate().isNotEmpty;

const _wideFormats = [
  'webp',
  'heic',
  'json',
  'docx',
  'xlsx',
  'pptx',
  'aiff',
  'tiff',
  'html',
];

void main() {
  group('StratumFileIcon', () {
    testWidgets('bare extension draws its mark', (tester) async {
      for (final file in ['pdf', 'PDF', 'Q3 report.pdf', 'archive.v2.PDF']) {
        await tester.pumpWidget(themedHost(_icon(file)));
        expect(find.text('PDF'), findsOneWidget, reason: file);
        expect(find.byType(Icon), findsNothing, reason: file);
      }
    });

    testWidgets('bare extension with a hidden mark draws its mark', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_icon('p\u202Edf')));
      expect(find.text('PDF'), findsOneWidget);
    });

    testWidgets('name with no known extension draws a blank page', (
      tester,
    ) async {
      for (final file in ['', 'notes', 'notes.', 'notes.xyz', 'xyz']) {
        await tester.pumpWidget(themedHost(_icon(file)));
        expect(find.byType(Icon), findsNothing, reason: file);
        expect(find.byType(Text), findsNothing, reason: file);
        expect(_pageClip, findsOneWidget, reason: file);
        expect(tester.getSize(_subject), _tile, reason: file);
        expect(tester.takeException(), isNull, reason: file);
      }
    });

    testWidgets('mark is a portrait page with its top-right corner cut off', (
      tester,
    ) async {
      for (final style in [StratumFileStyle.outline, StratumFileStyle.shaded]) {
        await tester.pumpWidget(themedHost(_icon('pdf', style: style)));
        expect(tester.getSize(_subject).height, _tile.height, reason: '$style');
        expect(
          tester.getSize(_subject).width,
          greaterThanOrEqualTo(_tile.width),
        );
        _expectCutCorner(tester, _pageClip, reason: '$style');
      }
    });

    testWidgets('outline label sits low and centered on the page', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_icon('pdf')));
      final page = tester.getRect(_subject);
      final label = tester.getCenter(find.text('PDF'));
      expect(label.dy, greaterThan(page.center.dy + page.height / 8));
      expect(label.dx, closeTo(page.center.dx, 0.5));
    });

    testWidgets('a format label is never clipped by the page, in any style', (
      tester,
    ) async {
      for (final style in [StratumFileStyle.outline, StratumFileStyle.shaded]) {
        for (final extension in _wideFormats) {
          await tester.pumpWidget(themedHost(_icon(extension, style: style)));
          expect(
            _labelUnclipped(tester, find.text(extension.toUpperCase())),
            isTrue,
            reason: '$style $extension',
          );
        }
      }
    });

    testWidgets('shaded label pill overlaps the lower-left of the page', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_icon('pdf', style: StratumFileStyle.shaded)),
      );
      final page = tester.getRect(_subject);
      final pill = tester.getRect(
        find
            .ancestor(of: find.text('PDF'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect(pill.left, closeTo(page.left - 4, 0.5));
      expect(pill.bottom, lessThan(page.bottom));
      expect(pill.center.dy, greaterThan(page.center.dy));
      expect(pill.height, 16);
      expect(tester.takeException(), isNull);
    });

    testWidgets('right to left: the pill overlaps the lower-right', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Directionality(
            textDirection: TextDirection.rtl,
            child: _icon('pdf', style: StratumFileStyle.shaded),
          ),
        ),
      );
      final page = tester.getRect(_subject);
      final pill = tester.getRect(
        find
            .ancestor(of: find.text('PDF'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect(pill.right, closeTo(page.right + 4, 0.5));
    });

    testWidgets('the label is a sibling of the page clip, not under it', (
      tester,
    ) async {
      for (final style in [StratumFileStyle.outline, StratumFileStyle.shaded]) {
        await tester.pumpWidget(themedHost(_icon('webp', style: style)));
        final label = find.text('WEBP');
        expect(
          find.ancestor(of: label, matching: find.byType(ClipPath)),
          findsNothing,
          reason: '$style',
        );
        expect(_pageClipOf(label), findsOneWidget, reason: '$style');
      }
    });

    testWidgets('each style draws its own tile', (tester) async {
      await tester.pumpWidget(themedHost(_icon('pdf')));
      final outline = _tileFill(tester, find.text('PDF'));
      await tester.pumpWidget(
        themedHost(_icon('pdf', style: StratumFileStyle.shaded)),
      );
      // The shaded label sits on a chip, one box inside the tile.
      final shaded = _tileFill(tester, find.text('PDF'));

      expect(outline, fakeTheme.transparent.white.p100);
      expect(shaded, fakeTheme.color.background.muted.negative);
      final size = tester.getSize(_subject);
      expect(size.height, _tile.height);
      expect(size.width, inInclusiveRange(_tile.width, 100));
    });

    test('accent style is refused', () {
      expect(
        () => StratumFileIcon(file: 'pdf', style: StratumFileStyle.accent),
        throwsAssertionError,
      );
    });

    testWidgets('loading icon draws the skeleton variant', (tester) async {
      await tester.pumpWidget(themedHost(_icon('pdf', loading: true)));

      expect(find.byType(StratumSquareSkeleton), findsOneWidget);
      expect(find.text('PDF'), findsNothing);
      expect(tester.getSize(_subject), _tile);
      _expectCutCorner(
        tester,
        find.ancestor(
          of: find.byType(StratumSquareSkeleton),
          matching: find.byType(ClipPath),
        ),
      );
    });
  });

  group('StratumFileIcon accessibility gate', () {
    testWidgets('screen reader: the icon alone adds no node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_icon('pdf')));
      final withIcon = _semanticsNodeCount(tester);
      await tester.pumpWidget(themedHost(const SizedBox.shrink()));
      final withoutIcon = _semanticsNodeCount(tester);

      expect(withIcon, withoutIcon);
      expect(find.bySemanticsLabel('PDF'), findsNothing);
      handle.dispose();
    });

    testWidgets("screen reader: the icon reads the caller's label as an "
        'image', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_icon('pdf', semanticsLabel: _label)));

      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(label: _label, isImage: true),
      );
      expect(find.bySemanticsLabel('PDF'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: the loading icon adds no node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_icon('pdf', loading: true, semanticsLabel: _label)),
      );
      final loading = _semanticsNodeCount(tester);
      await tester.pumpWidget(themedHost(const SizedBox.shrink()));

      expect(loading, _semanticsNodeCount(tester));
      handle.dispose();
    });

    testWidgets('screen reader: an empty or blank label is refused', (
      tester,
    ) async {
      for (final label in ['', ' ', ' \t\n']) {
        for (final loading in [false, true]) {
          await tester.pumpWidget(
            themedHost(_icon('pdf', semanticsLabel: label, loading: loading)),
          );
          expect(
            tester.takeException(),
            isAssertionError,
            reason: '"$label" loading: $loading',
          );
        }
      }
    });

    testWidgets('contrast and labels: a labeled icon adds no unlabeled tap '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_icon('pdf', semanticsLabel: _label)));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    final themes = <String, (ThemeMode, StratumHighContrastMode)>{
      'light': (ThemeMode.light, StratumHighContrastMode.off),
      'dark': (ThemeMode.dark, StratumHighContrastMode.off),
      'high contrast light': (ThemeMode.light, StratumHighContrastMode.on),
      'high contrast dark': (ThemeMode.dark, StratumHighContrastMode.on),
    };
    for (final MapEntry(:key, value: (mode, highContrast)) in themes.entries) {
      for (final style in [StratumFileStyle.outline, StratumFileStyle.shaded]) {
        testWidgets('contrast in every theme: the ${style.name} label text '
            'contrast passes in the $key theme', (tester) async {
          for (final file in [
            'a.pdf',
            'a.jpg',
            'a.avi',
            'a.mp3',
            'a.txt',
            'a.xlsx',
            'a.html',
          ]) {
            await tester.pumpWidget(
              _modeHost(
                _icon(file, style: style, semanticsLabel: _label),
                mode: mode,
                highContrast: highContrast,
              ),
            );
            final label = find.text(file.split('.').last.toUpperCase());
            final ground = style == StratumFileStyle.shaded
                ? _chipFill(tester, label)
                : _tileFill(tester, label)!;
            final ink = tester.widget<Text>(label).style!.color!;
            expect(
              contrastRatio(Color.alphaBlend(ink, ground), ground),
              greaterThanOrEqualTo(
                MinimumTextContrastGuideline.kMinimumRatioNormalText,
              ),
              reason: file,
            );
          }
        });
      }
    }

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets(
        'reduced motion: with $source reduced motion the loading shimmer '
        '${reduced ? 'stops' : 'runs'}',
        (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                disableAnimations: app,
                reduceMotion: platform,
              ),
              child: themedHost(_icon('pdf', loading: true)),
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));

          expect(tester.hasRunningAnimations, !reduced);
          if (reduced) {
            final effect = Skeletonizer.of(
              tester.element(find.byType(BoneRenderObjectWidget)),
            ).config.effect;
            expect(effect, isA<SolidColorEffect>());
          }
        },
      );
    }

    testWidgets('text scale: twice the text size keeps the tile height and '
        'shows no overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_icon('pdf')),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, _tile.height);
    });

    testWidgets('color-only meaning: formats of one hue differ by their label '
        'under high contrast', (tester) async {
      for (final file in ['jpg', 'png']) {
        await tester.pumpWidget(_highContrastHost(_icon(file)));
        expect(find.text(file.toUpperCase()), findsOneWidget);
      }
      await tester.pumpWidget(_highContrastHost(_icon('notes')));
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('theme look: the shaded tile follows the theme, and the '
        'outline tile is white in both', (tester) async {
      Future<Color?> fillIn(ThemeMode mode, StratumFileStyle style) async {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(child: _icon('pdf', style: style)),
            ),
          ),
        );
        return _tileFill(tester, find.text('PDF'));
      }

      final light = defaultThemeSet.light;
      final dark = defaultThemeSet.dark!;
      const shaded = StratumFileStyle.shaded;
      const outline = StratumFileStyle.outline;
      expect(
        await fillIn(ThemeMode.light, shaded),
        light.color.background.muted.negative,
      );
      expect(
        await fillIn(ThemeMode.dark, shaded),
        dark.color.background.muted.negative,
      );
      final white = light.transparent.white.p100;
      expect(await fillIn(ThemeMode.light, outline), white);
      expect(await fillIn(ThemeMode.dark, outline), white);
    });

    testWidgets('custom style: a passed field shows and the rest keep the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(
        themedHost(
          _icon('pdf', customStyle: const WidgetStyle(backgroundColor: custom)),
        ),
      );

      expect(_tileFill(tester, find.text('PDF')), custom);
      expect(tester.getSize(_subject).height, _tile.height);
    });

    testWidgets('custom style: a passed width reaches the loaded icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_icon('pdf', customStyle: const WidgetStyle(width: 64))),
      );

      expect(tester.getSize(_subject), const Size(64, 40));
    });

    testWidgets('tile width: a loose parent gives the tile 32 for any label, '
        'which paints past it instead of widening it', (tester) async {
      Widget loose(String file, {WidgetStyle? customStyle}) => themedHost(
        Align(
          alignment: Alignment.topLeft,
          child: _icon(file, customStyle: customStyle),
        ),
      );
      await tester.pumpWidget(
        loose(
          'notes',
          customStyle: const WidgetStyle(padding: EdgeInsets.zero),
        ),
      );
      expect(tester.getSize(_subject).width, 32);

      await tester.pumpWidget(loose('xlsx'));
      expect(tester.getSize(_subject).width, 32);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tile width: a tight parent sets the tile width and the label '
        'stays centered', (tester) async {
      await tester.pumpWidget(
        themedHost(SizedBox(width: 100, child: _icon('pdf'))),
      );

      expect(tester.getSize(_subject).width, 100);
      expect(
        tester.getCenter(find.text('PDF')).dx,
        tester.getCenter(_subject).dx,
      );
    });

    testWidgets('custom style: a passed field reaches the loading shape', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _icon(
            'pdf',
            loading: true,
            customStyle: const WidgetStyle(width: 64),
          ),
        ),
      );

      expect(tester.getSize(_subject), const Size(64, 40));
    });
  });
}
