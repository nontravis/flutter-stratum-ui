import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/illustration_tint.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _title = 'Try the new editor';
const _description = 'Write faster with shortcuts.';
const _longText =
    'In a perfect world content stays brief, yet when more words are '
    'essential it unfolds like this, one sentence after another, until the '
    'card has to grow to hold every word of it without clipping anything.';

const _iconKey = Key('icon');
const _illustrationKey = Key('illustration');
const _mediaKey = Key('media');
const _contentKey = Key('content');

enum _Graphic { icon, illustration, media }

StratumMarketingModal _modal({
  String description = _description,
  StratumMarketingModalPosition position = StratumMarketingModalPosition.start,
  _Graphic graphic = _Graphic.icon,
  Widget? content,
  double? customWidth,
  double? customHeight,
  WidgetStyle? customStyle,
}) => StratumMarketingModal(
  title: _title,
  description: description,
  position: position,
  illustration: graphic == _Graphic.illustration
      ? const SizedBox.expand(key: _illustrationKey)
      : null,
  media: graphic == _Graphic.media
      ? const SizedBox.expand(key: _mediaKey)
      : null,
  content: content,
  customWidth: customWidth,
  customHeight: customHeight,
  customStyle: customStyle,
);

const _actionsKey = Key('actions');
const _buttonLabels = ['Delete', 'Cancel', 'Help'];

typedef _Buttons = (StratumButton?, StratumButton?, StratumButton?);

_Buttons _buttons({
  VoidCallback? onPrimary,
  VoidCallback? onSecondary,
  VoidCallback? onTertiary,
}) => (
  StratumButton(label: _buttonLabels[0], onPressed: onPrimary ?? () {}),
  StratumButton(label: _buttonLabels[1], onPressed: onSecondary ?? () {}),
  StratumButton(label: _buttonLabels[2], onPressed: onTertiary ?? () {}),
);

/// The drawn fill, border, and box height of the button labelled [label].
(Color?, BoxBorder?, double) _lookOf(WidgetTester tester, String label) {
  final button = find.widgetWithText(StratumButton, label);
  final box = find.descendant(
    of: button,
    matching: find.byType(ContainerLayout),
  );
  final style = tester.widget<ContainerLayout>(box.first).style!;
  // The button's own size holds the tap target, so read the drawn box.
  final drawn = find.descendant(
    of: button,
    matching: find.byType(ConstrainedBox),
  );
  return (
    style.backgroundColor,
    style.border,
    tester.getSize(drawn.first).height,
  );
}

StratumMarketingModal _actionModal({
  (StratumButton?, StratumButton?, StratumButton?) buttons = (null, null, null),
  Widget? actions,
  Widget? content,
  StratumMarketingModalActionsPosition? position,
}) => StratumMarketingModal(
  title: _title,
  description: _description,
  content: content,
  primaryButton: buttons.$1,
  secondaryButton: buttons.$2,
  tertiaryButton: buttons.$3,
  actions: actions,
  actionsPosition: position,
);

Finder get _card => find.byType(StratumMarketingModal);
Finder get _bulb => find.byIcon(PhosphorIconsFill.lightbulbFilament);

/// The brand circle: the box around the bulb.
Finder get _circle =>
    find.ancestor(of: _bulb, matching: find.byType(ContainerLayout)).first;

Finder _graphicOf(_Graphic graphic) => switch (graphic) {
  _Graphic.icon => _circle,
  _Graphic.illustration => find.byKey(_illustrationKey),
  _Graphic.media => find.byKey(_mediaKey),
};

void _useView(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// The fill color and corner radius the card paints, the last unblurred
/// rounded rectangle as wide as the card.
(Color, double) _surface(WidgetTester tester) {
  final width = tester.getSize(_card).width;
  late (Color, double) surface;
  expect(
    tester.renderObject(_card),
    paints..everything((method, arguments) {
      if (method == #drawRRect) {
        final rect = arguments.first as RRect;
        final paint = arguments.last as Paint;
        if (rect.width == width && paint.maskFilter == null) {
          surface = (paint.color, rect.tlRadiusX);
        }
      }
      return true;
    }),
  );
  return surface;
}

/// The drawn look of one cell, in logical pixels from the card's edges.
class _Cell {
  const new({
    required this.maxWidth,
    required this.graphicSize,
    required this.graphicTop,
    required this.gap,
    required this.textStart,
    required this.textEnd,
    required this.bottom,
    this.graphicEdge = 0,
    this.descriptionSize14 = false,
  });

  final double maxWidth;
  final Size graphicSize;

  /// The space above the graphic.
  final double graphicTop;

  /// The space between the graphic and the text.
  final double gap;

  /// The space from the card's start edge to the text, beside the graphic.
  final double textStart;

  /// The space from the text to the card's end edge.
  final double textEnd;
  final double bottom;

  /// The space between the graphic and the card's side edge it sits at.
  final double graphicEdge;
  final bool descriptionSize14;
}

const Map<(StratumMarketingModalPosition, _Graphic), _Cell> _besideCells = {
  (StratumMarketingModalPosition.start, _Graphic.icon): _Cell(
    maxWidth: 560,
    graphicSize: Size(72, 72),
    graphicTop: 48,
    graphicEdge: 48,
    gap: 56,
    textStart: 176,
    textEnd: 48,
    bottom: 40,
    descriptionSize14: true,
  ),
  (StratumMarketingModalPosition.start, _Graphic.illustration): _Cell(
    maxWidth: 600,
    graphicSize: Size(240, 252),
    graphicTop: 40,
    graphicEdge: 48,
    gap: 24,
    textStart: 312,
    textEnd: 48,
    bottom: 40,
  ),
  (StratumMarketingModalPosition.start, _Graphic.media): _Cell(
    maxWidth: 880,
    graphicSize: Size(392, 392),
    graphicTop: 0,
    gap: 48,
    textStart: 440,
    textEnd: 48,
    bottom: 0,
  ),
  (StratumMarketingModalPosition.end, _Graphic.icon): _Cell(
    maxWidth: 560,
    graphicSize: Size(72, 72),
    graphicTop: 48,
    graphicEdge: 56,
    gap: 56,
    textStart: 48,
    textEnd: 184,
    bottom: 40,
  ),
  (StratumMarketingModalPosition.end, _Graphic.illustration): _Cell(
    maxWidth: 600,
    graphicSize: Size(240, 252),
    graphicTop: 40,
    graphicEdge: 48,
    gap: 24,
    textStart: 48,
    textEnd: 312,
    bottom: 40,
  ),
  (StratumMarketingModalPosition.end, _Graphic.media): _Cell(
    maxWidth: 880,
    graphicSize: Size(392, 392),
    graphicTop: 0,
    gap: 48,
    textStart: 48,
    textEnd: 440,
    bottom: 0,
  ),
};

/// Each graphic on top: its size, the space above it, under it, below the
/// text, and beside the text.
const Map<_Graphic, (Size, double, double, double, double)> _topCells = {
  _Graphic.icon: (Size(72, 72), 56.0, 40.0, 40.0, 48.0),
  _Graphic.illustration: (Size(256, 194), 48.0, 20.0, 48.0, 48.0),
  _Graphic.media: (Size(560, 350), 0.0, 32.0, 48.0, 48.0),
};

void _expectTextStyles(
  WidgetTester tester, {
  required bool small,
  String description = _description,
}) {
  final context = tester.element(find.text(_title));
  final color = fakeTheme.color.text.defaults.primary;
  final paragraph = small
      ? StratumTextStyle.paragraph.s14
      : StratumTextStyle.paragraph.s16;
  expect(
    tester.widget<Text>(find.text(_title)).style,
    StratumTextStyle.header.s24.color(color).build(context),
  );
  expect(
    tester.widget<Text>(find.text(description)).style,
    paragraph.regular.color(color).build(context),
  );
  expect(
    tester.getRect(find.text(description)).top -
        tester.getRect(find.text(_title)).bottom,
    8,
  );
}

/// Holds a state, so a test can see whether a rebuild remounted it.
class _Stateful extends StatefulWidget {
  const new({super.key});

  @override
  State<_Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<_Stateful> {
  @override
  Widget build(BuildContext context) => const SizedBox(height: 48);
}

/// Focuses the first control Tab reaches and returns its node.
Future<FocusNode> _focusFirst(WidgetTester tester) async {
  final node = FocusManager.instance.rootScope.traversalDescendants.first
    ..requestFocus();
  await tester.pump();
  expect(node.hasPrimaryFocus, isTrue);
  return node;
}

void main() {
  testWidgets('draws each graphic at each position', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final MapEntry(key: (position, graphic), value: cell)
        in _besideCells.entries) {
      final reason = '$position $graphic';
      await tester.pumpWidget(
        themedHost(_modal(position: position, graphic: graphic)),
      );
      final card = tester.getRect(_card);
      final art = tester.getRect(_graphicOf(graphic));
      final title = tester.getRect(find.text(_title));
      final atStart = position == StratumMarketingModalPosition.start;

      expect(card.width, cell.maxWidth, reason: reason);
      expect(art.size, cell.graphicSize, reason: reason);
      expect(art.top - card.top, cell.graphicTop, reason: reason);
      expect(
        atStart ? art.left - card.left : card.right - art.right,
        cell.graphicEdge,
        reason: reason,
      );
      expect(
        atStart ? title.left - art.right : art.left - title.right,
        cell.gap,
        reason: reason,
      );
      expect(title.left - card.left, cell.textStart, reason: reason);
      expect(card.right - title.right, cell.textEnd, reason: reason);
      final lowest = [
        art.bottom,
        tester.getRect(find.text(_description)).bottom,
      ].reduce((a, b) => a > b ? a : b);
      expect(card.bottom - lowest, cell.bottom, reason: reason);
      _expectTextStyles(tester, small: cell.descriptionSize14);
    }

    for (final MapEntry(key: graphic, value: cell) in _topCells.entries) {
      final (size, top, gap, bottom, inset) = cell;
      final reason = 'top $graphic';
      await tester.pumpWidget(
        themedHost(
          _modal(
            position: StratumMarketingModalPosition.top,
            graphic: graphic,
            description: _longText,
          ),
        ),
      );
      final card = tester.getRect(_card);
      final art = tester.getRect(_graphicOf(graphic));
      final title = tester.getRect(find.text(_title));
      final description = tester.getRect(find.text(_longText));

      expect(card.width, 560, reason: reason);
      expect(art.size, size, reason: reason);
      expect(art.top - card.top, top, reason: reason);
      expect(art.center.dx, card.center.dx, reason: reason);
      expect(title.top - art.bottom, gap, reason: reason);
      expect(title.center.dx, card.center.dx, reason: reason);
      expect(card.bottom - description.bottom, bottom, reason: reason);
      expect(description.left - card.left, inset, reason: reason);
      expect(card.right - description.right, inset, reason: reason);
      expect(
        tester.widget<Text>(find.text(_longText)).textAlign,
        TextAlign.center,
        reason: reason,
      );
      _expectTextStyles(tester, small: false, description: _longText);
    }
  });

  testWidgets('centers an illustration or media on top down a taller card', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));

    for (final MapEntry(key: graphic, value: cell) in _topCells.entries) {
      final (_, top, _, bottom, _) = cell;
      await tester.pumpWidget(
        themedHost(
          _modal(
            position: StratumMarketingModalPosition.top,
            graphic: graphic,
            customHeight: 900,
          ),
        ),
      );
      final card = tester.getRect(_card);
      final above = tester.getRect(_graphicOf(graphic)).top - card.top - top;
      final below =
          card.bottom - tester.getRect(find.text(_description)).bottom - bottom;

      expect(card.height, 900, reason: '$graphic');
      if (graphic == _Graphic.icon) {
        expect(above, 0, reason: '$graphic');
      } else {
        expect(above, greaterThan(0), reason: '$graphic');
        expect(above, moreOrLessEquals(below), reason: '$graphic');
      }
    }
  });

  testWidgets('clips media to its box', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final (position, box) in [
      (
        StratumMarketingModalPosition.start,
        const Rect.fromLTWH(0, 0, 392, 392),
      ),
      (StratumMarketingModalPosition.top, const Rect.fromLTWH(0, 0, 560, 350)),
    ]) {
      await tester.pumpWidget(
        themedHost(
          StratumMarketingModal(
            title: _title,
            description: _description,
            position: position,
            media: const OverflowBox(
              maxWidth: 900,
              maxHeight: 900,
              child: ColoredBox(color: Color(0xFF00FF00)),
            ),
          ),
        ),
      );

      expect(
        tester.renderObject(_card),
        paints..clipRect(rect: box),
        reason: '$position',
      );
    }
  });

  testWidgets('draws the icon at the start by default', (tester) async {
    await tester.pumpWidget(
      themedHost(
        const StratumMarketingModal(title: _title, description: _description),
      ),
    );
    final color = fakeTheme.color;
    final card = tester.getRect(_card);
    final circle = tester.getRect(_circle);

    expect(circle.size, const Size(72, 72));
    expect(circle.topLeft - card.topLeft, const Offset(48, 48));
    expect(tester.getRect(find.text(_title)).left, greaterThan(circle.right));
    final glyph = tester.widget<Icon>(_bulb);
    expect(glyph.size, 40);
    expect(glyph.color, color.icon.defaults.primaryOnColor);
    // The 20 px ring is drawn around the circle, outside its box.
    expect(
      tester.renderObject(_card),
      paints..something((method, arguments) {
        if (method != #drawDRRect) return false;
        final outer = arguments.first as RRect;
        final paint = arguments.last as Paint;
        return outer.width == 112 &&
            paint.color.toARGB32() == color.background.subtle.blue.toARGB32();
      }),
    );
  });

  testWidgets('draws a passed icon in the circle and tints an illustration', (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(
        const StratumMarketingModal(
          title: _title,
          description: _description,
          icon: SizedBox.expand(key: _iconKey),
        ),
      ),
    );
    final card = tester.getRect(_card);
    final icon = tester.getRect(find.byKey(_iconKey));
    expect(_bulb, findsNothing);
    expect(icon.size, const Size(40, 40));
    // The center of the 72 px circle at the card's padding.
    expect(icon.center - card.topLeft, const Offset(84, 84));

    await tester.pumpWidget(themedHost(_modal(graphic: _Graphic.illustration)));
    expect(
      IllustrationTint.maybeOf(tester.element(find.byKey(_illustrationKey))),
      fakeTheme.color.icon.defaults.primary,
    );
  });

  testWidgets('screen reader: the icon and the illustration are hidden', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final graphic = Semantics(
      label: 'Sparkles',
      child: const SizedBox.expand(),
    );

    for (final modal in [
      StratumMarketingModal(
        title: _title,
        description: _description,
        icon: graphic,
      ),
      StratumMarketingModal(
        title: _title,
        description: _description,
        illustration: graphic,
      ),
    ]) {
      await tester.pumpWidget(themedHost(modal));
      expect(find.bySemanticsLabel('Sparkles'), findsNothing);
    }
    handle.dispose();
  });

  testWidgets('screen reader: the title reads as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themedHost(_modal()));

    expect(
      tester.getSemantics(find.text(_title)),
      matchesSemantics(label: _title, isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('refuses two graphic slots', (tester) async {
    const slot = SizedBox.shrink();
    for (final (icon, illustration, media) in [
      (slot, slot, null),
      (slot, null, slot),
      (null, slot, slot),
    ]) {
      expect(
        () => StratumMarketingModal(
          title: _title,
          description: _description,
          icon: icon,
          illustration: illustration,
          media: media,
        ),
        throwsAssertionError,
      );
    }
  });

  testWidgets('refuses an empty title or description', (tester) async {
    for (final (title, description) in [('', _description), (_title, '')]) {
      expect(
        () => StratumMarketingModal(title: title, description: description),
        throwsAssertionError,
      );
    }
  });

  testWidgets('draws the theme of its theme mode', (tester) async {
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: StratumMarketingModal(
              title: _title,
              description: _description,
              themeMode: ThemeMode.dark,
            ),
          ),
        ),
      ),
    );
    final dark = defaultThemeSet.dark!.color;
    final (fill, _) = _surface(tester);

    expect(fill, isSameColorAs(dark.background.control.popover));
    expect(
      tester.widget<Text>(find.text(_title)).style!.color,
      isSameColorAs(dark.text.defaults.primary),
    );
  });

  testWidgets('casts the shadow of the highest level', (tester) async {
    await tester.pumpWidget(themedHost(_modal()));
    final theme = StratumTheme.of(tester.element(find.text(_title)));
    final painted = <int>[];

    expect(
      tester.renderObject(_card),
      paints..everything((method, arguments) {
        if (method == #drawRRect) {
          painted.add((arguments.last as Paint).color.toARGB32());
        }
        return true;
      }),
    );
    expect(
      painted,
      containsAll([
        for (final shadow in theme.shadow.level6) shadow.color.toARGB32(),
      ]),
    );
  });

  testWidgets('fills its parent up to the width of its look', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final position in StratumMarketingModalPosition.values) {
      for (final graphic in _Graphic.values) {
        final reason = '$position $graphic';
        final modal = _modal(position: position, graphic: graphic);

        await tester.pumpWidget(themedHost(modal));
        expect(
          tester.getSize(_card).width,
          _besideCells[(position, graphic)]?.maxWidth ?? 560,
          reason: reason,
        );

        await tester.pumpWidget(themedHost(SizedBox(width: 400, child: modal)));
        expect(tester.getSize(_card).width, 400, reason: reason);
      }
    }
  });

  testWidgets('takes a custom width and grows past a custom height', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));

    await tester.pumpWidget(themedHost(_modal(customWidth: 700)));
    expect(tester.getSize(_card).width, 700);

    await tester.pumpWidget(themedHost(_modal(description: _longText)));
    final natural = tester.getSize(_card).height;
    await tester.pumpWidget(
      themedHost(_modal(description: _longText, customHeight: 100)),
    );
    expect(natural, greaterThan(100));
    expect(tester.getSize(_card).height, natural);

    for (final graphic in _Graphic.values) {
      await tester.pumpWidget(
        themedHost(_modal(graphic: graphic, customHeight: 600)),
      );
      expect(tester.getSize(_card).height, 600, reason: '$graphic');
    }
  });

  testWidgets('grows with its text beside a picture', (tester) async {
    _useView(tester, const Size(1000, 4000));

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(
          SizedBox(
            width: 880,
            child: _modal(
              graphic: _Graphic.media,
              description: '$_longText $_longText',
            ),
          ),
        ),
      ),
    );

    final height = tester.getSize(_card).height;
    expect(height, greaterThan(392));
    expect(tester.getSize(find.byKey(_mediaKey)).height, height);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mirrors start and end in right-to-left text', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final (position, graphic, graphicAtRight, edge) in [
      (StratumMarketingModalPosition.start, _Graphic.icon, true, 48.0),
      (StratumMarketingModalPosition.end, _Graphic.icon, false, 56.0),
      (StratumMarketingModalPosition.start, _Graphic.media, true, 0.0),
      (StratumMarketingModalPosition.end, _Graphic.media, false, 0.0),
    ]) {
      await tester.pumpWidget(
        themedHost(
          _modal(position: position, graphic: graphic),
          textDirection: TextDirection.rtl,
        ),
      );
      final card = tester.getRect(_card);
      final art = tester.getRect(_graphicOf(graphic));

      expect(
        graphicAtRight ? card.right - art.right : art.left - card.left,
        edge,
        reason: '$position $graphic',
      );
    }
  });

  testWidgets('draws the content under the description', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final position in StratumMarketingModalPosition.values) {
      await tester.pumpWidget(
        themedHost(
          _modal(
            position: position,
            content: const SizedBox(key: _contentKey, width: 100, height: 56),
          ),
        ),
      );
      expect(
        tester.getRect(find.byKey(_contentKey)).top -
            tester.getRect(find.text(_description)).bottom,
        24,
        reason: '$position',
      );
    }
  });

  testWidgets('text scale: twice the text size shows no overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(_modal()),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('contrast and labels: text contrast and labeled tap targets '
      'pass', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_pageHost(_modal()));

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('contrast in every theme: text contrast passes in every bundled '
      'theme', (tester) async {
    final handle = tester.ensureSemantics();
    final themes = [
      defaultThemeSet.light,
      defaultThemeSet.dark,
      defaultThemeSet.highContrastLight,
      defaultThemeSet.highContrastDark,
    ].nonNulls;
    for (final theme in themes) {
      await tester.pumpWidget(_pageHost(_modal(), theme: theme));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    handle.dispose();
  });

  testWidgets("theme look: the card's surface follows the theme", (
    tester,
  ) async {
    await tester.pumpWidget(themedHost(_modal(), theme: defaultThemeSet.light));
    final (light, _) = _surface(tester);
    await tester.pumpWidget(themedHost(_modal(), theme: defaultThemeSet.dark));
    await tester.pumpAndSettle();
    final (dark, _) = _surface(tester);

    expect(dark, isNot(isSameColorAs(light)));
  });

  testWidgets('custom style: a set field draws and the rest keep the theme', (
    tester,
  ) async {
    const fill = Color(0xFF123456);
    await tester.pumpWidget(
      themedHost(_modal(customStyle: const WidgetStyle(backgroundColor: fill))),
    );
    final radius = StratumTheme.of(tester.element(find.text(_title))).radius;
    final (color, corner) = _surface(tester);

    expect(color, isSameColorAs(fill));
    expect(corner, radius.xl3);
  });

  testWidgets('places the buttons by the actions position', (tester) async {
    for (final position in [
      null,
      ...StratumMarketingModalActionsPosition.values,
    ]) {
      await tester.pumpWidget(
        themedHost(_actionModal(buttons: _buttons(), position: position)),
      );
      final row = tester.widget<ModalActionRow>(find.byType(ModalActionRow));

      expect(row.primaryLast, isFalse);
      expect(row.flow, switch (position) {
        null ||
        StratumMarketingModalActionsPosition.start => ModalActionsFlow.start,
        StratumMarketingModalActionsPosition.center => ModalActionsFlow.center,
        StratumMarketingModalActionsPosition.fullWidth => ModalActionsFlow.fill,
        StratumMarketingModalActionsPosition.fullWidthStacked =>
          ModalActionsFlow.stack,
      }, reason: '$position');
    }
  });

  testWidgets('spaces the button row under the text and the content', (
    tester,
  ) async {
    await tester.pumpWidget(themedHost(_actionModal(buttons: _buttons())));
    final space = StratumTheme.of(tester.element(find.text(_title))).space;
    final row = tester.widget<ModalActionRow>(find.byType(ModalActionRow));
    Rect rect(Finder finder) => tester.getRect(finder);
    double gapUnder(Finder finder) =>
        rect(find.byType(ModalActionRow)).top - rect(finder).bottom;

    expect((row.gap, row.stackGap), (space.md, space.sm));
    expect(gapUnder(find.text(_description)), 24);

    await tester.pumpWidget(
      themedHost(
        _actionModal(
          buttons: _buttons(),
          content: const SizedBox(key: _contentKey, height: 48),
        ),
      ),
    );
    expect(gapUnder(find.byKey(_contentKey)), 24);
  });

  testWidgets('gives each button the look of its slot unless the button sets '
      'one', (tester) async {
    Future<(Color?, BoxBorder?, double)> reference(
      StratumButtonStyle style,
      WidgetSize size,
    ) async {
      await tester.pumpWidget(
        themedHost(
          StratumButton(
            label: 'Reference',
            style: style,
            size: size,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      return _lookOf(tester, 'Reference');
    }

    final slots = [
      await reference(StratumButtonStyle.filledBrand, WidgetSize.large),
      await reference(StratumButtonStyle.outline, WidgetSize.large),
      await reference(StratumButtonStyle.ghost, WidgetSize.large),
    ];
    final own = await reference(
      StratumButtonStyle.destructive,
      WidgetSize.medium,
    );

    await tester.pumpWidget(themedHost(_actionModal(buttons: _buttons())));
    await tester.pumpAndSettle();
    for (final (index, label) in _buttonLabels.indexed) {
      expect(_lookOf(tester, label), slots[index], reason: label);
    }

    await tester.pumpWidget(
      themedHost(
        _actionModal(
          buttons: (
            StratumButton(
              label: _buttonLabels.first,
              style: StratumButtonStyle.destructive,
              size: WidgetSize.medium,
              onPressed: () {},
            ),
            null,
            null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_lookOf(tester, _buttonLabels.first), own);
  });

  testWidgets('draws no row and no gap for one when no button is passed', (
    tester,
  ) async {
    await tester.pumpWidget(themedHost(_actionModal()));
    final bare = tester.getSize(_card).height;
    expect(find.byType(ModalActionRow), findsNothing);
    await tester.pumpWidget(
      themedHost(_modal(position: StratumMarketingModalPosition.top)),
    );
    expect(
      tester.getRect(_card).bottom -
          tester.getRect(find.text(_description)).bottom,
      40,
    );

    await tester.pumpWidget(themedHost(_actionModal(buttons: _buttons())));
    expect(find.byType(ModalActionRow), findsOneWidget);
    expect(tester.getSize(_card).height, greaterThan(bare));
  });

  testWidgets('draws the actions widget in place of the buttons', (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(
        _actionModal(
          buttons: _buttons(),
          actions: const SizedBox(key: _actionsKey, height: 48),
        ),
      ),
    );

    expect(find.byKey(_actionsKey), findsOneWidget);
    expect(find.byType(ModalActionRow), findsNothing);
    expect(find.byType(StratumButton), findsNothing);
  });

  for (final slot in ['actions', 'content']) {
    testWidgets('gives the $slot widget the full width of the text column', (
      tester,
    ) async {
      const filler = SizedBox(key: _contentKey, height: 48);
      // Tall enough for the tallest look with both a slot and a button.
      _useView(tester, const Size(800, 1200));
      for (final position in StratumMarketingModalPosition.values) {
        for (final graphic in _Graphic.values) {
          final reason = '$position $graphic';
          StratumMarketingModal modal({Widget? content, Widget? actions}) =>
              StratumMarketingModal(
                title: _title,
                description: _description,
                position: position,
                illustration: graphic == _Graphic.illustration
                    ? const SizedBox.expand()
                    : null,
                media: graphic == _Graphic.media
                    ? const SizedBox.expand()
                    : null,
                content: content,
                actions: actions,
                primaryButton: actions == null ? _buttons().$1 : null,
              );
          // The button row takes all the width its column offers.
          await tester.pumpWidget(themedHost(modal()));
          final column = tester.getSize(find.byType(ModalActionRow)).width;

          await tester.pumpWidget(
            themedHost(
              slot == 'actions'
                  ? modal(actions: filler)
                  : modal(content: filler),
            ),
          );

          expect(
            tester.getSize(find.byKey(_contentKey)).width,
            column,
            reason: reason,
          );
          expect(column, greaterThan(200), reason: reason);
        }
      }
    });
  }

  testWidgets('keeps the focus of a button while content comes and goes', (
    tester,
  ) async {
    Future<void> pump({Widget? content}) => tester.pumpWidget(
      themedHost(_actionModal(buttons: _buttons(), content: content)),
    );
    await pump();
    final node = await _focusFirst(tester);

    for (final content in [const SizedBox(height: 48), null]) {
      await pump(content: content);
      await tester.pump();

      expect(FocusManager.instance.primaryFocus, same(node));
    }
  });

  testWidgets('keeps the state of each slot while another comes or goes', (
    tester,
  ) async {
    const content = _Stateful(key: _contentKey);
    const actions = _Stateful(key: _actionsKey);
    State stateOf(Key key) => tester.state(find.byKey(key));

    await tester.pumpWidget(themedHost(_actionModal(actions: actions)));
    final actionsState = stateOf(_actionsKey);
    await tester.pumpWidget(
      themedHost(_actionModal(content: content, actions: actions)),
    );
    expect(stateOf(_actionsKey), same(actionsState));

    final contentState = stateOf(_contentKey);
    await tester.pumpWidget(themedHost(_actionModal(content: content)));
    expect(stateOf(_contentKey), same(contentState));
  });

  testWidgets("runs the button's own handler and stays open", (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: const SizedBox.expand(),
      ),
    );
    unawaited(
      showCenterModal<void>(
        tester.element(find.byType(SizedBox).first),
        builder: (_) =>
            _actionModal(buttons: _buttons(onPrimary: () => presses++)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(_buttonLabels.first));
    await tester.pumpAndSettle();

    expect(presses, 1);
    expect(_card, findsOneWidget);
  });

  testWidgets('target size: every target meets the platform size', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themedHost(_actionModal(buttons: _buttons())));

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

  testWidgets('pointer and drag: a tap runs each button', (tester) async {
    final pressed = <int>[];
    await tester.pumpWidget(
      themedHost(
        _actionModal(
          buttons: _buttons(
            onPrimary: () => pressed.add(0),
            onSecondary: () => pressed.add(1),
            onTertiary: () => pressed.add(2),
          ),
        ),
      ),
    );
    for (final label in _buttonLabels) {
      await tester.tap(find.text(label));
    }

    expect(pressed, [0, 1, 2]);
  });
}
