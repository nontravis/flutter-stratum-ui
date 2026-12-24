import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_attachment/stratum_media_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/media_attachment.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

const Locale _thai = Locale('th');

const double _ratio = 1.5;

/// Five pictures of one ratio that show at once, each with a caption.
Future<List<StratumChatAttachmentMedia>> _pictures(
  WidgetTester tester, {
  int count = 5,
  double aspectRatio = _ratio,
}) async {
  final decoded = await pictureOf(tester, width: 6, height: 4);
  return [
    for (var i = 0; i < count; i++)
      StratumChatAttachmentMedia(
        id: 'p$i',
        image: ReadyPicture(decoded),
        aspectRatio: aspectRatio,
        caption: 'Photo $i',
      ),
  ];
}

Widget _attachment(
  List<StratumChatAttachmentMedia> media, {
  int visible = 3,
  String Function(int hidden)? moreImagesLabel,
  ValueChanged<StratumChatAttachmentMedia>? onMediaPressed,
  VoidCallback? onOverflowPressed,
  StratumMediaAttachmentCustomStyle? customStyle,
}) => StratumMediaAttachment(
  media: media,
  visible: visible,
  moreImagesLabel: moreImagesLabel,
  onMediaPressed: onMediaPressed,
  onOverflowPressed: onOverflowPressed,
  customStyle: customStyle,
);

void _ignoreMedia(StratumChatAttachmentMedia media) {}

void _noop() {}

/// [child] under [theme] and [locale], on the page background of [theme].
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  Locale? locale,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final data = theme ?? fakeTheme;
  Widget content = ColoredBox(
    color: data.color.background.defaults.normal,
    child: Align(alignment: AlignmentDirectional.topStart, child: child),
  );
  if (locale != null) {
    content = Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: content,
    );
  }
  return themedHost(content, theme: data, textDirection: textDirection);
}

/// [child] on the page of the bundled theme [name], applied the way an app
/// does: the dark or light mode, and high contrast on or off.
Widget _namedThemeHost(Widget child, String name) {
  final dark = name.endsWith('Dark') || name == 'dark';
  final highContrast = name.startsWith('highContrast');
  final theme = defaultThemeSet.pick(dark: dark, highContrast: highContrast);
  return StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    highContrast: highContrast
        ? StratumHighContrastMode.on
        : StratumHighContrastMode.off,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: theme.color.background.defaults.normal,
        child: Align(alignment: AlignmentDirectional.topStart, child: child),
      ),
    ),
  );
}

Widget _keyboardHost(Widget child) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// Runs [body] with the app on [platform], then restores the real one.
Future<void> _onPlatform(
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

Finder get _thumbs => find.byType(StratumImage);

/// The square tile that counts the pictures the row does not show.
Finder get _tile => find.ancestor(
  of: find.byWidgetPredicate(
    (widget) => widget is Text && (widget.data ?? '').startsWith('+'),
  ),
  matching: find.byWidgetPredicate(
    (widget) => widget is ContainerLayout && widget.ratio == 1,
  ),
);

Finder get _surfaces => find.byType(StratumInkWell);

/// The merged data of the one button node the picture draws.
SemanticsData _pictureNode(WidgetTester tester) {
  final buttons = <SemanticsData>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.flagsCollection.isButton) {
      buttons.add(data);
      return;
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return buttons.single;
}

/// The id of the picture, or the label of the tile, that holds focus, or
/// `none`.
String _focusedLabel(WidgetTester tester) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return 'none';
  final surface = context.findAncestorWidgetOfExactType<StratumInkWell>();
  final label = surface?.semantics?.label;
  if (label != null) return label;
  final picture = context.findAncestorWidgetOfExactType<MergeSemantics>();
  return (picture?.key as ValueKey<String>?)?.value ?? 'none';
}

/// The color of the focus ring the focus border inside [surface] paints.
Color _ring(WidgetTester tester, Finder surface) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(of: surface, matching: find.byType(StratumFocusBorder))
          .first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().last.color;
      }
      return true;
    }),
  );
  return color;
}

/// The WCAG contrast ratio of [a] on [b].
double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

/// The first fill painted inside [of] by a `StyleDecoration`, null when none.
Color? _fillWithin(WidgetTester tester, Finder of) {
  for (final element
      in find
          .descendant(of: of, matching: find.byType(DecoratedBox))
          .evaluate()) {
    final decoration = (element.widget as DecoratedBox).decoration;
    if (decoration is StyleDecoration && decoration.color != null) {
      return decoration.color;
    }
  }
  return null;
}

/// The fill the tile paints behind its words, null when it paints none.
Color? _tileFill(WidgetTester tester) => _fillWithin(tester, _tile);

/// The fill behind a picture that has not loaded, null when none shows.
Color? _pictureFill(WidgetTester tester) => _fillWithin(tester, _thumbs.first);

/// The color of the words the tile draws.
Color _tileWords(WidgetTester tester) => tester
    .widget<Text>(find.descendant(of: _tile, matching: find.byType(Text)))
    .style!
    .color!;

void main() {
  group('StratumMediaAttachment look', () {
    testWidgets('two pictures are equal squares in one row that fills the '
        'width, 8 px apart', (tester) async {
      final media = await _pictures(tester, count: 2);
      await tester.pumpWidget(
        _host(SizedBox(width: 250, child: _attachment(media))),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        expect(tester.getSize(_thumbs.at(i)), const Size(121, 121));
      }
      expect(tester.getRect(_thumbs.at(1)).right, 250);
    });

    for (final count in [4, 5]) {
      testWidgets('$count pictures show three squares and a square "+N" tile '
          'in one row that fills the width', (tester) async {
        final media = await _pictures(tester, count: count);
        await tester.pumpWidget(
          _host(SizedBox(width: 250, child: _attachment(media))),
        );
        await tester.pumpAndSettle();
        const side = (250 - 3 * 8) / 4;
        for (var i = 0; i < 3; i++) {
          expect(
            tester.getSize(_thumbs.at(i)),
            const Size(side, side),
            reason: 'picture $i',
          );
          expect(tester.getRect(_thumbs.at(i)).top, 0);
        }
        expect(
          tester.getRect(_tile),
          const Rect.fromLTWH(250 - side, 0, side, side),
        );
        expect(
          tester.getSize(find.byType(StratumMediaAttachment)).height,
          side,
        );
      });
    }

    for (final (ratio, size) in [
      (1.5, const Size(250, 250 / 1.5)),
      (0.5, const Size(250, 320)),
      (4.0, const Size(250, 100)),
    ]) {
      testWidgets('one picture of ratio $ratio fills the row width and keeps '
          'its height between 100 and 320 px', (tester) async {
        final media = await _pictures(tester, count: 1, aspectRatio: ratio);
        await tester.pumpWidget(
          _host(SizedBox(width: 250, child: _attachment(media))),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(_thumbs), size);
      });
    }

    testWidgets('pictures sit 8 px apart in a row from the start edge', (
      tester,
    ) async {
      final media = await _pictures(tester, count: 3);
      await tester.pumpWidget(_host(_attachment(media)));
      await tester.pumpAndSettle();
      final first = tester.getRect(_thumbs.at(0));
      final second = tester.getRect(_thumbs.at(1));
      final third = tester.getRect(_thumbs.at(2));
      expect(first.left, 0);
      expect(second.left - first.right, 8);
      expect(third.left - second.right, 8);
      expect(second.top, first.top);
    });

    testWidgets('five pictures show three and "+2"', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(_attachment(media)));
      expect(_thumbs, findsNWidgets(3));
      expect(find.text('+2'), findsOneWidget);
    });

    testWidgets('visible limits the pictures and counts the rest', (
      tester,
    ) async {
      final media = await _pictures(tester, count: 4);
      await tester.pumpWidget(_host(_attachment(media, visible: 2)));
      expect(_thumbs, findsNWidgets(2));
      expect(find.text('+2'), findsOneWidget);
    });

    testWidgets('pictures within visible draw no overflow tile', (
      tester,
    ) async {
      final media = await _pictures(tester, count: 3);
      await tester.pumpWidget(_host(_attachment(media)));
      expect(_tile, findsNothing);
    });

    testWidgets('the overflow tile is a square as big as the pictures, in '
        'the surface light fill with a picture corner', (tester) async {
      final media = await _pictures(tester, count: 5);
      await tester.pumpWidget(
        _host(SizedBox(width: 250, child: _attachment(media))),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(_tile), tester.getSize(_thumbs.first));
      expect(
        _tileFill(tester),
        isSameColorAs(fakeTheme.color.background.defaults.surfaceLight),
      );
      final decoration = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: _tile, matching: find.byType(DecoratedBox)),
          )
          .map((box) => box.decoration)
          .whereType<StyleDecoration>()
          .first;
      expect(
        decoration.borderRadius,
        BorderRadius.circular(StratumTheme.of(tester.element(_tile)).radius.md),
      );
      final shorter = await _pictures(tester, count: 3);
      await tester.pumpWidget(
        _host(SizedBox(width: 250, child: _attachment(shorter, visible: 1))),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(_tile), const Size(121, 121));
    });

    testWidgets('the tile label is medium weight in the tertiary text color, '
        'centered in the tile', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(_attachment(media)));
      await tester.pumpAndSettle();
      final label = tester.widget<Text>(find.text('+2'));
      expect(
        label.style!.fontWeight,
        StratumTextStyle.body.s14.medium
            .build(tester.element(_tile))
            .fontWeight,
      );
      expect(
        label.style!.color,
        isSameColorAs(fakeTheme.color.text.defaults.tertiary),
      );
      expect(tester.getCenter(find.text('+2')), tester.getCenter(_tile));
    });

    testWidgets('the tile centers on the pictures of its row', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(_attachment(media)));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(_tile).dy,
        closeTo(tester.getCenter(_thumbs.first).dy, 0.5),
      );
    });

    testWidgets('each picture keeps its box before and after it loads', (
      tester,
    ) async {
      final pending = PendingPicture();
      final media = [
        StratumChatAttachmentMedia(
          id: 'late',
          image: pending,
          aspectRatio: 2,
          caption: 'Late',
        ),
      ];
      await tester.pumpWidget(
        _host(SizedBox(width: 250, child: _attachment(media))),
      );
      final before = tester.getSize(_thumbs);
      expect(before, const Size(250, 125));
      pending.arrive(await pictureOf(tester, width: 10, height: 10));
      await tester.pumpAndSettle();
      expect(tester.getSize(_thumbs), before);
    });

    testWidgets('a picture that fails keeps its box and shows the unavailable '
        'look', (tester) async {
      final media = [
        const StratumChatAttachmentMedia(
          id: 'broken',
          image: BrokenPicture(),
          aspectRatio: 2,
          caption: 'Broken',
        ),
      ];
      await tester.pumpWidget(
        _host(SizedBox(width: 250, child: _attachment(media))),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(_thumbs), const Size(250, 125));
      expect(find.text('Image unavailable'), findsOneWidget);
    });

    for (final count in [1, 3, 5]) {
      testWidgets('a 120 px parent holds $count pictures at its width with '
          'nothing overflowing', (tester) async {
        final media = await _pictures(tester, count: count);
        await tester.pumpWidget(
          _host(SizedBox(width: 120, child: _attachment(media))),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(StratumMediaAttachment)).width, 120);
      });
    }

    for (final pressable in [false, true]) {
      testWidgets('each picture is keyed by its id in the row, '
          '${pressable ? 'as a button' : 'as an image'}', (tester) async {
        final media = await _pictures(tester, count: 3);
        await tester.pumpWidget(
          _host(
            _attachment(media, onMediaPressed: pressable ? _ignoreMedia : null),
          ),
        );
        final lefts = [
          for (final id in ['p0', 'p1', 'p2'])
            tester.getTopLeft(find.byKey(ValueKey(id))).dx,
        ];
        expect(lefts, orderedEquals([...lefts]..sort()));
        expect(lefts.toSet(), hasLength(3));
      });
    }

    testWidgets('right-to-left puts the first picture at the start edge', (
      tester,
    ) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(
        _host(
          SizedBox(width: 800, child: _attachment(media)),
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(_thumbs.at(0)).right, 800);
      expect(
        tester.getRect(_thumbs.at(1)).right,
        lessThan(tester.getRect(_thumbs.at(0)).left),
      );
      expect(
        tester.getRect(_tile).right,
        lessThan(tester.getRect(_thumbs.at(2)).left),
      );
    });
  });

  group('StratumMediaAttachment text', () {
    testWidgets('a picture reads its caption, else its file name, else the '
        'word image, in English and Thai', (tester) async {
      final handle = tester.ensureSemantics();
      final decoded = await pictureOf(tester);
      final media = [
        StratumChatAttachmentMedia(
          id: 'a',
          image: ReadyPicture(decoded),
          aspectRatio: 1,
          caption: 'Beach at dusk',
          name: 'beach.jpg',
        ),
        StratumChatAttachmentMedia(
          id: 'b',
          image: ReadyPicture(decoded),
          aspectRatio: 1,
          name: 'forest.jpg',
        ),
        StratumChatAttachmentMedia(
          id: 'c',
          image: ReadyPicture(decoded),
          aspectRatio: 1,
        ),
      ];
      await tester.pumpWidget(_host(_attachment(media)));
      expect(find.bySemanticsLabel('Beach at dusk'), findsOneWidget);
      expect(find.bySemanticsLabel('forest.jpg'), findsOneWidget);
      expect(find.bySemanticsLabel('image'), findsOneWidget);
      await tester.pumpWidget(_host(_attachment(media), locale: _thai));
      expect(find.bySemanticsLabel('รูปภาพ'), findsOneWidget);
      handle.dispose();
    });

    for (final pressable in [false, true]) {
      testWidgets('the tile reads "N more images" in English and Thai, '
          '${pressable ? 'as a button' : 'as text'}', (tester) async {
        final handle = tester.ensureSemantics();
        final media = await _pictures(tester);
        Widget tile() =>
            _attachment(media, onOverflowPressed: pressable ? _noop : null);
        await tester.pumpWidget(_host(tile()));
        expect(find.bySemanticsLabel('2 more images'), findsOneWidget);
        await tester.pumpWidget(_host(tile(), locale: _thai));
        expect(find.bySemanticsLabel('รูปภาพอีก 2 รูป'), findsOneWidget);
        expect(find.text('+2'), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('the tile reads "1 more image" for one hidden picture', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final media = await _pictures(tester, count: 4);
      await tester.pumpWidget(_host(_attachment(media)));
      expect(find.bySemanticsLabel('1 more image'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('moreImagesLabel replaces the built-in tile label with the '
        'hidden number', (tester) async {
      final handle = tester.ensureSemantics();
      final media = await _pictures(tester);
      await tester.pumpWidget(
        _host(
          _attachment(
            media,
            onOverflowPressed: _noop,
            moreImagesLabel: (hidden) => 'Show $hidden photos',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Show 2 photos'), findsOneWidget);
      expect(find.bySemanticsLabel('2 more images'), findsNothing);
      handle.dispose();
    });
  });

  group('StratumMediaAttachment presses', () {
    testWidgets('a tap on a picture fires onMediaPressed with that picture', (
      tester,
    ) async {
      final media = await _pictures(tester, count: 3);
      final pressed = <String>[];
      await tester.pumpWidget(
        _host(
          _attachment(media, onMediaPressed: (item) => pressed.add(item.id)),
        ),
      );
      await tester.tap(_thumbs.at(2));
      await tester.tap(_thumbs.at(0));
      expect(pressed, ['p2', 'p0']);
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('${key.keyLabel.isEmpty ? 'Space' : key.keyLabel} on the '
          'focused picture fires onMediaPressed', (tester) async {
        final media = await _pictures(tester, count: 3);
        final pressed = <String>[];
        await tester.pumpWidget(
          _keyboardHost(
            _attachment(media, onMediaPressed: (item) => pressed.add(item.id)),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(pressed, ['p1']);
      });
    }

    testWidgets('a tap on the tile fires onOverflowPressed', (tester) async {
      final media = await _pictures(tester);
      var presses = 0;
      await tester.pumpWidget(
        _host(_attachment(media, onOverflowPressed: () => presses++)),
      );
      await tester.tap(_tile);
      expect(presses, 1);
    });

    testWidgets('with no callback no picture and no tile is a tap surface, '
        'so no dead control shows', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(_attachment(media)));
      expect(_surfaces, findsNothing);
    });

    testWidgets('onMediaPressed alone leaves the tile as text', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(
        _host(_attachment(media, onMediaPressed: _ignoreMedia)),
      );
      expect(_surfaces, findsNWidgets(3));
      expect(find.ancestor(of: _tile, matching: _surfaces), findsNothing);
    });
  });

  group('StratumMediaAttachment shared element', () {
    testWidgets('a tagged picture draws inside a SharedElement with its tag, '
        'and the overflow tile joins none', (tester) async {
      final media = [
        for (final picture in await _pictures(tester, count: 4))
          picture.copyWith(tag: 'tag-${picture.id}'),
      ];
      await tester.pumpWidget(_host(_attachment(media)));
      final tags = tester
          .widgetList<SharedElement>(find.byType(SharedElement))
          .map((element) => element.tag);
      expect(tags, ['tag-p0', 'tag-p1', 'tag-p2']);
      expect(
        find.descendant(
          of: find.byType(SharedElement).first,
          matching: _thumbs,
        ),
        findsOneWidget,
      );
    });

    testWidgets('a picture with no tag draws no SharedElement', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(_attachment(media)));
      expect(find.byType(SharedElement), findsNothing);
    });
  });

  group('StratumMediaAttachment accessibility gate', () {
    Widget pressable(List<StratumChatAttachmentMedia> media) => _attachment(
      media,
      onMediaPressed: _ignoreMedia,
      onOverflowPressed: _noop,
    );

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(pressable(media)));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.pumpWidget(_host(_attachment(media)));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab moves across the pictures in reading '
        'order, then the tile, and the focused look differs from idle', (
      tester,
    ) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(_keyboardHost(pressable(media)));
      await tester.pumpAndSettle();
      final idle = _ring(tester, _surfaces.first);
      final order = <String>[];
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        order.add(_focusedLabel(tester));
        if (i == 0) {
          expect(_ring(tester, _surfaces.first), isNot(isSameColorAs(idle)));
        }
      }
      expect(order, ['p0', 'p1', 'p2', '2 more images']);
    });

    testWidgets('text scale: twice the text size draws the pictures and the '
        'badge with no overflow', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(SizedBox(width: 360, child: pressable(media))),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('+2'), findsOneWidget);
    });

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      testWidgets('target size: each picture and the tile meet the '
          '${platform.name} minimum', (tester) async {
        final media = await _pictures(tester);
        await _onPlatform(platform, () async {
          await tester.pumpWidget(_host(pressable(media)));
          await tester.pumpAndSettle();
          final minimum = TapTargetSize.minimumFor(platform, web: false);
          expect(_surfaces, findsNWidgets(4));
          for (var i = 0; i < 4; i++) {
            final size = tester.getSize(_surfaces.at(i));
            expect(size.width, greaterThanOrEqualTo(minimum.width));
            expect(size.height, greaterThanOrEqualTo(minimum.height));
          }
        });
      });
    }

    testWidgets('target size: four squares of the narrowest chat row, 216 px, '
        'still meet the Android minimum', (tester) async {
      final media = await _pictures(tester);
      await _onPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          _host(SizedBox(width: 216, child: pressable(media))),
        );
        await tester.pumpAndSettle();
        for (var i = 0; i < 4; i++) {
          final size = tester.getSize(_surfaces.at(i));
          expect(size.shortestSide, greaterThanOrEqualTo(48));
        }
      });
    });

    testWidgets('target size: the platform guidelines pass for every picture '
        'and the tile', (tester) async {
      final handle = tester.ensureSemantics();
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(pressable(media)));
      await tester.pumpAndSettle();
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

    testWidgets('screen reader: each picture is an image button naming its '
        'alt text, and the tile a button naming the hidden count', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(pressable(media)));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Photo 1')),
        matchesSemantics(
          label: 'Photo 1',
          isButton: true,
          isImage: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('2 more images')),
        matchesSemantics(
          label: '2 more images',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a failed pressable picture is one button '
        'whose label holds the alt text and the failure, in English and '
        'Thai', (tester) async {
      final handle = tester.ensureSemantics();
      final media = [
        const StratumChatAttachmentMedia(
          id: 'broken',
          image: BrokenPicture(),
          aspectRatio: 2,
          caption: 'Broken',
        ),
      ];
      Widget broken() => _attachment(media, onMediaPressed: _ignoreMedia);
      await tester.pumpWidget(_host(broken()));
      await tester.pumpAndSettle();
      var data = _pictureNode(tester);
      expect(data.label, contains('Broken'));
      expect(data.label, contains('Image unavailable'));
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isImage, isTrue);
      await tester.pumpWidget(_host(broken(), locale: _thai));
      await tester.pumpAndSettle();
      data = _pictureNode(tester);
      expect(data.label, contains('Broken'));
      expect(data.label, contains('แสดงรูปภาพไม่ได้'));
      handle.dispose();
    });

    testWidgets('screen reader: without a callback a picture is an image and '
        'the tile is text, not buttons', (tester) async {
      final handle = tester.ensureSemantics();
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(_attachment(media)));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Photo 1')),
        matchesSemantics(label: 'Photo 1', isImage: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('2 more images')),
        matchesSemantics(label: '2 more images'),
      );
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in both high contrast '
      'themes, and the tile label takes the tertiary text token in every '
      'theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        final media = await _pictures(tester);
        for (final name in [
          'light',
          'dark',
          'highContrastLight',
          'highContrastDark',
        ]) {
          await tester.pumpWidget(_namedThemeHost(pressable(media), name));
          await tester.pumpAndSettle();
          if (name.startsWith('highContrast')) {
            final result = await textContrastGuideline.evaluate(tester);
            expect(result.passed, isTrue, reason: '$name: ${result.reason}');
          }
          final theme = defaultThemeSet.pick(
            dark: name.endsWith('Dark') || name == 'dark',
            highContrast: name.startsWith('highContrast'),
          );
          final page = theme.color.background.defaults.normal;
          final fill = Color.alphaBlend(_tileFill(tester)!, page);
          final words = _tileWords(tester);
          expect(words, isSameColorAs(theme.color.text.defaults.tertiary));
          if (name.startsWith('highContrast')) {
            expect(
              _contrast(Color.alphaBlend(words, fill), fill),
              greaterThanOrEqualTo(4.5),
              reason: name,
            );
          }
        }
        handle.dispose();
      },
    );

    testWidgets('color-only meaning: the tile keeps its "+2" text under high '
        'contrast', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(
        _namedThemeHost(_attachment(media), 'highContrastLight'),
      );
      await tester.pumpAndSettle();
      expect(find.text('+2'), findsOneWidget);
    });

    testWidgets('mouse cursor: a mouse on a picture and on the tile shows the '
        'cursor of a tap surface, and a plain picture none of its own', (
      tester,
    ) async {
      final plain = await plainInkWellCursor(tester, _host);
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(withCursorSentinel(pressable(media))));
      await tester.pumpAndSettle();
      expect(await cursorAt(tester, tester.getCenter(_thumbs.first)), plain);
      expect(await cursorAt(tester, tester.getCenter(_tile)), plain);
      await tester.pumpWidget(_host(withCursorSentinel(_attachment(media))));
      await tester.pumpAndSettle();
      expect(
        await cursorAt(tester, tester.getCenter(_thumbs.first)),
        sentinelCursor,
      );
    });

    testWidgets('pointer and drag: a picture and the tile open by a tap', (
      tester,
    ) async {
      final media = await _pictures(tester);
      var pictures = 0;
      var tiles = 0;
      await tester.pumpWidget(
        _host(
          _attachment(
            media,
            onMediaPressed: (_) => pictures++,
            onOverflowPressed: () => tiles++,
          ),
        ),
      );
      await tester.tap(_thumbs.first);
      await tester.tap(_tile);
      expect([pictures, tiles], [1, 1]);
    });

    testWidgets('theme look: the tile follows the theme', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(
        _host(_attachment(media), theme: defaultThemeSet.light),
      );
      final light = _tileWords(tester);
      await tester.pumpWidget(
        _host(_attachment(media), theme: defaultThemeSet.dark),
      );
      expect(_tileWords(tester), isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: its tile label color shows and the picture '
        'keeps the theme fill, and the reverse', (tester) async {
      final pending = [
        StratumChatAttachmentMedia(
          id: 'waiting',
          image: PendingPicture(),
          aspectRatio: _ratio,
          caption: 'Waiting',
        ),
        ...(await _pictures(tester, count: 4)),
      ];
      await tester.pumpWidget(_host(_attachment(pending, visible: 1)));
      final themedWords = _tileWords(tester);
      final themedFill = _pictureFill(tester)!;
      const own = Color(0xFF123456);
      await tester.pumpWidget(
        _host(
          _attachment(
            pending,
            visible: 1,
            customStyle: const StratumMediaAttachmentCustomStyle(
              badge: StratumChipStyle(labelColor: own),
            ),
          ),
        ),
      );
      expect(_tileWords(tester), own);
      expect(_pictureFill(tester), isSameColorAs(themedFill));
      await tester.pumpWidget(
        _host(
          _attachment(
            pending,
            visible: 1,
            customStyle: const StratumMediaAttachmentCustomStyle(
              picture: StratumMediaStyle(background: own),
            ),
          ),
        ),
      );
      expect(_pictureFill(tester), own);
      expect(_tileWords(tester), isSameColorAs(themedWords));
    });
  });
}
