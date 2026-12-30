import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_host_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_page_shape.dart';
import 'package:flutter_stratum_ui/src/components/display/file/middle_ellipsis_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart'
    show enabledTapCursor, sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

/// The glyph each kind shows on the large tile when its file name has no
/// mark of its own.
const _kindGlyphs = <StratumFileKind, IconData>{
  StratumFileKind.bitmap: PhosphorIconsRegular.imageSquare,
  StratumFileKind.vector: PhosphorIconsRegular.bezierCurve,
  StratumFileKind.video: PhosphorIconsRegular.filmStrip,
  StratumFileKind.docs: PhosphorIconsRegular.textAlignLeft,
  StratumFileKind.spreadsheet: PhosphorIconsRegular.table,
  StratumFileKind.music: PhosphorIconsRegular.musicNotes,
  StratumFileKind.code: PhosphorIconsRegular.code,
  StratumFileKind.other: PhosphorIconsRegular.gear,
};

/// The glyph each kind shows bare, at the small size.
const _smallKindGlyphs = <StratumFileKind, IconData>{
  StratumFileKind.bitmap: PhosphorIconsRegular.fileImage,
  StratumFileKind.vector: PhosphorIconsRegular.fileSvg,
  StratumFileKind.video: PhosphorIconsRegular.fileVideo,
  StratumFileKind.docs: PhosphorIconsRegular.fileText,
  StratumFileKind.spreadsheet: PhosphorIconsRegular.fileCsv,
  StratumFileKind.music: PhosphorIconsRegular.fileAudio,
  StratumFileKind.code: PhosphorIconsRegular.fileCode,
  StratumFileKind.other: PhosphorIconsRegular.file,
};

Finder get _anyIcon => find.byType(Icon);

Future<void> _pump(WidgetTester tester, StratumFile file) =>
    tester.pumpWidget(themedHost(file));

void main() {
  testWidgets('mark follows the extension, else the kind', (tester) async {
    await _pump(
      tester,
      const StratumFile(name: 'Scan.PDF', kind: StratumFileKind.music),
    );
    expect(find.text('PDF'), findsOneWidget);
    expect(_anyIcon, findsNothing);

    for (final name in ['notes', 'notes.', 'notes.xyz', '']) {
      await _pump(tester, StratumFile(name: name, kind: StratumFileKind.music));
      expect(
        find.byIcon(PhosphorIconsRegular.musicNotes),
        findsOneWidget,
        reason: name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }

    await _pump(tester, const StratumFile(name: 'notes.xyz'));
    expect(find.byIcon(PhosphorIconsRegular.file), findsOneWidget);
  });

  testWidgets('each kind shows its own glyph', (tester) async {
    for (final entry in _kindGlyphs.entries) {
      await _pump(tester, StratumFile(name: 'data', kind: entry.key));
      expect(find.byIcon(entry.value), findsOneWidget, reason: '${entry.key}');
    }
  });

  testWidgets('each kind shows its own bare glyph at the small size', (
    tester,
  ) async {
    for (final entry in _smallKindGlyphs.entries) {
      await _pump(
        tester,
        StratumFile(name: 'data', kind: entry.key, size: WidgetSize.small),
      );
      expect(find.byIcon(entry.value), findsOneWidget, reason: '${entry.key}');
    }
  });

  testWidgets('the name shows beside the mark', (tester) async {
    await _pump(tester, const StratumFile(name: 'budget.xlsx'));
    expect(find.text('budget.xlsx'), findsOneWidget);
    expect(find.text('XLSX'), findsOneWidget);
  });

  testWidgets('shortened name reads in full', (tester) async {
    const name = 'quarterly-budget-report-final-version-2026.xlsx';
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themedHost(const SizedBox(width: 200, child: StratumFile(name: name))),
    );

    expect(find.text(name), findsNothing);
    expect(find.bySemanticsLabel('$name, spreadsheet'), findsOneWidget);
    expect(find.textContaining('…'), findsOneWidget);
    expect(find.textContaining('.xlsx'), findsWidgets);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('long name stays on one line at twice the text size', (
    tester,
  ) async {
    const name = 'budget-report-2026.xlsx';
    Future<Size> sizeAt(double scale) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themedHost(
            const SizedBox(width: 400, child: StratumFile(name: name)),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      return tester.getSize(find.byType(StratumFile));
    }

    await sizeAt(1);
    expect(find.text(name), findsOneWidget);
    expect(find.textContaining('…'), findsNothing);

    final scaled = await sizeAt(2);
    expect(find.textContaining('…'), findsOneWidget);
    expect(scaled.width, lessThanOrEqualTo(400));
    expect(scaled.height, lessThan(80));
  });

  _semanticsTests();
  _cleanNameTests();
  _detailsTests();
  _sizeTests();
  _styleTests();
  _pressTests();
  _tooltipTests();
  _gateTests();
}

const _details = '2.4 MB · 3 May';

/// A file name, its kind, and the kind word each language reads for it.
const _kindWords = <(String, StratumFileKind?, String, String)>[
  ('a.png', null, 'image', 'รูปภาพ'),
  ('a.svg', null, 'vector image', 'ภาพเวกเตอร์'),
  ('a.mp4', null, 'video', 'วิดีโอ'),
  ('a.mp3', null, 'audio', 'เสียง'),
  ('a.pdf', null, 'document', 'เอกสาร'),
  ('a.xlsx', null, 'spreadsheet', 'สเปรดชีต'),
  ('a.pptx', null, 'presentation', 'งานนำเสนอ'),
  ('a.txt', null, 'text', 'ข้อความ'),
  ('a.json', null, 'code', 'โค้ด'),
  ('a.zip', null, 'archive', 'ไฟล์บีบอัด'),
  ('a.xyz', null, 'file', 'ไฟล์'),
  ('a', StratumFileKind.music, 'audio', 'เสียง'),
];

Widget _localized(Widget child, Locale locale) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  ),
);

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

void _semanticsTests() {
  testWidgets('file reads as one node in English and Thai', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (name, kind, en, th) in _kindWords) {
      for (final (locale, word) in [
        (const Locale('en'), en),
        (const Locale('th'), th),
      ]) {
        await tester.pumpWidget(
          _localized(
            StratumFile(name: name, kind: kind, details: _details),
            locale,
          ),
        );
        expect(
          find.bySemanticsLabel('$name, $word, $_details'),
          findsOneWidget,
          reason: '$name $locale',
        );
        expect(find.bySemanticsLabel(name), findsNothing, reason: name);
      }
    }

    await _pump(tester, const StratumFile(name: 'a.pdf'));
    expect(find.bySemanticsLabel('a.pdf, document'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('kind label prop replaces the kind word', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const StratumFile(
        name: 'a.pdf',
        details: _details,
        kindLabel: 'Contract',
      ),
    );
    expect(find.bySemanticsLabel('a.pdf, Contract, $_details'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('semantics label prop replaces the built label', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const StratumFile(
        name: 'a.pdf',
        details: _details,
        kindLabel: 'Contract',
        semanticsLabel: 'Attached contract',
      ),
    );
    expect(find.bySemanticsLabel('Attached contract'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Contract,')), findsNothing);
    expect(find.bySemanticsLabel(RegExp('a.pdf,')), findsNothing);
    handle.dispose();
  });
}

void _detailsTests() {
  testWidgets('details row shows as given or hides', (tester) async {
    await _pump(tester, const StratumFile(name: 'a.pdf'));
    final bare = tester.getSize(find.byType(StratumFile));
    expect(find.text(_details), findsNothing);

    for (final size in [WidgetSize.large, WidgetSize.small]) {
      await _pump(
        tester,
        StratumFile(name: 'a.pdf', size: size, details: _details),
      );
      expect(find.text(_details), findsOneWidget, reason: '$size');
      final style = tester.widget<Text>(find.text(_details)).style!;
      expect(
        style.fontSize,
        lessThanOrEqualTo(_nameSize(tester, 'a.pdf')!),
        reason: '$size',
      );
      expect(
        style.color,
        fakeTheme.color.text.defaults.secondary,
        reason: '$size',
      );
      expect(
        tester.getTopLeft(find.text(_details)).dx,
        tester.getTopLeft(find.text('a.pdf')).dx,
        reason: '$size',
      );
      expect(
        tester.getTopLeft(find.text(_details)).dy,
        greaterThan(tester.getTopLeft(find.text('a.pdf')).dy),
        reason: '$size',
      );
    }

    await _pump(tester, const StratumFile(name: 'a.pdf'));
    expect(tester.getSize(find.byType(StratumFile)), bare);
  });

  testWidgets('details wrap at large text', (tester) async {
    const long =
        '2.4 MB · 3 May 2026 · shared by Somchai with the whole finance team';
    Future<Size> detailsSize(String text) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            SizedBox(
              width: 240,
              child: StratumFile(name: 'a.pdf', details: text),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StratumFile)).width,
        lessThanOrEqualTo(240),
      );
      return tester.getSize(find.text(text));
    }

    final one = await detailsSize('2 MB');
    final wrapped = await detailsSize(long);
    expect(wrapped.height, greaterThan(one.height * 1.5));
  });
}

double? _nameSize(WidgetTester tester, String name) =>
    tester.widget<Text>(find.text(name)).style!.fontSize;

void _sizeTests() {
  testWidgets('small size draws the kind glyph and small text', (tester) async {
    await _pump(tester, const StratumFile(name: 'report.pdf'));
    expect(find.text('PDF'), findsOneWidget);
    final large = _nameSize(tester, 'report.pdf')!;

    await _pump(
      tester,
      const StratumFile(name: 'report.pdf', size: WidgetSize.small),
    );
    expect(find.text('PDF'), findsNothing);
    expect(find.byIcon(PhosphorIconsRegular.fileText), findsOneWidget);
    expect(tester.widget<Icon>(_anyIcon).size, 20);
    expect(_nameSize(tester, 'report.pdf'), lessThan(large));
    expect(
      find.ancestor(of: _anyIcon, matching: find.byType(DecoratedBox)),
      findsNothing,
    );

    await _pump(
      tester,
      const StratumFile(
        name: 'notes',
        kind: StratumFileKind.music,
        size: WidgetSize.small,
      ),
    );
    expect(find.byIcon(PhosphorIconsRegular.fileAudio), findsOneWidget);
    expect(_nameSize(tester, 'notes'), lessThan(large));
  });

  testWidgets('each size step draws the large or the small form', (
    tester,
  ) async {
    const small = [WidgetSize.extraTiny, WidgetSize.tiny, WidgetSize.small];
    for (final size in WidgetSize.values) {
      await _pump(tester, StratumFile(name: 'a.pdf', size: size));
      expect(
        find.text('PDF'),
        small.contains(size) ? findsNothing : findsOneWidget,
        reason: '$size',
      );
    }
  });

  testWidgets('metrics gives the tile and the glyph their lengths', (
    tester,
  ) async {
    final small = StratumFileMetrics.of(WidgetSize.small);
    final large = StratumFileMetrics.of(WidgetSize.large);
    expect((small.markWidth, small.markHeight), (20, 20));
    expect((large.markWidth, large.markHeight), (32, 40));

    await _pump(
      tester,
      StratumFile(
        name: 'a.pdf',
        size: WidgetSize.small,
        metrics: small.copyWith(markWidth: 28, markHeight: 28),
      ),
    );
    expect(tester.widget<Icon>(_anyIcon).size, 28);

    await _pump(
      tester,
      StratumFile(
        name: 'a.pdf',
        metrics: large.copyWith(markWidth: 48, markHeight: 60),
      ),
    );
    expect(tester.getSize(_pageClipOf(find.text('PDF'))), const Size(48, 60));
  });

  group('custom height', () {
    ContainerLayout tile(WidgetTester tester) => tester.widget<ContainerLayout>(
      find
          .descendant(
            of: _pageClipOf(find.text('PDF')),
            matching: find.byType(ContainerLayout),
          )
          .first,
    );

    // (customHeight, the size step it picks, tile width, or null for a glyph)
    const picks = <(double, WidgetSize, double?)>[
      (50, WidgetSize.large, 40),
      (40, WidgetSize.large, 32),
      (30, WidgetSize.small, null),
      (20, WidgetSize.small, null),
      (10, WidgetSize.small, null),
      (100, WidgetSize.large, 80),
    ];
    for (final (side, step, tileWidth) in picks) {
      testWidgets('custom height sets the file mark and text step: $side', (
        tester,
      ) async {
        await _pump(tester, StratumFile(name: 'a.pdf', size: step));
        final font = _nameSize(tester, 'a.pdf');
        await _pump(tester, StratumFile(name: 'a.pdf', customHeight: side));
        expect(tester.takeException(), isNull);
        expect(_nameSize(tester, 'a.pdf'), font);
        if (tileWidth == null) {
          expect(find.text('PDF'), findsNothing);
          expect(tester.widget<Icon>(_anyIcon).size, side);
        } else {
          final style = tile(tester).style!;
          expect((style.width, style.height), (tileWidth, side));
        }
      });
    }

    testWidgets('custom height sets the mark height at the step ratio', (
      tester,
    ) async {
      await _pump(tester, const StratumFile(name: 'a.pdf', customHeight: 56));
      final style = tile(tester).style!;
      expect(style.height, 56);
      expect(style.width, closeTo(56 * 32 / 40, 0.001));
    });

    testWidgets(
      'custom height picks the step and metrics replaces its values',
      (tester) async {
        await _pump(
          tester,
          StratumFile(
            name: 'a.pdf',
            customHeight: 50,
            metrics: StratumFileMetrics.of(WidgetSize.small),
          ),
        );
        expect(find.text('PDF'), findsNothing);
        expect(tester.widget<Icon>(_anyIcon).size, 50);
      },
    );

    testWidgets('a row width bound leaves the mark at the custom height', (
      tester,
    ) async {
      for (final bound in const [
        WidgetStyle(minWidth: 300),
        WidgetStyle(maxWidth: 12),
      ]) {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: StratumFile(
                name: 'a.pdf',
                customHeight: 50,
                customStyle: bound,
              ),
            ),
          ),
        );
        expect(tile(tester).style!.height, 50);
      }
    });

    for (final bad in [
      double.nan,
      0.0,
      -4.0,
      double.infinity,
      double.negativeInfinity,
    ]) {
      test('a customHeight of $bad stops a debug build', () {
        expect(
          () => StratumFile(name: 'a.pdf', customHeight: bad),
          throwsAssertionError,
        );
      });
    }

    testWidgets('an app-wide width still applies with customHeight set', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const Align(
            alignment: Alignment.topLeft,
            child: StratumComponentDefaults(
              styles: {StratumFile: WidgetStyle(width: 300)},
              child: StratumFile(name: 'a.pdf', customHeight: 20),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(StratumFile)).width, 300);
    });
  });

  testWidgets("theme look: an app's own brand color leaves a video and a "
      'document mark blue', (tester) async {
    const brand = Color(0xFFB00020);
    final theme = defaultThemeSet.light.copyWith(
      color: StratumColorTokens.fromMap({
        ...defaultThemeConfig.color.light,
        'text.color.brand': brand,
        'icon.color.brand': brand,
      }),
    );
    final colors = theme.color;
    Future<void> pump(StratumFile file) =>
        tester.pumpWidget(themedHost(file, theme: theme));

    for (final format in ['docx', 'mp4']) {
      final label = find.text(format.toUpperCase());
      await pump(StratumFile(name: 'data.$format'));
      expect(
        tester.widget<Text>(label).style!.color,
        colors.text.color.blue,
        reason: format,
      );
      await pump(
        StratumFile(name: 'data.$format', style: StratumFileStyle.shaded),
      );
      expect(
        _boxFill(tester, label, 0),
        colors.text.color.blue,
        reason: format,
      );
    }
    for (final kind in [StratumFileKind.video, StratumFileKind.docs]) {
      for (final size in [WidgetSize.small, WidgetSize.medium]) {
        await pump(StratumFile(name: 'data', kind: kind, size: size));
        expect(
          tester.widget<Icon>(_anyIcon).color,
          colors.icon.color.blue,
          reason: '$kind $size',
        );
      }
    }
  });

  testWidgets('small glyph takes the ink of its kind', (tester) async {
    final icon = fakeTheme.color.icon;
    final inks = <StratumFileKind, Color>{
      StratumFileKind.bitmap: icon.color.warning,
      StratumFileKind.vector: icon.color.warning,
      StratumFileKind.video: icon.color.blue,
      StratumFileKind.docs: icon.color.blue,
      StratumFileKind.spreadsheet: icon.color.positive,
      StratumFileKind.music: icon.color.violet,
      StratumFileKind.code: icon.color.teal,
      StratumFileKind.other: icon.defaults.secondary,
    };
    for (final entry in inks.entries) {
      await _pump(
        tester,
        StratumFile(name: 'data', kind: entry.key, size: WidgetSize.small),
      );
      expect(
        tester.widget<Icon>(_anyIcon).color,
        entry.value,
        reason: '${entry.key}',
      );
    }

    await _pump(
      tester,
      const StratumFile(name: 'data', size: WidgetSize.small),
    );
    expect(tester.widget<Icon>(_anyIcon).color, icon.defaults.secondary);
  });
}

/// The colors one format's mark takes in one style.
class _Look {
  const new({required this.tile, required this.label, this.chip});

  final Color tile;
  final Color label;
  final Color? chip;
}

typedef _Colors = StratumColorTokens;

/// Builds each style's expected colors for a hue from the theme's tokens.
typedef _Looks = Map<StratumFileStyle, _Look> Function(
  _Colors c,
  StratumThemeData t,
);

/// One row per hue a format can take, with the file name that shows it.
final _looks = <String, _Looks>{
  'a.jpg': (c, t) => {
    StratumFileStyle.outline: _Look(
      tile: t.transparent.white.p100,
      label: c.text.color.warning,
    ),
    StratumFileStyle.shaded: _Look(
      tile: c.background.muted.warning,
      label: c.text.defaults.primaryInverse,
      chip: c.text.color.warning,
    ),
    StratumFileStyle.accent: _Look(
      tile: c.background.color.warning,
      label: t.transparent.black.p90,
    ),
  },
  'a.avi': (c, t) => {
    StratumFileStyle.outline: _Look(
      tile: t.transparent.white.p100,
      label: c.text.color.blue,
    ),
    StratumFileStyle.shaded: _Look(
      tile: c.background.muted.blue,
      label: c.text.defaults.primaryInverse,
      chip: c.text.color.blue,
    ),
    StratumFileStyle.accent: _Look(
      tile: c.background.color.blue,
      label: c.text.defaults.primaryOnColor,
    ),
  },
  'a.mp3': (c, t) => {
    StratumFileStyle.outline: _Look(
      tile: t.transparent.white.p100,
      label: c.text.color.violet,
    ),
    StratumFileStyle.shaded: _Look(
      tile: c.background.muted.violet,
      label: c.text.defaults.primaryInverse,
      chip: c.text.color.violet,
    ),
    StratumFileStyle.accent: _Look(
      tile: c.background.color.violet,
      label: c.text.defaults.primaryOnColor,
    ),
  },
  'a.rar': (c, t) => {
    StratumFileStyle.outline: _Look(
      tile: t.transparent.white.p100,
      label: t.transparent.black.p80,
    ),
    StratumFileStyle.shaded: _Look(
      tile: c.background.muted.gray,
      label: c.text.defaults.primaryInverse,
      chip: c.background.defaults.normalInverse,
    ),
    StratumFileStyle.accent: _Look(
      tile: c.background.color.gray,
      label: c.text.defaults.primaryOnColor,
    ),
  },
  'a.txt': (c, t) => {
    StratumFileStyle.outline: _Look(
      tile: t.transparent.white.p100,
      label: t.transparent.black.p80,
    ),
    StratumFileStyle.shaded: _Look(
      tile: c.background.muted.gray,
      label: c.text.defaults.primaryInverse,
      chip: c.background.defaults.normalInverse,
    ),
    StratumFileStyle.accent: _Look(
      tile: c.background.color.gray,
      label: c.text.defaults.primaryOnColor,
    ),
  },
  'a.pdf': (c, t) => {
    StratumFileStyle.outline: _Look(
      tile: t.transparent.white.p100,
      label: c.text.color.negative,
    ),
    StratumFileStyle.shaded: _Look(
      tile: c.background.muted.negative,
      label: c.text.defaults.primaryInverse,
      chip: c.text.color.negative,
    ),
    StratumFileStyle.accent: _Look(
      tile: c.background.color.negative,
      label: c.text.defaults.primaryOnColor,
    ),
  },
  'a.xlsx': (c, t) => {
    StratumFileStyle.outline: _Look(
      tile: t.transparent.white.p100,
      label: c.text.color.positive,
    ),
    StratumFileStyle.shaded: _Look(
      tile: c.background.muted.positive,
      label: c.text.defaults.primaryInverse,
      chip: c.text.color.positive,
    ),
    StratumFileStyle.accent: _Look(
      tile: c.background.color.positive,
      label: c.text.defaults.primaryOnColor,
    ),
  },
  'a.html': (c, t) => {
    StratumFileStyle.outline: _Look(
      tile: t.transparent.white.p100,
      label: c.text.color.teal,
    ),
    StratumFileStyle.shaded: _Look(
      tile: c.background.muted.teal,
      label: c.text.defaults.primaryInverse,
      chip: c.text.color.teal,
    ),
    StratumFileStyle.accent: _Look(
      tile: c.background.color.teal,
      label: c.text.defaults.primaryOnColor,
    ),
  },
};

/// The fill of the nearest box around [of], counted from the text outward.
Color? _boxFill(WidgetTester tester, Finder of, int level) {
  final boxes = find.ancestor(of: of, matching: find.byType(DecoratedBox));
  final decoration = tester.widget<DecoratedBox>(boxes.at(level)).decoration;
  return (decoration as StyleDecoration).color;
}

/// The contrast of [text], drawn over [ground].
double _contrastOn(WidgetTester tester, Finder text, Color ground) {
  final ink = tester.widget<Text>(text).style!.color!;
  return contrastRatio(Color.alphaBlend(ink, ground), ground);
}

/// The border of the tile around [of], or null when it draws none.
Border? _tileBorder(WidgetTester tester, Finder of) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.descendant(of: _pageClipOf(of), matching: find.byType(DecoratedBox)),
  );
  for (final box in boxes) {
    final decoration = box.decoration;
    if (decoration is BoxDecoration && decoration.border != null) {
      return decoration.border! as Border;
    }
  }
  return null;
}

/// The ink of a kind's glyph in each style, for a name with no mark.
final _glyphInks = <StratumFileKind, _Looks>{
  StratumFileKind.video: (c, t) => _kindLooks(
    c,
    t,
    muted: c.background.muted.blue,
    solid: c.background.color.blue,
    ink: c.icon.color.blue,
  ),
  StratumFileKind.docs: (c, t) => _kindLooks(
    c,
    t,
    muted: c.background.muted.blue,
    solid: c.background.color.blue,
    ink: c.icon.color.blue,
  ),
  StratumFileKind.bitmap: (c, t) => _kindLooks(
    c,
    t,
    muted: c.background.muted.warning,
    solid: c.background.color.warning,
    ink: c.icon.color.warning,
  ),
  StratumFileKind.other: (c, t) => _kindLooks(
    c,
    t,
    muted: c.background.muted.gray,
    solid: c.background.color.gray,
    ink: c.icon.defaults.secondary,
  ),
};

/// The tile and glyph ink of each style: the kind's own ink on the soft
/// tiles, and the inverse icon color on the solid one.
Map<StratumFileStyle, _Look> _kindLooks(
  _Colors c,
  StratumThemeData t, {
  required Color muted,
  required Color solid,
  required Color ink,
}) => {
  StratumFileStyle.outline: _Look(tile: t.transparent.white.p100, label: ink),
  StratumFileStyle.shaded: _Look(tile: muted, label: ink),
  StratumFileStyle.accent: _Look(
    tile: solid,
    label: c.icon.defaults.primaryInverse,
  ),
};

void _styleTests() {
  testWidgets('mark draws a border for outline only', (tester) async {
    final border = fakeTheme.color.border.defaults.normal;
    for (final style in StratumFileStyle.values) {
      await _pump(tester, StratumFile(name: 'a.pdf', style: style));
      final drawn = _tileBorder(tester, find.text('PDF'));
      if (style == StratumFileStyle.outline) {
        expect(drawn!.top.width, 1, reason: '$style');
        expect(drawn.top.color, border, reason: '$style');
      } else {
        expect(drawn, isNull, reason: '$style');
      }
    }
  });

  testWidgets('mark is a page with its top-right corner cut off', (
    tester,
  ) async {
    for (final style in StratumFileStyle.values) {
      await _pump(tester, StratumFile(name: 'a.pdf', style: style));
      final page = tester.widget<ClipPath>(_pageClipOf(find.text('PDF')));
      final size = tester.getSize(_pageClipOf(find.text('PDF')));
      final path = page.clipper!.getClip(size);
      expect(
        path.contains(Offset(size.width / 2, size.height / 2)),
        isTrue,
        reason: '$style',
      );
      expect(path.contains(const Offset(2, 2)), isTrue, reason: '$style');
      expect(path.contains(Offset(2, size.height - 2)), isTrue);
      expect(path.contains(Offset(size.width - 2, size.height - 2)), isTrue);
      expect(
        path.contains(Offset(size.width - 1.5, 1.5)),
        isFalse,
        reason: '$style top-right corner stays cut',
      );
    }
  });

  testWidgets('outline mark draws the cut edge in its border color', (
    tester,
  ) async {
    Finder pageOf(Finder label) => _pageClipOf(label);
    CustomPaint edgeOf(WidgetTester tester) => tester.widget<CustomPaint>(
      find
          .ancestor(
            of: pageOf(find.text('PDF')),
            matching: find.byType(CustomPaint),
          )
          .first,
    );

    await _pump(tester, const StratumFile(name: 'a.pdf'));
    expect(edgeOf(tester).foregroundPainter, isNotNull);
    for (final style in [StratumFileStyle.shaded, StratumFileStyle.accent]) {
      await _pump(tester, StratumFile(name: 'a.pdf', style: style));
      expect(edgeOf(tester).foregroundPainter, isNull, reason: '$style');
    }
  });

  testWidgets('mark sets its label in the lower half of the page', (
    tester,
  ) async {
    for (final style in StratumFileStyle.values) {
      await _pump(tester, StratumFile(name: 'a.pdf', style: style));
      final page = tester.getRect(_pageClipOf(find.text('PDF')));
      final label = tester.getCenter(find.text('PDF'));
      expect(label.dy, greaterThan(page.center.dy + page.height / 8));
      if (style != StratumFileStyle.shaded) {
        expect(label.dx, closeTo(page.center.dx, 0.5), reason: '$style');
      }
    }
  });

  testWidgets('kind glyph sits on the same cut page in every style', (
    tester,
  ) async {
    for (final style in StratumFileStyle.values) {
      await _pump(
        tester,
        StratumFile(name: 'data', kind: StratumFileKind.music, style: style),
      );
      final page = find.ancestor(of: _anyIcon, matching: find.byType(ClipPath));
      expect(page, findsOneWidget, reason: '$style');
      final size = tester.getSize(page);
      final path = tester.widget<ClipPath>(page).clipper!.getClip(size);
      expect(path.contains(Offset(size.width - 1.5, 1.5)), isFalse);
      expect(path.contains(Offset(size.width / 2, size.height / 2)), isTrue);
    }
  });

  testWidgets('details show under the name beside the page mark', (
    tester,
  ) async {
    await _pump(tester, const StratumFile(name: 'a.pdf', details: '165.7 KB'));
    final name = tester.getRect(find.text('a.pdf'));
    final details = tester.getRect(find.text('165.7 KB'));
    final page = tester.getRect(_pageClipOf(find.text('PDF')));
    expect(details.top, greaterThanOrEqualTo(name.bottom));
    expect(details.left, name.left);
    expect(name.left, greaterThan(page.right));
  });

  testWidgets('glyph mark takes the ink and tile of each style', (
    tester,
  ) async {
    for (final entry in _glyphInks.entries) {
      final looks = entry.value(fakeTheme.color, fakeTheme);
      for (final style in StratumFileStyle.values) {
        final reason = '${entry.key} $style';
        await _pump(
          tester,
          StratumFile(name: 'data', kind: entry.key, style: style),
        );
        expect(
          tester.widget<Icon>(_anyIcon).color,
          looks[style]!.label,
          reason: reason,
        );
        expect(
          _boxFill(tester, _anyIcon, 0),
          looks[style]!.tile,
          reason: reason,
        );
      }
    }
  });

  testWidgets("mark takes each style's tile and label colors", (tester) async {
    final colors = fakeTheme.color;
    for (final entry in _looks.entries) {
      final looks = entry.value(colors, fakeTheme);
      for (final style in StratumFileStyle.values) {
        final look = looks[style]!;
        final reason = '${entry.key} $style';
        await _pump(tester, StratumFile(name: entry.key, style: style));

        final label = find.text(entry.key.split('.').last.toUpperCase());
        expect(
          tester.widget<Text>(label).style!.color,
          look.label,
          reason: reason,
        );
        final chip = look.chip;
        if (chip != null) {
          expect(_boxFill(tester, label, 0), chip, reason: reason);
        }
        expect(_tileFill(tester, label), look.tile, reason: reason);
      }
    }
  });

  testWidgets('theme look: in a dark app the outline mark is the light page, '
      'and the other styles take the dark tiles', (tester) async {
    final light = defaultThemeSet.light;
    final dark = defaultThemeSet.dark!;
    Future<void> pump(StratumFile file) => tester.pumpWidget(
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.dark,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: file),
        ),
      ),
    );

    await pump(const StratumFile(name: 'a.pdf'));
    final label = find.text('PDF');
    expect(_tileFill(tester, label), light.transparent.white.p100);
    expect(
      tester.widget<Text>(label).style!.color,
      light.color.text.color.negative,
    );
    expect(
      _tileBorder(tester, label)!.top.color,
      light.color.border.defaults.normal,
    );
    expect(
      tester.widget<Text>(find.text('a.pdf')).style!.color,
      dark.color.text.defaults.primary,
    );

    await pump(const StratumFile(name: 'data', kind: StratumFileKind.code));
    expect(tester.widget<Icon>(_anyIcon).color, light.color.icon.color.teal);

    await pump(
      const StratumFile(
        name: 'data',
        kind: StratumFileKind.code,
        size: WidgetSize.small,
      ),
    );
    expect(tester.widget<Icon>(_anyIcon).color, dark.color.icon.color.teal);

    await pump(
      const StratumFile(name: 'a.pdf', style: StratumFileStyle.accent),
    );
    expect(_tileFill(tester, label), dark.color.background.color.negative);
  });

  testWidgets('mark defaults to the outline style', (tester) async {
    await _pump(tester, const StratumFile(name: 'a.pdf'));
    final label = find.text('PDF');
    final outline = _looks['a.pdf']!(
      fakeTheme.color,
      fakeTheme,
    )[StratumFileStyle.outline]!;
    expect(tester.widget<Text>(label).style!.color, outline.label);
    expect(_tileFill(tester, label), outline.tile);
  });

  group('row layout', () {
    Rect pageOf(WidgetTester tester, String label) =>
        tester.getRect(_pageClipOf(find.text(label)));

    testWidgets('every name starts at one x across extensions', (tester) async {
      for (final style in StratumFileStyle.values) {
        final starts = <double>[];
        for (final extension in ['jpg', 'webp', 'heic', 'docx', 'js', 'aiff']) {
          final name = 'file_name_goes_here.$extension';
          await _pump(tester, StratumFile(name: name, style: style));
          starts.add(
            tester.getRect(find.text(name)).left -
                pageOf(tester, extension.toUpperCase()).left,
          );
          expect(
            pageOf(tester, extension.toUpperCase()).width,
            32,
            reason: '$style $extension',
          );
        }
        expect(starts.toSet(), hasLength(1), reason: '$style $starts');
        expect(starts.first, 32 + 12, reason: '$style');
      }
    });

    testWidgets('a bare label wider than the page paints on it, centered', (
      tester,
    ) async {
      await _pump(
        tester,
        const StratumFile(name: 'a.docx', style: StratumFileStyle.accent),
      );
      expect(tester.takeException(), isNull);
      final page = pageOf(tester, 'DOCX');
      expect(page.width, 32);
      expect(
        tester.getCenter(find.text('DOCX')).dx,
        closeTo(page.center.dx, 0.5),
      );
    });

    testWidgets('the mark, name, and details take the design lengths', (
      tester,
    ) async {
      await _pump(
        tester,
        const StratumFile(name: 'file_name_goes_here.jpg', details: '165.7 KB'),
      );
      final page = pageOf(tester, 'JPG');
      expect((page.width, page.height), (32, 40));
      final name = find.text('file_name_goes_here.jpg');
      final details = find.text('165.7 KB');
      expect(tester.getSize(name).height, closeTo(24, 1));
      expect(tester.getSize(details).height, closeTo(16, 1));
      expect(tester.getTopLeft(name).dx - page.right, 12);
      expect(tester.getSize(find.byType(StratumFile)).height, 40);
    });

    testWidgets('the label is a sibling of the page clip, not under it', (
      tester,
    ) async {
      for (final style in StratumFileStyle.values) {
        await _pump(tester, StratumFile(name: 'a.webp', style: style));
        final label = find.text('WEBP');
        expect(
          find.ancestor(of: label, matching: find.byType(ClipPath)),
          findsNothing,
          reason: '$style',
        );
        expect(_pageClipOf(label), findsOneWidget, reason: '$style');
      }
    });

    testWidgets('a format label is never clipped by the page, in any style', (
      tester,
    ) async {
      for (final style in StratumFileStyle.values) {
        for (final extension in _wideFormats) {
          await _pump(tester, StratumFile(name: 'a.$extension', style: style));
          expect(
            _labelUnclipped(tester, find.text(extension.toUpperCase())),
            isTrue,
            reason: '$style $extension',
          );
        }
      }
    });

    testWidgets('the soft badge reaches 4 past the start edge only', (
      tester,
    ) async {
      for (final extension in ['webp', 'heic', 'aiff', 'pdf', 'js']) {
        await _pump(
          tester,
          StratumFile(name: 'a.$extension', style: StratumFileStyle.shaded),
        );
        final label = extension.toUpperCase();
        final page = pageOf(tester, label);
        final chip = tester.getRect(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(ContainerLayout),
              )
              .first,
        );
        expect(chip.left, closeTo(page.left - 4, 0.5), reason: extension);
        expect(chip.height, 16, reason: extension);
        expect(page.bottom - chip.bottom, closeTo(6, 0.5), reason: extension);
        expect(page.width, 32, reason: extension);
      }
    });

    testWidgets('the solid style sets a format label in the on-color text', (
      tester,
    ) async {
      final onColor = fakeTheme.color.text.defaults.primaryOnColor;
      for (final name in ['a.avi', 'a.mp3', 'a.pdf', 'a.xlsx', 'a.zip']) {
        await _pump(
          tester,
          StratumFile(name: name, style: StratumFileStyle.accent),
        );
        final label = name.split('.').last.toUpperCase();
        expect(tester.widget<Text>(find.text(label)).style!.color, onColor);
      }
    });
  });

  group('loading form', () {
    for (final (size, mark, barsWidth, nameHeight, height) in [
      (WidgetSize.small, const Size(20, 20), 50.0, 16.0, 32.0),
      (WidgetSize.large, const Size(32, 40), 137.0, 24.0, 40.0),
    ]) {
      testWidgets('loading form shows per size with the loading label', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          StratumFile(name: 'report.pdf', size: size, loading: true),
        );

        expect(find.text('report.pdf'), findsNothing);
        expect(find.text('PDF'), findsNothing);
        expect(find.bySemanticsLabel('Loading'), findsOneWidget);
        final square = find.byType(StratumSquareSkeleton);
        expect(square, findsOneWidget);
        expect(tester.getSize(square), mark);
        final bars = find.byType(StratumTextSkeleton);
        expect(bars, findsNWidgets(2), reason: '$size');
        expect(tester.getSize(bars.first).width, barsWidth, reason: '$size');
        expect(tester.getSize(bars.last).width, barsWidth, reason: '$size');
        expect(tester.getSize(bars.first).height, nameHeight, reason: '$size');
        expect(tester.getSize(bars.last).height, 16, reason: '$size');
        expect(
          tester.getSize(find.byType(StratumFile)).height,
          height,
          reason: '$size',
        );
        expect(
          tester.widgetList<StratumTextSkeleton>(bars).map((bar) => bar.length),
          [
            StratumTextSkeletonLength.fourFifths,
            StratumTextSkeletonLength.half,
          ],
          reason: '$size',
        );
        handle.dispose();
      });
    }

    testWidgets('a large loading mark is the page with its cut corner, and a '
        'small one is a square', (tester) async {
      Finder clip() => find.ancestor(
        of: find.byType(StratumSquareSkeleton),
        matching: find.byWidgetPredicate(
          (widget) => widget is ClipPath && widget.clipper is FilePageClipper,
        ),
      );
      await _pump(tester, const StratumFile(name: 'report.pdf', loading: true));
      final size = tester.getSize(clip());
      final page = tester.widget<ClipPath>(clip()).clipper!.getClip(size);
      expect(size, const Size(32, 40));
      expect(page.contains(Offset(size.width - 1.5, 1.5)), isFalse);
      expect(page.contains(const Offset(2, 2)), isTrue);

      await _pump(
        tester,
        const StratumFile(
          name: 'report.pdf',
          size: WidgetSize.small,
          loading: true,
        ),
      );
      expect(clip(), findsNothing);
    });

    testWidgets('a row keeps its height when loading ends, at both sizes', (
      tester,
    ) async {
      for (final size in [WidgetSize.small, WidgetSize.large]) {
        await _pump(
          tester,
          StratumFile(name: 'a.pdf', details: '1 KB', size: size),
        );
        await tester.pump(const Duration(seconds: 1));
        final loaded = tester.getSize(find.byType(StratumFile)).height;
        await _pump(
          tester,
          StratumFile(
            name: 'a.pdf',
            details: '1 KB',
            size: size,
            loading: true,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.getSize(find.byType(StratumFile)).height,
          loaded,
          reason: '$size',
        );
      }
    });

    testWidgets('loading label prop replaces the loading entry', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const StratumFile(
          name: 'report.pdf',
          loading: true,
          loadingLabel: 'Fetching file',
        ),
      );

      expect(find.bySemanticsLabel('Fetching file'), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsNothing);
      handle.dispose();
    });

    testWidgets('metrics override sizes the loading mark', (tester) async {
      await _pump(
        tester,
        StratumFile(
          name: 'report.pdf',
          loading: true,
          metrics: StratumFileMetrics.of(WidgetSize.large)
              .copyWith(markWidth: 48, markHeight: 60),
        ),
      );

      expect(
        tester.getSize(find.byType(StratumSquareSkeleton)),
        const Size(48, 60),
      );
    });

    testWidgets('content fades in after loading on the theme normal '
        'duration', (tester) async {
      final duration = fakeTheme.animation.normal.duration ?? Duration.zero;
      expect(duration, greaterThan(const Duration(milliseconds: 1)));
      await _pump(tester, const StratumFile(name: 'report.pdf', loading: true));
      await _pump(tester, const StratumFile(name: 'report.pdf'));
      await tester.pump();

      double opacity() => tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.text('report.pdf'),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;
      await tester.pump(duration - const Duration(milliseconds: 1));
      expect(opacity(), lessThan(1));
      expect(find.byType(StratumSquareSkeleton), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1));
      expect(opacity(), 1);
      await tester.pumpAndSettle();
      expect(find.byType(StratumSquareSkeleton), findsNothing);
    });

    testWidgets('content shows at once under reduced motion', (tester) async {
      Widget host(bool loading) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: themedHost(StratumFile(name: 'report.pdf', loading: loading)),
      );
      await tester.pumpWidget(host(true));
      await tester.pumpWidget(host(false));
      await tester.pump();

      expect(find.byType(StratumSquareSkeleton), findsNothing);
      expect(find.text('report.pdf'), findsOneWidget);
    });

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
              child: themedHost(
                const StratumFile(name: 'report.pdf', loading: true),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));

          expect(tester.hasRunningAnimations, !reduced);
        },
      );
    }

    for (final direction in TextDirection.values) {
      for (final loading in [true, false]) {
        testWidgets('a file row keeps the start edge of a tight box in '
            '${direction.name} while loading is $loading', (tester) async {
          const box = Key('box');
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                key: box,
                width: 200,
                child: StratumFile(name: 'a.pdf', loading: loading),
              ),
              textDirection: direction,
            ),
          );

          final mark = find.byType(RowLayout).first;
          final ltr = direction == TextDirection.ltr;
          final boxEdge = ltr
              ? tester.getTopLeft(find.byKey(box)).dx
              : tester.getTopRight(find.byKey(box)).dx;
          final markEdge = ltr
              ? tester.getTopLeft(mark).dx
              : tester.getTopRight(mark).dx;
          expect(
            ltr ? markEdge - boxEdge : boxEdge - markEdge,
            lessThan(8),
            reason: '${direction.name} loading $loading',
          );
        });
      }
    }
  });
}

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

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child, {bool highContrast = false}) {
  final scoped = Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  );
  return highContrast ? _highContrastHost(scoped) : themedHost(scoped);
}

/// The strongest alpha a `drawDRRect` under the row's focus border paints,
/// read from the paint calls and never from the ring's state. The mark's own
/// hairline paints there too, so only a rise over the idle value is a ring.
double _ringAlpha(WidgetTester tester) {
  var strongest = 0.0;
  expect(
    tester.renderObject(
      find
          .descendant(
            of: find.byType(StratumFocusBorder),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  widget.position == DecorationPosition.foreground,
            ),
          )
          .first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        final alpha = arguments.whereType<Paint>().single.color.a;
        if (alpha > strongest) strongest = alpha;
      }
      return true;
    }),
  );
  return strongest;
}

const _pressedLabel = 'a.pdf, document, $_details';

void _pressTests() {
  testWidgets('row presses on tap and keys', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      _keyboardHost(StratumFile(name: 'a.pdf', onPressed: () => presses++)),
    );

    await tester.tap(find.byType(StratumFile));
    expect(presses, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 2);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(presses, 3);
  });

  testWidgets('a max width wider than the content keeps the item box at that '
      'width and presses at its far end', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      _keyboardHost(
        Align(
          alignment: Alignment.topLeft,
          child: StratumFile(
            name: 'a.pdf',
            customStyle: const WidgetStyle(maxWidth: 300),
            onPressed: () => presses++,
          ),
        ),
      ),
    );

    final box = find.byKey(const ValueKey('content'));
    expect(tester.getSize(box).width, 300);

    await tester.tapAt(tester.getTopRight(box) + const Offset(-2, 10));
    expect(presses, 1);
  });

  testWidgets('row without onPressed is inert', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_keyboardHost(const StratumFile(name: 'a.pdf')));

    await tester.tap(find.byType(StratumFile));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    final data = tester.getSemantics(find.bySemanticsLabel('a.pdf, document'));
    expect(data.flagsCollection.isButton, isFalse);
    expect(data.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('a loading row with onPressed is inert', (tester) async {
    final handle = tester.ensureSemantics();
    var presses = 0;
    await tester.pumpWidget(
      _keyboardHost(
        StratumFile(name: 'a.pdf', loading: true, onPressed: () => presses++),
      ),
    );

    await tester.tapAt(tester.getCenter(find.byType(StratumFile)));
    expect(presses, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 0);
    final node = tester.getSemantics(find.bySemanticsLabel('Loading'));
    expect(node.flagsCollection.isButton, isFalse);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    handle.dispose();
  });

  testWidgets('a blank kind label reads the built kind word', (tester) async {
    final handle = tester.ensureSemantics();
    for (final blank in ['', ' ', ' \t']) {
      await _pump(tester, StratumFile(name: 'a.pdf', kindLabel: blank));
      expect(
        find.bySemanticsLabel('a.pdf, document'),
        findsOneWidget,
        reason: '"$blank"',
      );
    }
    handle.dispose();
  });
}

void _cleanNameTests() {
  testWidgets('a name with a direction mark shows, reads, and takes the mark '
      'of its real ending', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, const StratumFile(name: 'report.p\u202Edf'));

    expect(find.text('report.pdf'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.bySemanticsLabel('report.pdf, document'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a run of spaces does not push the ending away', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, StratumFile(name: 'photo.jpg${' ' * 300}.zip'));

    expect(find.text('photo.jpg .zip'), findsOneWidget);
    expect(find.text('ZIP'), findsOneWidget);
    expect(find.bySemanticsLabel('photo.jpg .zip, archive'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a name of hidden characters alone shows and reads the kind '
      'word once', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (kindLabel, word) in [(null, 'document'), ('Deed', 'Deed')]) {
      await _pump(
        tester,
        StratumFile(
          name: '\u202E\u200B ',
          kind: StratumFileKind.docs,
          kindLabel: kindLabel,
          details: _details,
        ),
      );

      expect(find.text(word), findsOneWidget, reason: word);
      expect(
        find.bySemanticsLabel('$word, $_details'),
        findsOneWidget,
        reason: word,
      );
    }
    handle.dispose();
  });

  testWidgets('a name over 255 characters loses its middle and keeps its '
      'ending', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, StratumFile(name: '${'a' * 300}.pdf'));

    final shown = '${'a' * 190}…${'a' * 60}.pdf';
    expect(find.bySemanticsLabel('$shown, document'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('an Arabic name with a joiner and a family emoji stay whole', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final name in [
      '\u0645\u06CC\u200C\u0631\u0648\u0645.pdf',
      '\u{1F468}\u200D\u{1F469}\u200D\u{1F467}.pdf',
    ]) {
      await _pump(tester, StratumFile(name: name));

      expect(find.text(name), findsOneWidget, reason: name);
      expect(
        find.bySemanticsLabel('$name, document'),
        findsOneWidget,
        reason: name,
      );
    }
    handle.dispose();
  });
}

void _gateTests() {
  group('accessibility gate', _gateRows);
}

void _gateRows() {
  StratumFile pressed({
    String name = 'a.pdf',
    String? details = _details,
    WidgetSize? size,
    WidgetStyle? customStyle,
  }) => StratumFile(
    name: name,
    details: details,
    size: size,
    customStyle: customStyle,
    onPressed: () {},
  );

  testWidgets('screen reader: the pressed row is one button node with the '
      'built label', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, pressed());

    final node = tester.getSemantics(find.bySemanticsLabel(_pressedLabel));
    expect(
      node,
      matchesSemantics(
        label: _pressedLabel,
        isButton: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    expect(find.bySemanticsLabel('PDF'), findsNothing);
    expect(find.bySemanticsLabel('a.pdf'), findsNothing);
    handle.dispose();
  });

  testWidgets('contrast and labels: the pressed row passes the labeled tap '
      'target check', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_pageHost(pressed()));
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
    testWidgets('contrast in every theme: the name, details, and mark text '
        'read as the design draws them in the $key theme', (tester) async {
      const minimum = MinimumTextContrastGuideline.kMinimumRatioNormalText;
      // The design's secondary text on white reads below the minimum.
      final details = key == 'light'
          ? closeTo(3.98, 0.01)
          : greaterThanOrEqualTo(minimum);
      for (final name in ['a.pdf', 'a.jpg', 'a.avi', 'a.mp3', 'a.xlsx']) {
        await tester.pumpWidget(
          _modeHost(
            pressed(name: name),
            mode: mode,
            highContrast: highContrast,
          ),
        );
        final row = find.byType(StratumFile);
        final page = StratumTheme.of(tester.element(row)).color.background;
        final label = find.text(name.split('.').last.toUpperCase());
        expect(
          _contrastOn(tester, find.text(name), page.defaults.normal),
          greaterThanOrEqualTo(minimum),
          reason: 'the name $name',
        );
        expect(
          _contrastOn(tester, find.text(_details), page.defaults.normal),
          details,
          reason: 'the details of $name',
        );
        expect(
          _contrastOn(tester, label, _tileFill(tester, label)!),
          greaterThanOrEqualTo(minimum),
          reason: 'the mark of $name',
        );
      }
    });
  }

  for (final MapEntry(:key, value: (mode, highContrast)) in themes.entries) {
    testWidgets('contrast in every theme: the format label reads on its chip '
        'or tile in the $key theme', (tester) async {
      for (final (name, style) in [
        for (final name in [
          'a.pdf',
          'a.jpg',
          'a.avi',
          'a.mp3',
          'a.txt',
          'a.xlsx',
          'a.html',
        ])
          (name, StratumFileStyle.outline),
        ('a.jpg', StratumFileStyle.shaded),
        ('a.svg', StratumFileStyle.shaded),
        ('a.avi', StratumFileStyle.shaded),
        ('a.jpg', StratumFileStyle.accent),
        ('a.svg', StratumFileStyle.accent),
      ]) {
        await tester.pumpWidget(
          _modeHost(
            StratumFile(name: name, style: style),
            mode: mode,
            highContrast: highContrast,
          ),
        );
        final label = find.text(name.split('.').last.toUpperCase());
        final ground = style == StratumFileStyle.shaded
            ? _boxFill(tester, label, 0)!
            : _tileFill(tester, label)!;

        expect(
          _contrastOn(tester, label, ground),
          greaterThanOrEqualTo(
            MinimumTextContrastGuideline.kMinimumRatioNormalText,
          ),
          reason: '$name $style',
        );
      }
    });
  }

  testWidgets('keyboard and focus: Tab reaches the pressed row and the '
      'focused ring differs from idle', (tester) async {
    await tester.pumpWidget(_keyboardHost(pressed()));
    final idle = _ringAlpha(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(_ringAlpha(tester), greaterThan(idle));
  });

  for (final (source, app, platform) in [
    ('app', true, false),
    ('platform', false, true),
  ]) {
    testWidgets('reduced motion: with $source reduced motion the loaded row '
        'replaces the skeleton in one frame', (tester) async {
      Widget host(bool loading) => MediaQuery(
        data: MediaQueryData(disableAnimations: app, reduceMotion: platform),
        child: themedHost(
          StratumFile(name: 'a.pdf', loading: loading, onPressed: () {}),
        ),
      );
      await tester.pumpWidget(host(true));
      await tester.pumpWidget(host(false));
      await tester.pump();

      expect(find.byType(StratumSquareSkeleton), findsNothing);
      expect(find.text('a.pdf'), findsOneWidget);
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('a.pdf'),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, 1);
    });
  }

  testWidgets('text scale: twice the text size keeps the pressed row on one '
      'line of name with no overflow', (tester) async {
    Future<double> nameHeightOf(String name) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            SizedBox(width: 300, child: pressed(name: name, details: null)),
          ),
        ),
      );
      return tester.getSize(find.byType(MiddleEllipsisText)).height;
    }

    final oneLine = await nameHeightOf('a.pdf');
    final long = await nameHeightOf('budget-report-2026-final-version.xlsx');

    expect(tester.takeException(), isNull);
    expect(find.textContaining('…'), findsOneWidget);
    expect(long, oneLine);
    expect(
      tester.getSize(find.byType(StratumFile)).width,
      lessThanOrEqualTo(300),
    );
  });

  for (final customHeight in [12.0, 30.0, 56.0]) {
    testWidgets(
      'text scale: twice the text size at custom height $customHeight '
      'keeps every part inside the row',
      (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 300,
                  child: StratumFile(
                    name: 'budget-report-2026-final-version.xlsx',
                    details: '2.4 MB · 3 May · shared with the whole team',
                    customHeight: customHeight,
                    onPressed: () {},
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final row = tester.getRect(find.byType(StratumFile));
        expect(row.width, lessThanOrEqualTo(300));
        for (final part in [
          find.byType(MiddleEllipsisText),
          find.text('2.4 MB · 3 May · shared with the whole team'),
        ]) {
          final rect = tester.getRect(part);
          expect(rect.left, greaterThanOrEqualTo(row.left - 0.5));
          expect(rect.right, lessThanOrEqualTo(row.right + 0.5));
          expect(rect.bottom, lessThanOrEqualTo(row.bottom + 0.5));
        }
      },
    );
  }

  for (final size in [WidgetSize.small, WidgetSize.large]) {
    testWidgets('target size: the ${size.name} pressed row meets the '
        'platform and the 24 px floor', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(pressed(details: null, size: size)));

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
  }

  testWidgets('color-only meaning: the format and the focus show a label, a '
      'glyph, and a ring under high contrast', (tester) async {
    await tester.pumpWidget(_keyboardHost(pressed(), highContrast: true));
    expect(find.text('PDF'), findsOneWidget);
    final idle = _ringAlpha(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(_ringAlpha(tester), greaterThan(idle));

    await tester.pumpWidget(_highContrastHost(pressed(name: 'notes')));
    expect(find.byIcon(PhosphorIconsRegular.file), findsOneWidget);
  });

  testWidgets('pointer and drag: a drag that leaves the row does not press '
      'it, and a tap does', (tester) async {
    var presses = 0;
    await _pump(tester, StratumFile(name: 'a.pdf', onPressed: () => presses++));

    await tester.drag(find.byType(StratumFile), const Offset(0, 300));
    await tester.pump();
    expect(presses, 0);

    await tester.tap(find.byType(StratumFile));
    expect(presses, 1);
  });

  testWidgets('theme look: the details text follows the theme', (tester) async {
    Color? detailsColor() =>
        tester.widget<Text>(find.text(_details)).style!.color;
    await tester.pumpWidget(
      themedHost(pressed(), theme: defaultThemeSet.light),
    );
    final light = detailsColor();
    await tester.pumpWidget(themedHost(pressed(), theme: defaultThemeSet.dark));
    final dark = detailsColor();

    expect(light, defaultThemeSet.light.color.text.defaults.secondary);
    expect(dark, defaultThemeSet.dark!.color.text.defaults.secondary);
    expect(light, isNot(dark));
  });

  testWidgets('custom style: a passed field shows and the rest keep the '
      'theme', (tester) async {
    const custom = Color(0xFFFF0000);
    await _pump(
      tester,
      pressed(customStyle: const WidgetStyle(backgroundColor: custom)),
    );

    final fills = [
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(StratumFile),
          matching: find.byType(DecoratedBox),
        ),
      ))
        switch (box.decoration) {
          StyleDecoration(:final color) => color,
          ShapeDecoration(:final color) => color,
          _ => null,
        },
    ];
    expect(fills, contains(custom));
    expect(
      tester.widget<Text>(find.text(_details)).style!.color,
      fakeTheme.color.text.defaults.secondary,
    );
  });

  group('loading edges', () {
    testWidgets('a loading row narrower than its bars lays out cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 160,
              child: StratumFile(name: 'a.pdf', loading: true),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    Widget pressable({required bool loading, required VoidCallback onPress}) =>
        _keyboardHost(
          StratumFile(name: 'a.pdf', loading: loading, onPressed: onPress),
        );

    testWidgets('the row takes its focus back when loading ends', (
      tester,
    ) async {
      await tester.pumpWidget(pressable(loading: false, onPress: () {}));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNot(isA<FocusScopeNode>()));

      await tester.pumpWidget(pressable(loading: true, onPress: () {}));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(pressable(loading: false, onPress: () {}));
      await tester.pump(const Duration(seconds: 1));

      expect(FocusManager.instance.primaryFocus, isNot(isA<FocusScopeNode>()));
    });

    testWidgets('the fading row takes no press while loading starts', (
      tester,
    ) async {
      var presses = 0;
      void press() => presses++;
      await tester.pumpWidget(pressable(loading: false, onPress: press));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.pumpWidget(pressable(loading: true, onPress: press));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(presses, 0);
    });
  });

  group('blank text', () {
    testWidgets('a blank details line draws no row and no trailing comma', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final details in <String?>[null, '', ' ', ' \t', '\n', '\u00A0']) {
        await _pump(tester, StratumFile(name: 'a.pdf', details: details));

        expect(find.bySemanticsLabel('a.pdf, document'), findsOneWidget);
        expect(find.text(details ?? ''), findsNothing);
      }
      handle.dispose();
    });

    testWidgets('a blank semantics or loading label reads the built label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const StratumFile(name: 'a.pdf', semanticsLabel: ' '),
      );
      expect(find.bySemanticsLabel('a.pdf, document'), findsOneWidget);

      await _pump(
        tester,
        const StratumFile(name: 'a.pdf', loading: true, loadingLabel: ''),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      handle.dispose();
    });
  });

  testWidgets('mouse cursor: a pressable row shows the adaptive hand on the '
      'mark and on the name, and an inert or loading row none of its own', (
    tester,
  ) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1));
    addTearDown(mouse.removePointer);

    Future<MouseCursor?> cursorOver(StratumFile file, Finder target) async {
      await tester.pumpWidget(themedHost(withCursorSentinel(file)));
      await mouse.moveTo(const Offset(1, 1));
      await tester.pump();
      await mouse.moveTo(tester.getCenter(target));
      await tester.pump();
      return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    }

    final pressable = StratumFile(name: 'a.pdf', onPressed: () {});
    expect(
      await cursorOver(pressable, find.text('PDF')),
      enabledTapCursor,
      reason: 'mark',
    );
    expect(
      await cursorOver(pressable, find.text('a.pdf')),
      enabledTapCursor,
      reason: 'name',
    );
    expect(
      await cursorOver(const StratumFile(name: 'a.pdf'), find.text('a.pdf')),
      sentinelCursor,
      reason: 'inert row',
    );
    expect(
      await cursorOver(
        StratumFile(name: 'a.pdf', loading: true, onPressed: () {}),
        find.byType(StratumFile),
      ),
      sentinelCursor,
      reason: 'loading row',
    );
  });
}

/// A name too wide for [_tooltipWidth], so the row shortens it.
const _longName = 'quarterly-budget-report-final-version-2026-draft.xlsx';

const _tooltipWidth = 200.0;

Widget _tooltipRow({VoidCallback? onPressed, String name = _longName}) =>
    _keyboardHost(
      SizedBox(
        width: _tooltipWidth,
        child: StratumFile(name: name, onPressed: onPressed),
      ),
    );

void _tooltipTests() {
  final bubble = find.descendant(
    of: find.byType(StratumSimpleTooltip),
    matching: find.text(_longName),
  );
  final name = find.byType(MiddleEllipsisText);

  Future<TestGesture> newMouse(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    return mouse;
  }

  group('a shortened name tooltip', () {
    testWidgets('keyboard and focus: tabbing onto a pressable file with a '
        'shortened name opens its tooltip at once', (tester) async {
      await tester.pumpWidget(_tooltipRow(onPressed: () {}));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();

      expect(bubble, findsOneWidget);
    });

    testWidgets('a pointer press on a pressable file with a shortened name '
        'opens nothing at once', (tester) async {
      var presses = 0;
      await tester.pumpWidget(_tooltipRow(onPressed: () => presses++));
      await tester.pump();
      final mouse = await newMouse(tester);
      final center = tester.getCenter(name);

      await mouse.moveTo(center);
      await tester.pump();
      await mouse.down(center);
      Focus.of(tester.element(name)).requestFocus();
      await tester.pump();
      await mouse.up();
      await tester.pump();
      await tester.pump();

      expect(presses, 1);
      expect(
        find.descendant(
          of: find.byType(StratumFile),
          matching: find.byWidget(
            FocusManager.instance.primaryFocus!.context!.widget,
          ),
        ),
        findsOneWidget,
      );
      expect(bubble, findsNothing);
      await tester.pump(tooltipHoverDelay);
      await tester.pumpAndSettle();
    });

    testWidgets('pointer and drag: a long press on a shortened name opens the '
        'tooltip and never opens the file, while a tap still does', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(_tooltipRow(onPressed: () => presses++));
      await tester.pump();

      await tester.longPress(name);
      await tester.pump();

      expect(bubble, findsOneWidget);
      expect(presses, 0);
      await tester.pump(tooltipTouchHold);
      await tester.pumpAndSettle();

      await tester.tap(name);
      await tester.pump();
      expect(presses, 1);
    });

    testWidgets('a pointer rest on a shortened name opens the tooltip', (
      tester,
    ) async {
      await tester.pumpWidget(_tooltipRow());
      await tester.pump();
      final mouse = await newMouse(tester);

      await mouse.moveTo(tester.getCenter(name));
      await tester.pump(tooltipHoverDelay);
      await tester.pumpAndSettle();

      expect(bubble, findsOneWidget);
    });

    testWidgets('a row with no press action publishes no keyboard focus', (
      tester,
    ) async {
      await tester.pumpWidget(_tooltipRow());
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(StratumFile),
          matching: find.byType(TooltipHostFocus),
        ),
        findsNothing,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();
      expect(bubble, findsNothing);
    });

    testWidgets("screen reader: a shortened name's reading is unchanged", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_tooltipRow(onPressed: () {}));
      await tester.pump();
      const label = '$_longName, spreadsheet';

      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        matchesSemantics(
          label: label,
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      expect(find.bySemanticsLabel(_longName), findsNothing);
      expect(find.textContaining('…'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();
      expect(find.bySemanticsLabel(label), findsOneWidget);
      expect(find.bySemanticsLabel(_longName), findsNothing);
      handle.dispose();
    });
  });
}
