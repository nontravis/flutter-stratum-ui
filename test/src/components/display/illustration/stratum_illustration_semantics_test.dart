import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_art_cache.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/remote/remote_fakes.dart';
import '../../../themes/theme_runtime_fakes.dart' show captureDebugPrint;
import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'No connection';
const _art = 'art.svg';

const _lightRoles = StratumIllustrationRoles(
  ink: Color(0xFF112233),
  accent: Color(0xFFD81B60),
  fill: Color(0xFFE3F2FD),
);

const _contrastRoles = StratumIllustrationRoles(
  ink: Color(0xFFFFFFFF),
  accent: Color(0xFFFFD54F),
  fill: Color(0xFF000000),
);

/// The least ratio the page background and the ink color may differ by.
const _minContrast = 3.0;

/// Art 64 wide and 48 tall: a black rect, the ink key, over the whole box.
const _svg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 48" '
    'width="64" height="48"><rect width="64" height="48" fill="#000000"/></svg>';

/// An asset bundle that serves [art] by key and nothing else.
class _ArtBundle extends RemoteFakeBundle {
  new(this.art);

  final Map<String, String> art;

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      art[key] ?? super.loadString(key, cache: cache);
}

/// The theme set whose four data each name [files]; the high-contrast sets
/// take their own roles, which parse on first use.
StratumThemeSet _themeSet(Map<String, StratumIllustrationFile> files) {
  StratumThemeData data({required bool dark, required bool highContrast}) =>
      defaultThemeSet
          .pick(dark: dark, highContrast: highContrast)
          .copyWith(
            illustrationFiles: files,
            illustrationRoles: highContrast ? _contrastRoles : _lightRoles,
          );
  return StratumThemeSet(
    light: data(dark: false, highContrast: false),
    dark: data(dark: true, highContrast: false),
    highContrastLight: data(dark: false, highContrast: true),
    highContrastDark: data(dark: true, highContrast: true),
  );
}

final StratumThemeSet _artTheme = _themeSet({
  'success': const StratumIllustrationFile.single(_art),
});

const ValueKey<String> _shot = ValueKey('shot');

/// [child] centered on the page background of [themes] under a bundle that
/// serves the art.
Widget _host(
  Widget child, {
  StratumThemeSet? themes,
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode contrast = StratumHighContrastMode.off,
  double textScale = 1,
}) => DefaultAssetBundle(
  bundle: _ArtBundle({_art: _svg}),
  child: MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 800),
      textScaler: TextScaler.linear(textScale),
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: StratumThemeApplication(
        themes: themes ?? _artTheme,
        themeMode: mode,
        highContrast: contrast,
        child: Center(
          child: RepaintBoundary(key: _shot, child: child),
        ),
      ),
    ),
  ),
);

/// Parses the art for [roles] into the cache, off the test's fake clock.
Future<void> _prepare(
  WidgetTester tester, {
  StratumIllustrationRoles? roles = _lightRoles,
}) async {
  await tester.runAsync(
    () => IllustrationArtCache.prepare(_ArtBundle({_art: _svg}), [
      (key: _art, roles: roles),
    ]),
  );
}

/// The rounds [_settle] waits before it reports a stalled parse.
const _settleRounds = 100;

/// Lets the parse the widget started settle, art or failure; fails when it
/// stalls.
Future<void> _settle(
  WidgetTester tester,
  String key, [
  StratumIllustrationRoles? roles,
]) async {
  for (var round = 0; !_settled(key, roles); round++) {
    if (round == _settleRounds) {
      fail('The parse of "$key" did not settle in $_settleRounds rounds.');
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(Duration.zero);
  }
  await tester.pump();
}

bool _settled(String key, StratumIllustrationRoles? roles) =>
    IllustrationArtCache.art(key, roles) != null ||
    IllustrationArtCache.failed(key, roles);

/// The paint of the art inside the illustration.
Finder get _artPaint => find.descendant(
  of: find.byType(StratumIllustration),
  matching: find.byType(CustomPaint),
);

/// The nodes a screen reader visits that read as an image or carry a label.
List<SemanticsNode> _announced(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    if (node.flagsCollection.isImage || node.label.isNotEmpty) node,
];

/// The pixel at the middle of the illustration's repaint boundary.
Future<List<int>> _centerPixel(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  final pixel = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = (await image.toByteData())!;
    final offset = ((image.height ~/ 2) * image.width + image.width ~/ 2) * 4;
    image.dispose();
    return data.buffer.asUint8List(offset, 4).toList();
  });
  return pixel!;
}

/// The WCAG contrast ratio of [ink] painted over [background], each as an
/// app shows it: [background] over a white window, [ink] over that.
double _contrast(Color ink, Color background) {
  final page = Color.alphaBlend(background, const Color(0xFFFFFFFF));
  final painted = Color.alphaBlend(ink, page);
  final lighter = painted.computeLuminance() > page.computeLuminance()
      ? painted
      : page;
  final darker = identical(lighter, page) ? painted : page;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

/// The reports [FlutterError.reportError] sent while [body] runs.
Future<List<FlutterErrorDetails>> _reporting(
  Future<void> Function() body,
) async {
  final reports = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = reports.add;
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return reports;
}

/// A Thai label long enough to wrap at twice the text size.
const _longThaiLabel =
    'กำลังบันทึกข้อมูลการตั้งค่าทั้งหมด'
    'ของบัญชีผู้ใช้งานอย่างปลอดภัยโปรดรอสักครู่';

void main() {
  setUp(() {
    useSyncParse();
    recordRemoteFontLoads();
    recordRemoteGoogleFonts();
  });
  tearDown(IllustrationArtCache.reset);

  Widget illustration({
    String? label,
    StratumIllustrationName name = StratumIllustrationName.success,
    double? width,
    double? height,
  }) => label == null
      ? StratumIllustration.decorative(name, width: width, height: height)
      : StratumIllustration(
          name,
          width: width,
          height: height,
          semanticLabel: label,
        );

  group('StratumIllustration accessibility gate', () {
    testWidgets('text scale: twice the text size shows no overflow and keeps '
        'the size', (tester) async {
      await _prepare(tester);
      await tester.pumpWidget(_host(illustration(label: _label), textScale: 2));

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StratumIllustration)),
        const Size(64, 48),
      );
    });

    testWidgets('text scale: a long Thai label keeps the size at twice the '
        'text size', (tester) async {
      final handle = tester.ensureSemantics();
      await _prepare(tester);
      await tester.pumpWidget(
        _host(illustration(label: _longThaiLabel), textScale: 2),
      );

      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(_longThaiLabel), findsOneWidget);
      expect(
        tester.getSize(find.byType(StratumIllustration)),
        const Size(64, 48),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a labeled illustration exposes an image node '
        'carrying the label', (tester) async {
      final handle = tester.ensureSemantics();
      await _prepare(tester);
      await tester.pumpWidget(_host(illustration(label: _label)));

      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(label: _label, isImage: true),
      );
      expect(_announced(tester), hasLength(1));
      handle.dispose();
    });

    testWidgets('screen reader: a decorative illustration has no semantics '
        'node', (tester) async {
      final handle = tester.ensureSemantics();
      await _prepare(tester);
      await tester.pumpWidget(_host(illustration()));

      expect(_artPaint, findsOneWidget);
      expect(_announced(tester), isEmpty);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.image == true,
        ),
        findsNothing,
      );
      handle.dispose();
    });

    testWidgets('screen reader: an illustration with an empty label stops a '
        'debug build', (tester) async {
      expect(
        () => StratumIllustration(
          StratumIllustrationName.success,
          semanticLabel: [''].single,
        ),
        throwsAssertionNaming('StratumIllustration.semanticLabel'),
      );
    });

    testWidgets('screen reader: a labeled illustration whose art is not '
        'parsed yet exposes the image node, before and after it draws', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _prepare(tester);
      await tester.pumpWidget(
        _host(
          illustration(label: _label),
          contrast: StratumHighContrastMode.on,
        ),
      );

      expect(IllustrationArtCache.art(_art, _contrastRoles), isNull);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(label: _label, isImage: true),
      );
      expect(_announced(tester), hasLength(1));

      await _settle(tester, _art, _contrastRoles);

      expect(_announced(tester), hasLength(1));
      handle.dispose();
    });

    testWidgets('screen reader: a decorative illustration whose art is not '
        'parsed yet adds no node', (tester) async {
      final handle = tester.ensureSemantics();
      await _prepare(tester);
      await tester.pumpWidget(
        _host(illustration(), contrast: StratumHighContrastMode.on),
      );

      expect(_announced(tester), isEmpty);

      await _settle(tester, _art, _contrastRoles);

      expect(_announced(tester), isEmpty);
      handle.dispose();
    });

    testWidgets('contrast in every theme: the ink color reaches the page '
        'background contrast in each bundled set', (tester) async {
      final ratios = <String, double>{};
      for (final (name, dark, highContrast) in [
        ('light', false, false),
        ('dark', true, false),
        ('high-contrast light', false, true),
        ('high-contrast dark', true, true),
      ]) {
        final data = defaultThemeSet.pick(
          dark: dark,
          highContrast: highContrast,
        );
        ratios[name] = _contrast(
          data.illustrationRoles.ink,
          data.color.background.defaults.normal,
        );
      }

      expect(ratios.values, everyElement(greaterThanOrEqualTo(_minContrast)));
    });

    testWidgets('theme look: the art paints in the ink color of the active '
        'set, which differs between the light and dark sets', (tester) async {
      final files = {'success': const StratumIllustrationFile.single(_art)};
      StratumThemeData data({required bool dark}) => defaultThemeSet
          .pick(dark: dark, highContrast: false)
          .copyWith(illustrationFiles: files);
      final themes = StratumThemeSet(
        light: data(dark: false),
        dark: data(dark: true),
      );
      final inks = [
        data(dark: false).illustrationRoles,
        data(dark: true).illustrationRoles,
      ];
      final pixels = <List<int>>[];
      for (final (mode, roles) in [
        (ThemeMode.light, inks[0]),
        (ThemeMode.dark, inks[1]),
      ]) {
        await _prepare(tester, roles: roles);
        await tester.pumpWidget(
          _host(illustration(), themes: themes, mode: mode),
        );
        pixels.add(await _centerPixel(tester));
      }

      expect(pixels[0], isNot(pixels[1]));
    });
  });

  group('StratumIllustration missing art', () {
    const missing = StratumIllustrationName('empty-cart');

    testWidgets('a missing name reports a debug error naming the key and '
        'paints a blank box sized by width and height that reads the label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final reports = await _reporting(
        () => tester.pumpWidget(
          _host(
            illustration(name: missing, label: _label, width: 120, height: 80),
          ),
        ),
      );

      expect(reports, hasLength(1));
      final message = reports.single.exceptionAsString();
      expect(message, contains('empty-cart'));
      expect(message, contains('illustrations.files'));
      expect(message, endsWith('it sets: success.'));
      expect(
        tester.getSize(find.byType(StratumIllustration)),
        const Size(120, 80),
      );
      expect(_artPaint, findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(label: _label, isImage: true),
      );
      expect(_announced(tester), hasLength(1));
      handle.dispose();
    });

    testWidgets('a decorative illustration with a missing name adds no node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _reporting(
        () => tester.pumpWidget(
          _host(illustration(name: missing, width: 120, height: 80)),
        ),
      );

      expect(_announced(tester), isEmpty);
      handle.dispose();
    });

    testWidgets('a missing name in a theme with no illustrations says so', (
      tester,
    ) async {
      final reports = await _reporting(
        () => tester.pumpWidget(
          _host(
            illustration(name: missing),
            themes: StratumThemeSet(light: defaultThemeSet.light),
          ),
        ),
      );

      expect(
        reports.single.exceptionAsString(),
        endsWith('it sets no illustration.'),
      );
    });

    testWidgets('a missing name reports once across rebuilds', (tester) async {
      final reports = await _reporting(() async {
        for (var pass = 0; pass < 3; pass++) {
          await tester.pumpWidget(
            _host(illustration(name: missing, width: 120)),
          );
        }
      });

      expect(reports, hasLength(1));
    });

    testWidgets('a missing name with no size paints a zero-size box', (
      tester,
    ) async {
      await _reporting(
        () => tester.pumpWidget(_host(illustration(name: missing))),
      );

      expect(tester.getSize(find.byType(StratumIllustration)), Size.zero);
    });

    testWidgets('a file that failed to parse takes the same empty box', (
      tester,
    ) async {
      captureDebugPrint();
      final handle = tester.ensureSemantics();
      final themes = _themeSet({
        'success': const StratumIllustrationFile.single('broken.svg'),
      });
      final reports = await _reporting(() async {
        await tester.pumpWidget(
          _host(
            illustration(label: _label, width: 120, height: 80),
            themes: themes,
          ),
        );
        await _settle(tester, 'broken.svg', _lightRoles);
      });

      expect(IllustrationArtCache.failed('broken.svg', _lightRoles), isTrue);
      expect(reports, hasLength(1));
      final message = reports.single.exceptionAsString();
      expect(message, contains('success'));
      expect(message, contains('broken.svg'));
      expect(
        tester.getSize(find.byType(StratumIllustration)),
        const Size(120, 80),
      );
      expect(_artPaint, findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(label: _label, isImage: true),
      );
      expect(_announced(tester), hasLength(1));
      handle.dispose();
    });
  });
}
