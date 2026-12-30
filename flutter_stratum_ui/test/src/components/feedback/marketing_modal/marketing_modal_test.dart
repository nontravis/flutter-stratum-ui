import 'dart:async';
import 'dart:ui' show PictureRecorder;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_controls.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions_run.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/illustration_tint.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/media_ground_pictures.dart';
import '../../common/fakes/rendered_pixels.dart';
import '../../display/media/fake_picture.dart';
import '../message_look_helpers.dart';

const _title = 'Try the new editor';
const _description = 'Write faster with shortcuts.';
const _longText =
    'In a perfect world content stays brief, yet when more words are '
    'essential it unfolds like this, one sentence after another, until the '
    'card has to grow to hold every word of it without clipping anything.';

const _iconKey = Key('icon');
const _illustrationKey = Key('illustration');
const _mediaKey = Key('media');
const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _red = Color(0xFFFF0000);
const _shot = Key('shot');
const _contentKey = Key('content');

enum _Graphic { icon, illustration, media }

StratumMarketingModal _modal({
  String description = _description,
  StratumMarketingModalPosition position = StratumMarketingModalPosition.start,
  _Graphic graphic = _Graphic.icon,
  Widget? content,
  ModalLayoutSize? layoutSize,
  ModalLayoutCustomStyle? customStyle,
  VoidCallback? onClose,
  Widget? media,
  StratumModalCloseButtonCustomStyle? closeButtonStyle,
}) => StratumMarketingModal(
  title: _title,
  description: description,
  position: position,
  illustration: graphic == _Graphic.illustration
      ? const SizedBox.expand(key: _illustrationKey)
      : null,
  media: graphic == _Graphic.media
      ? media ?? const SizedBox.expand(key: _mediaKey)
      : null,
  content: content,
  layoutSize: layoutSize,
  customStyle: customStyle,
  onClose: onClose,
  closeButtonStyle: closeButtonStyle,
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
  StratumBottomActionsPosition? position,
  VoidCallback? onClose,
}) => StratumMarketingModal(
  title: _title,
  description: _description,
  content: content,
  primaryButton: buttons.$1,
  secondaryButton: buttons.$2,
  tertiaryButton: buttons.$3,
  actions: actions,
  actionsPosition: position,
  onClose: onClose,
);

StratumMarketingModal _fieldModal(StratumTextInput field) {
  final (primary, secondary, tertiary) = _buttons();
  return StratumMarketingModal(
    title: _title,
    description: _description,
    textInput: field,
    primaryButton: primary,
    secondaryButton: secondary,
    tertiaryButton: tertiary,
  );
}

Finder get _card => find.byType(StratumMarketingModal);
Finder get _close => find.byType(ModalLayoutCloseButton);
Finder get _closeGlyph =>
    find.descendant(of: _close, matching: find.byType(Icon));
Finder get _bulb => find.byIcon(PhosphorIconsFill.lightbulbFilament);

/// The brand circle: the box around the bulb.
Finder get _circle =>
    find.ancestor(of: _bulb, matching: find.byType(ContainerLayout)).first;

Finder _graphicOf(_Graphic graphic) => switch (graphic) {
  _Graphic.icon => _circle,
  _Graphic.illustration => find.byKey(_illustrationKey),
  _Graphic.media => find.byKey(_mediaKey),
};

/// The corner radius of the box [media] draws.
BorderRadiusGeometry? _cornersOf(WidgetTester tester, Finder media) => tester
    .widget<StackLayout>(
      find
          .descendant(
            of: media,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is StackLayout && widget.style?.borderRadius != null,
            ),
          )
          .first,
    )
    .style!
    .borderRadius;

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
    maxWidth: 600,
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
    maxWidth: 800,
    graphicSize: Size(352, 352),
    graphicTop: 0,
    gap: 48,
    textStart: 400,
    textEnd: 48,
    bottom: 0,
  ),
  (StratumMarketingModalPosition.end, _Graphic.icon): _Cell(
    maxWidth: 600,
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
    maxWidth: 800,
    graphicSize: Size(352, 352),
    graphicTop: 0,
    gap: 48,
    textStart: 48,
    textEnd: 400,
    bottom: 0,
  ),
};

/// Each graphic on top: its size, the space above it, under it, below the
/// text, and beside the text.
const Map<_Graphic, (Size, double, double, double, double)> _topCells = {
  _Graphic.icon: (Size(72, 72), 56.0, 40.0, 40.0, 48.0),
  _Graphic.illustration: (Size(256, 194), 48.0, 20.0, 48.0, 48.0),
  _Graphic.media: (Size(400, 250), 0.0, 32.0, 48.0, 48.0),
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

/// Lets the media be read and ends the fade of the close button's look.
Future<void> _settleLook(WidgetTester tester) async {
  await tester.pump();
  await settleMediaGround(tester);
  await tester.pump(const Duration(milliseconds: 300));
}

/// The fills the close button paints.
List<List<Object?>> _closeFills(WidgetTester tester) => paintCalls(
  tester,
  _close,
  #drawRRect,
).where((call) => (call[1]! as Paint).color.a > 0).toList();

/// The close button draws one fill with full corners, both it and the glyph
/// in the look of [tone].
void _expectCloseTone(
  WidgetTester tester,
  MediaTone tone, {
  StratumThemeData? theme,
  String? reason,
}) {
  final look = mediaLookOf(
    tone,
    plateOpacity: (theme ?? fakeTheme).opacity.mediaPlate,
  );
  final fill = _closeFills(tester).single;
  final shape = fill[0]! as RRect;
  expect((fill[1]! as Paint).color, isSameColorAs(look.fill), reason: reason);
  expect(
    shape.tlRadiusX,
    greaterThanOrEqualTo(shape.width / 2),
    reason: reason,
  );
  expect(
    tester.widget<Icon>(_closeGlyph).color,
    isSameColorAs(look.content),
    reason: reason,
  );
}

/// The close button draws no fill and the secondary glyph.
void _expectCloseOffPicture(
  WidgetTester tester, {
  StratumThemeData? theme,
  String? reason,
}) {
  expect(_closeFills(tester), isEmpty, reason: reason);
  expect(
    tester.widget<Icon>(_closeGlyph).color,
    isSameColorAs((theme ?? fakeTheme).color.icon.defaults.secondary),
    reason: reason,
  );
}

/// The colors the secondary and the tertiary button paint and write in.
List<List<Object?>> _exitLooks(WidgetTester tester) => [
  for (final label in _buttonLabels.skip(1))
    [
      ...fillColors(tester, find.widgetWithText(StratumButton, label)),
      tester.widget<Text>(find.text(label)).style?.color,
    ],
];

/// A white picture that paints a new frame for as long as it is shown.
class _Restless extends StatefulWidget {
  const new();

  @override
  State<_Restless> createState() => _RestlessState();
}

class _RestlessState extends State<_Restless>
    with SingleTickerProviderStateMixin {
  late final AnimationController _frames;

  @override
  void initState() {
    super.initState();
    _frames = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _frames.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _frames,
    builder: (_, _) => solidPicture(_white),
  );
}

/// The color of the pixel of [page] at [spot], in its own logical pixels.
Color _pixelAt(RenderedPixels page, Offset spot) {
  final offset = (spot.dy.floor() * page.width + spot.dx.floor()) * 4;
  return Color.fromARGB(
    255,
    page.rgba[offset],
    page.rgba[offset + 1],
    page.rgba[offset + 2],
  );
}

/// [color] as a round line draws it, whose edge blends a little.
Matcher _near(Color color) => isA<Color>()
    .having((c) => c.r, 'red', closeTo(color.r, 0.1))
    .having((c) => c.g, 'green', closeTo(color.g, 0.1))
    .having((c) => c.b, 'blue', closeTo(color.b, 0.1));

/// The labels a screen reader walks, in its own order.
List<String> _readingOrder(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    if (node.label.isNotEmpty) node.label,
];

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

      expect(card.width, 400, reason: reason);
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

  testWidgets('clips media to its box', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final (position, box) in [
      (
        StratumMarketingModalPosition.start,
        const Rect.fromLTWH(0, 0, 352, 352),
      ),
      (StratumMarketingModalPosition.top, const Rect.fromLTWH(0, 0, 400, 250)),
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
        paints..something(
          (method, arguments) => method == #clipRect && arguments.first == box,
        ),
        reason: '$position',
      );
    }
  });

  testWidgets('a picture in the media slot of a card draws no corner of its '
      'own', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final position in StratumMarketingModalPosition.values) {
      for (final media in const <Widget>[
        StratumImage(image: null, semanticLabel: 'Art'),
        StratumVideo(semanticLabel: 'Tour'),
        StratumMediaPreview(
          item: MediaViewerItem.file(
            MediaViewerFile.path('tour.pdf', name: 'tour.pdf'),
          ),
        ),
      ]) {
        await tester.pumpWidget(
          themedHost(
            _modal(position: position, graphic: _Graphic.media, media: media),
          ),
        );

        expect(
          _cornersOf(tester, find.byWidget(media)),
          BorderRadius.zero,
          reason: '$position, $media',
        );
      }
    }
  });

  testWidgets('a corner radius the app sets on the media picture wins', (
    tester,
  ) async {
    const radius = BorderRadius.all(Radius.circular(3));

    await tester.pumpWidget(
      themedHost(
        _modal(
          graphic: _Graphic.media,
          media: const StratumImage(
            image: null,
            semanticLabel: 'Art',
            customStyle: StratumMediaStyle(borderRadius: radius),
          ),
        ),
      ),
    );

    expect(_cornersOf(tester, find.byType(StratumImage)), radius);
  });

  testWidgets('a picture in the content, over the media, or outside a modal '
      'keeps its corners', (tester) async {
    const picture = StratumImage(image: null, semanticLabel: 'Art');

    for (final (reason, child) in [
      ('content', _modal(content: picture)),
      (
        'over the media',
        _modal(
          graphic: _Graphic.media,
          media: const StratumVideo(semanticLabel: 'Tour', child: picture),
        ),
      ),
      ('outside a modal', picture),
    ]) {
      await tester.pumpWidget(themedHost(child));
      final theme = StratumTheme.of(tester.element(find.byType(StratumImage)));

      expect(
        _cornersOf(tester, find.byType(StratumImage)),
        BorderRadius.circular(theme.radius.md),
        reason: reason,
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

    expect(fill, isSameColorAs(dark.background.defaults.normal));
    expect(
      tester.widget<Text>(find.text(_title)).style!.color,
      isSameColorAs(dark.text.defaults.primary),
    );
  });

  testWidgets('casts the shadow of a centered modal', (tester) async {
    await tester.pumpWidget(themedHost(_modal()));
    final theme = StratumTheme.of(tester.element(find.text(_title)));
    final painted = <(int, Offset)>[];

    expect(
      tester.renderObject(_card),
      paints..everything((method, arguments) {
        if (method == #drawRRect) {
          final shape = arguments.first as RRect;
          final color = (arguments.last as Paint).color;
          painted.add((color.toARGB32(), shape.center));
        }
        return true;
      }),
    );
    final surface = tester.getSize(_card).center(Offset.zero);
    expect(
      painted,
      containsAll([
        for (final shadow in theme.shadow.level4)
          (shadow.color.toARGB32(), surface + shadow.offset),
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
          _besideCells[(position, graphic)]?.maxWidth ?? 400,
          reason: reason,
        );

        await tester.pumpWidget(themedHost(SizedBox(width: 360, child: modal)));
        expect(tester.getSize(_card).width, 360, reason: reason);
      }
    }
  });

  testWidgets('takes each size of the modal layout', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final (size, width) in [
      (ModalLayoutSize.medium, 400.0),
      (ModalLayoutSize.large, 600.0),
      (ModalLayoutSize.huge, 800.0),
      (ModalLayoutSize.fillWidth, 1000.0),
    ]) {
      await tester.pumpWidget(themedHost(_modal(layoutSize: size)));

      expect(tester.getSize(_card).width, width, reason: size.name);
      expect(
        tester.widget<Text>(find.text(_title)).textAlign,
        width < 600 ? TextAlign.center : TextAlign.start,
        reason: size.name,
      );
    }

    // Media beside the text shares any width with it in equal parts.
    await tester.pumpWidget(
      themedHost(
        _modal(graphic: _Graphic.media, layoutSize: ModalLayoutSize.fillWidth),
      ),
    );
    expect(
      tester.getSize(find.byKey(_mediaKey)),
      const Size.square((1000 - 48 - 48) / 2),
    );
  });

  testWidgets('keeps the width of its look in a parent that stretches it', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));
    await tester.pumpWidget(
      themedHost(SizedBox(width: 1000, child: _modal(onClose: () {}))),
    );

    final surface = tester.getRect(
      find.descendant(of: _card, matching: find.byType(DecoratedBox)).first,
    );
    expect(surface.width, 600);
    expect(
      surface.right - tester.getCenter(_closeGlyph).dx,
      StratumTheme.of(tester.element(find.text(_title))).space.sm + 18,
    );
  });

  testWidgets('grows with its text beside a picture', (tester) async {
    _useView(tester, const Size(1000, 4000));

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(
          SizedBox(
            width: 800,
            child: _modal(
              graphic: _Graphic.media,
              description: '$_longText $_longText',
            ),
          ),
        ),
      ),
    );

    final height = tester.getSize(_card).height;
    expect(height, greaterThan(352));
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

  testWidgets('text scale: twice the text size shows no overflow and no '
      'clipped text, at a custom width too', (tester) async {
    _useView(tester, const Size(1000, 4000));

    for (final width in [null, 360.0]) {
      for (final graphic in [_Graphic.icon, _Graphic.media]) {
        final reason = '$width $graphic';
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              StratumMarketingModal(
                title: _title,
                description: _longText,
                media: graphic == _Graphic.media
                    ? const SizedBox.expand()
                    : null,
                primaryButton: _buttons().$1,
                secondaryButton: _buttons().$2,
                customStyle: ModalLayoutCustomStyle(
                  surface: WidgetStyle(width: width),
                ),
                onClose: () {},
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull, reason: reason);
        final card = tester.getRect(_card);
        for (final text in [_title, _longText, ..._buttonLabels.take(2)]) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: '$reason $text');
          expect(
            paragraph.size.height,
            greaterThanOrEqualTo(
              paragraph.getMaxIntrinsicHeight(paragraph.size.width),
            ),
            reason: '$reason $text',
          );
          final drawn = tester.getRect(find.text(text));
          expect(card.expandToInclude(drawn), card, reason: '$reason $text');
        }
      }
    }
  });

  testWidgets('contrast and labels: text contrast and labeled tap targets '
      'pass', (tester) async {
    final handle = tester.ensureSemantics();
    // The primary button is not brand filled: the Figma colors of that fill
    // miss the ratio in the light themes, which the button's own tests hold.
    await tester.pumpWidget(
      _pageHost(
        _actionModal(
          buttons: (
            StratumButton(
              label: _buttonLabels[0],
              style: StratumButtonStyle.filled,
              onPressed: () {},
            ),
            _buttons().$2,
            _buttons().$3,
          ),
          onClose: () {},
        ),
        theme: defaultThemeSet.light,
      ),
    );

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
      themedHost(
        _modal(
          customStyle: const ModalLayoutCustomStyle(
            surface: WidgetStyle(backgroundColor: fill),
          ),
        ),
      ),
    );
    final radius = StratumTheme.of(tester.element(find.text(_title))).radius;
    final (color, corner) = _surface(tester);

    expect(color, isSameColorAs(fill));
    expect(corner, radius.cardLarge);
  });

  testWidgets('places the buttons by the actions position', (tester) async {
    for (final position in [null, ...StratumBottomActionsPosition.values]) {
      await tester.pumpWidget(
        themedHost(_actionModal(buttons: _buttons(), position: position)),
      );
      final row = tester.widget<ModalActionRow>(find.byType(ModalActionRow));

      expect(row.primaryLast, isFalse);
      expect(
        row.position,
        position ?? StratumBottomActionsPosition.start,
        reason: '$position',
      );
    }
  });

  testWidgets('spaces the button row under the text and the content', (
    tester,
  ) async {
    await tester.pumpWidget(themedHost(_actionModal(buttons: _buttons())));
    final space = StratumTheme.of(tester.element(find.text(_title))).space;
    Rect rect(Finder finder) => tester.getRect(finder);
    double gapUnder(Finder finder) =>
        rect(find.byType(ModalActionRow)).top - rect(finder).bottom;

    final run = tester.widget<BottomActionsRun>(find.byType(BottomActionsRun));
    expect((run.spacing, run.stackSpacing), (space.md, space.sm));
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
      _useView(tester, const Size(1000, 1200));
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
    await tester.pumpWidget(
      themedHost(_actionModal(buttons: _buttons(), onClose: () {})),
    );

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

  testWidgets('takes the top look when its side look does not fit', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));
    Future<void> pump(StratumMarketingModal modal, double parentWidth) =>
        tester.pumpWidget(
          themedHost(
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: parentWidth),
              child: modal,
            ),
          ),
        );
    TextAlign? align() => tester.widget<Text>(find.text(_longText)).textAlign;

    void expectTopLook(_Graphic graphic, String reason) {
      final (size, top, gap, bottom, inset) = _topCells[graphic]!;
      final card = tester.getRect(_card);
      final art = tester.getRect(_graphicOf(graphic));
      final title = tester.getRect(find.text(_title));
      final description = tester.getRect(find.text(_longText));
      final artWidth = graphic == _Graphic.media ? card.width : size.width;

      expect(art.width, artWidth, reason: reason);
      expect(art.top - card.top, top, reason: reason);
      expect(art.center.dx, card.center.dx, reason: reason);
      expect(title.top - art.bottom, gap, reason: reason);
      expect(title.center.dx, card.center.dx, reason: reason);
      expect(description.left - card.left, inset, reason: reason);
      expect(card.right - description.right, inset, reason: reason);
      expect(card.bottom - description.bottom, bottom, reason: reason);
      expect(align(), TextAlign.center, reason: reason);
    }

    for (final MapEntry(key: (position, graphic), value: cell)
        in _besideCells.entries) {
      final reason = '$position $graphic';
      final modal = _modal(
        position: position,
        graphic: graphic,
        description: _longText,
      );

      await pump(modal, cell.maxWidth);
      final card = tester.getRect(_card);
      expect(
        tester.getRect(find.text(_title)).left - card.left,
        cell.textStart,
        reason: reason,
      );
      expect(align(), TextAlign.start, reason: reason);

      await pump(modal, cell.maxWidth - 1);
      expect(tester.getSize(_card).width, 400, reason: reason);
      expectTopLook(graphic, reason);
    }
  });

  testWidgets('centers unset buttons in the narrow look and keeps a chosen '
      'position', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final chosen in [null, ...StratumBottomActionsPosition.values]) {
      for (final (position, parentWidth, onTop) in [
        (StratumMarketingModalPosition.start, 600.0, false),
        (StratumMarketingModalPosition.end, 600.0, false),
        (StratumMarketingModalPosition.start, 599.0, true),
        (StratumMarketingModalPosition.end, 599.0, true),
        (StratumMarketingModalPosition.top, 1000.0, true),
      ]) {
        await tester.pumpWidget(
          themedHost(
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: parentWidth),
              child: StratumMarketingModal(
                title: _title,
                description: _description,
                position: position,
                primaryButton: _buttons().$1,
                actionsPosition: chosen,
              ),
            ),
          ),
        );

        expect(
          tester.widget<ModalActionRow>(find.byType(ModalActionRow)).position,
          chosen ??
              (onTop
                  ? StratumBottomActionsPosition.center
                  : StratumBottomActionsPosition.start),
          reason: '$chosen $position $parentWidth',
        );
      }
    }
  });

  testWidgets('keeps the text of its fields when it changes look', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));

    for (final (position, graphic) in _besideCells.keys) {
      Future<State> stateAt(double parentWidth) async {
        await tester.pumpWidget(
          themedHost(
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: parentWidth),
              child: _modal(
                position: position,
                graphic: graphic,
                content: const _Stateful(key: _contentKey),
              ),
            ),
          ),
        );
        return tester.state(find.byKey(_contentKey));
      }

      await tester.pumpWidget(const SizedBox.shrink());
      final wide = await stateAt(900);
      final reason = '$position $graphic';

      expect(await stateAt(320), same(wide), reason: reason);
      expect(await stateAt(900), same(wide), reason: reason);
    }
  });

  testWidgets('fits a 320 px parent at twice the text size with no overflow', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 4000));

    for (final position in StratumMarketingModalPosition.values) {
      for (final graphic in _Graphic.values) {
        final reason = '$position $graphic';
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              SizedBox(
                width: 320,
                child: StratumMarketingModal(
                  title: _title,
                  description: _longText,
                  position: position,
                  illustration: graphic == _Graphic.illustration
                      ? const SizedBox.expand()
                      : null,
                  media: graphic == _Graphic.media
                      ? const SizedBox.expand()
                      : null,
                  content: const SizedBox(height: 48),
                  primaryButton: _buttons().$1,
                  secondaryButton: _buttons().$2,
                  tertiaryButton: _buttons().$3,
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull, reason: reason);
        expect(tester.getSize(_card).width, 320, reason: reason);
      }
    }
  });

  testWidgets('takes the top look when its custom style narrows it', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));

    for (final (name, style) in [
      ('width', const WidgetStyle(width: 320)),
      ('max width', const WidgetStyle(maxWidth: 320)),
      ('margin', const WidgetStyle(margin: EdgeInsets.all(340))),
    ]) {
      await tester.pumpWidget(
        themedHost(
          _modal(
            graphic: _Graphic.media,
            customStyle: ModalLayoutCustomStyle(surface: style),
          ),
        ),
      );

      final title = tester.getRect(find.text(_title));
      expect(
        title.top - tester.getRect(find.byKey(_mediaKey)).bottom,
        32,
        reason: name,
      );
      expect(title.width, greaterThan(0), reason: name);
    }
  });

  testWidgets('keeps the state of its graphic when it changes look', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));
    const graphic = _Stateful(key: _mediaKey);

    for (final (position, slot) in [
      for (final position in [
        StratumMarketingModalPosition.start,
        StratumMarketingModalPosition.end,
      ])
        for (final slot in _Graphic.values) (position, slot),
    ]) {
      Future<State> stateAt(double parentWidth) async {
        await tester.pumpWidget(
          themedHost(
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: parentWidth),
              child: StratumMarketingModal(
                title: _title,
                description: _description,
                position: position,
                icon: slot == _Graphic.icon ? graphic : null,
                illustration: slot == _Graphic.illustration ? graphic : null,
                media: slot == _Graphic.media ? graphic : null,
              ),
            ),
          ),
        );
        return tester.state(find.byKey(_mediaKey));
      }

      await tester.pumpWidget(const SizedBox.shrink());
      final wide = await stateAt(900);
      final reason = '$position $slot';

      expect(await stateAt(320), same(wide), reason: reason);
      expect(await stateAt(900), same(wide), reason: reason);
    }
  });

  testWidgets('keeps the focus of a button when it changes look', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));
    Future<void> pump(double parentWidth) => tester.pumpWidget(
      themedHost(
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: parentWidth),
          child: _actionModal(buttons: _buttons()),
        ),
      ),
    );
    await pump(900);
    final node = await _focusFirst(tester);

    for (final width in [320.0, 900.0]) {
      await pump(width);
      await tester.pump();

      expect(FocusManager.instance.primaryFocus, same(node), reason: '$width');
    }
  });

  testWidgets(
    'draws a custom style width past the greatest width of its look',
    (tester) async {
      _useView(tester, const Size(1200, 2000));

      for (final (name, graphic, style, width, align) in [
        (
          'top look',
          _Graphic.media,
          const WidgetStyle(width: 700),
          700.0,
          TextAlign.center,
        ),
        (
          'side look',
          _Graphic.icon,
          const WidgetStyle(width: 1000),
          1000.0,
          TextAlign.start,
        ),
        (
          'window size override',
          _Graphic.media,
          const WidgetStyle().at(watch: const WidgetStyle(width: 700)),
          700.0,
          TextAlign.center,
        ),
        (
          'max width',
          _Graphic.media,
          const WidgetStyle(width: 700, maxWidth: 600),
          600.0,
          TextAlign.center,
        ),
      ]) {
        await tester.pumpWidget(
          themedHost(
            _modal(
              graphic: graphic,
              customStyle: ModalLayoutCustomStyle(surface: style),
            ),
          ),
        );

        expect(tester.getSize(_card).width, width, reason: name);
        expect(
          tester.widget<Text>(find.text(_title)).textAlign,
          align,
          reason: name,
        );
      }
    },
  );

  testWidgets("keeps the field's label, error, and submit action", (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final submitted = <String>[];
    await tester.pumpWidget(
      themedHost(
        _fieldModal(
          StratumTextInput(
            label: 'Email',
            errorText: 'Enter an address',
            onSubmitted: submitted.add,
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(label: 'Email', hint: 'Enter an address', isTextField: true),
    );
    expect(find.text(_buttonLabels.first), findsOneWidget);
    expect(find.text(_buttonLabels[1]), findsNothing);

    await tester.enterText(find.byType(EditableText), 'me@example.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, ['me@example.com']);
    handle.dispose();
  });

  testWidgets('draws the field as tall as the large button unless it sets a '
      'size', (tester) async {
    double boxHeight() => tester
        .getSize(
          find.descendant(
            of: find.byType(StratumTextInput),
            matching: find.byType(StratumFocusBorder),
          ),
        )
        .height;

    await tester.pumpWidget(themedHost(_fieldModal(const StratumTextInput())));
    await tester.pumpAndSettle();
    final (_, _, buttonHeight) = _lookOf(tester, _buttonLabels.first);
    expect(boxHeight(), buttonHeight);

    await tester.pumpWidget(
      themedHost(_fieldModal(const StratumTextInput(size: WidgetSize.small))),
    );
    await tester.pumpAndSettle();
    expect(boxHeight(), lessThan(buttonHeight));
  });

  testWidgets(
    'draws the actions widget in place of the buttons and the field',
    (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumMarketingModal(
            title: _title,
            description: _description,
            textInput: StratumTextInput(),
            actions: SizedBox(key: _actionsKey, height: 20),
          ),
        ),
      );

      expect(find.byKey(_actionsKey), findsOneWidget);
      expect(find.byType(StratumTextInput), findsNothing);
      expect(find.byType(ModalActionRow), findsNothing);
    },
  );

  testWidgets('keeps the primary button while the text input comes and goes', (
    tester,
  ) async {
    final buttons = _buttons();
    Future<void> pump({StratumTextInput? field}) => tester.pumpWidget(
      themedHost(
        StratumMarketingModal(
          title: _title,
          description: _description,
          textInput: field,
          primaryButton: buttons.$1,
          secondaryButton: buttons.$2,
          tertiaryButton: buttons.$3,
        ),
      ),
    );
    final primary = find.widgetWithText(StratumButton, _buttonLabels.first);

    await pump();
    final state = tester.state(primary);
    await pump(field: const StratumTextInput());
    expect(find.byType(StratumTextInput), findsOneWidget);
    expect(find.text(_buttonLabels[1]), findsNothing);
    expect(find.text(_buttonLabels[2]), findsNothing);
    expect(tester.state(primary), same(state));

    await pump();
    expect(find.byType(StratumTextInput), findsNothing);
    expect(find.text(_buttonLabels[1]), findsOneWidget);
    expect(find.text(_buttonLabels[2]), findsOneWidget);
    expect(tester.state(primary), same(state));
  });

  testWidgets('shows a close button only with a handler', (tester) async {
    await tester.pumpWidget(themedHost(_modal()));
    expect(_close, findsNothing);

    await tester.pumpWidget(themedHost(_modal(onClose: () {})));
    expect(_close, findsOneWidget);
  });

  testWidgets('moves focus to the next control, else the one before, then runs '
      'the handler', (tester) async {
    for (final (hasNext, expected) in [(true, 'After'), (false, 'Before')]) {
      final focusedAtClose = <String?>[];
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!hasNext) StratumButton(label: 'Before', onPressed: () {}),
              _actionModal(
                buttons: _buttons(),
                onClose: () => focusedAtClose.add(focusedPart()),
              ),
              if (hasNext) StratumButton(label: 'After', onPressed: () {}),
            ],
          ),
        ),
      );
      await tabUntil(tester, 'close');

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(focusedAtClose, [expected]);
    }
  });

  testWidgets('stays on screen until the app removes it', (tester) async {
    var closes = 0;
    await tester.pumpWidget(themedHost(_modal(onClose: () => closes++)));

    await tester.tap(_close);
    await tester.pumpAndSettle();

    expect(closes, 1);
    expect(_close, findsOneWidget);
  });

  testWidgets('takes the look of the picture only where the button lies on '
      'it', (tester) async {
    _useView(tester, const Size(1000, 2000));

    Future<void> expectLook(
      StratumMarketingModalPosition position,
      _Graphic graphic, {
      required bool onPicture,
      double parentWidth = 1000,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        themedHost(
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: parentWidth),
            child: _modal(
              position: position,
              graphic: graphic,
              media: solidPicture(_white),
              onClose: () {},
            ),
          ),
        ),
      );
      await _settleLook(tester);
      final reason = '$position $graphic $parentWidth';
      onPicture
          ? _expectCloseTone(tester, MediaTone.faint, reason: reason)
          : _expectCloseOffPicture(tester, reason: reason);
    }

    for (final position in StratumMarketingModalPosition.values) {
      for (final graphic in _Graphic.values) {
        await expectLook(
          position,
          graphic,
          onPicture:
              graphic == _Graphic.media &&
              position != StratumMarketingModalPosition.start,
        );
      }
    }
    await expectLook(
      StratumMarketingModalPosition.start,
      _Graphic.media,
      onPicture: true,
      parentWidth: 500,
    );
  });

  testWidgets('in a parent too short for it, its close button leaves the look '
      'as the media scrolls away', (tester) async {
    await tester.pumpWidget(
      themedHost(
        SizedBox(
          width: 400,
          height: 260,
          child: _modal(
            description: _longText * 2,
            graphic: _Graphic.media,
            position: StratumMarketingModalPosition.top,
            media: solidPicture(_white),
            onClose: () {},
          ),
        ),
      ),
    );
    await _settleLook(tester);
    _expectCloseTone(tester, MediaTone.faint);

    final scroll = tester
        .state<ScrollableState>(
          find.descendant(of: _card, matching: find.byType(Scrollable)).first,
        )
        .position;
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pumpAndSettle();

    _expectCloseOffPicture(tester);
  });

  testWidgets('over dark media, and over media that never settles, the close '
      'button is in the strong look', (tester) async {
    _useView(tester, const Size(1000, 2000));
    Widget card(Widget media) => themedHost(
      _modal(
        position: StratumMarketingModalPosition.top,
        graphic: _Graphic.media,
        media: media,
        onClose: () {},
      ),
    );

    await tester.pumpWidget(card(solidPicture(_black)));
    await _settleLook(tester);
    _expectCloseTone(tester, MediaTone.strong, reason: 'black');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(card(const _Restless()));
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    _expectCloseTone(tester, MediaTone.strong, reason: 'never settles');
  });

  testWidgets('while the media loads, and once it fails, the close button is '
      'in the strong look', (tester) async {
    _useView(tester, const Size(1000, 2000));
    final theme = defaultThemeSet.light;
    Widget none(BuildContext _, Object _, StackTrace? _) =>
        const SizedBox.shrink();

    for (final (reason, media) in [
      (
        'a loading StratumImage',
        StratumImage(image: PendingPicture(), semanticLabel: 'Art'),
      ),
      (
        'a failed StratumImage',
        const StratumImage(image: BrokenPicture(), semanticLabel: 'Art'),
      ),
      ('a loading Image', Image(image: PendingPicture(), errorBuilder: none)),
      (
        'a failed Image',
        Image(image: const BrokenPicture(), errorBuilder: none),
      ),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        themedHost(
          _modal(
            position: StratumMarketingModalPosition.top,
            graphic: _Graphic.media,
            media: media,
            onClose: () {},
          ),
          theme: theme,
        ),
      );
      await _settleLook(tester);

      _expectCloseTone(tester, MediaTone.strong, theme: theme, reason: reason);
    }
  });

  testWidgets(
    'a white Image with rounded corners gives the faint look in a narrow card',
    (tester) async {
      _useView(tester, const Size(1000, 2000));
      final recorder = PictureRecorder();
      const area = Rect.fromLTWH(0, 0, 320, 200);
      Canvas(recorder).drawRect(area, Paint()..color = _white);
      final drawn = recorder.endRecording();
      final picture = ReadyPicture(
        (await tester.runAsync(() => drawn.toImage(320, 200)))!,
      );
      drawn.dispose();
      final theme = defaultThemeSet.light;

      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 360,
            child: _modal(
              graphic: _Graphic.media,
              media: StratumImage(image: picture, semanticLabel: 'Art'),
              onClose: () {},
            ),
          ),
          theme: theme,
        ),
      );
      await _settleLook(tester);

      _expectCloseTone(tester, MediaTone.faint, theme: theme);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets("the card's own action buttons keep their look beside media", (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));
    final (primary, secondary, tertiary) = _buttons();
    Widget card(Widget? media) => themedHost(
      StratumMarketingModal(
        title: _title,
        description: _description,
        media: media,
        primaryButton: primary,
        secondaryButton: secondary,
        tertiaryButton: tertiary,
        onClose: () {},
      ),
      theme: defaultThemeSet.light,
    );
    await tester.pumpWidget(card(null));
    final plain = _exitLooks(tester);

    for (final color in [_white, _black]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(card(solidPicture(color)));
      await _settleLook(tester);

      expect(_exitLooks(tester), plain, reason: '$color');
    }
  });

  testWidgets("a card on an app's ground keeps its own looks", (tester) async {
    _useView(tester, const Size(1000, 2000));
    final theme = defaultThemeSet.light;
    final (primary, secondary, tertiary) = _buttons();
    Widget card(Widget? media) => StratumMarketingModal(
      title: _title,
      description: _description,
      position: StratumMarketingModalPosition.top,
      media: media,
      primaryButton: primary,
      secondaryButton: secondary,
      tertiaryButton: tertiary,
      onClose: () {},
    );
    Widget onGround(Widget child) => themedHost(
      SizedBox(
        width: 700,
        height: 900,
        child: MediaGround(
          media: solidPicture(_black),
          child: Center(child: child),
        ),
      ),
      theme: theme,
    );
    await tester.pumpWidget(themedHost(card(null), theme: theme));
    final plain = _exitLooks(tester);

    await tester.pumpWidget(onGround(card(null)));
    await _settleLook(tester);

    expect(_exitLooks(tester), plain);
    _expectCloseOffPicture(tester, theme: theme);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(onGround(card(solidPicture(_white))));
    await _settleLook(tester);

    expect(_exitLooks(tester), plain);
    _expectCloseTone(tester, MediaTone.faint, theme: theme);
  });

  testWidgets('a closeButtonStyle color wins over the look, and applies with '
      'no picture too', (tester) async {
    _useView(tester, const Size(1000, 2000));
    const seeThrough = Color(0x80FF0000);
    final off = fakeTheme.color.icon.defaults.secondary;

    for (final (graphic, fill, glyph) in [
      (_Graphic.media, _red, off),
      (_Graphic.media, seeThrough, _black),
      (_Graphic.icon, _red, off),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        themedHost(
          _modal(
            position: StratumMarketingModalPosition.top,
            graphic: graphic,
            media: solidPicture(_white),
            closeButtonStyle: StratumModalCloseButtonCustomStyle(
              background: fill,
            ),
            onClose: () {},
          ),
        ),
      );
      await _settleLook(tester);

      expect(
        (_closeFills(tester).single[1]! as Paint).color,
        isSameColorAs(fill),
        reason: '$graphic, $fill',
      );
      expect(
        tester.widget<Icon>(_closeGlyph).color,
        isSameColorAs(glyph),
        reason: '$graphic, $fill',
      );
    }
  });

  testWidgets("over media the caller's own corners are drawn", (tester) async {
    _useView(tester, const Size(1000, 2000));

    await tester.pumpWidget(
      themedHost(
        _modal(
          position: StratumMarketingModalPosition.top,
          graphic: _Graphic.media,
          media: solidPicture(_white),
          closeButtonStyle: const StratumModalCloseButtonCustomStyle(
            borderRadius: BorderRadius.all(Radius.circular(3)),
          ),
          onClose: () {},
        ),
      ),
    );
    await _settleLook(tester);

    expect((_closeFills(tester).single[0]! as RRect).tlRadiusX, 3);
  });

  testWidgets('contrast in every theme: over media the close glyph holds 4.5:1 '
      'on a white, a black, and a half white, half black picture', (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));
    final pictures = {
      'white': solidPicture(_white),
      'black': solidPicture(_black),
      // The colors meet under the middle of the button, 30 px from the end.
      'half white, half black': const Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 370, child: ColoredBox(color: _white)),
          Expanded(flex: 30, child: ColoredBox(color: _black)),
        ],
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
      for (final MapEntry(key: name, value: media) in pictures.entries) {
        final reason = '$name, theme $index';
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          themedHost(
            RepaintBoundary(
              key: _shot,
              child: _modal(
                position: StratumMarketingModalPosition.top,
                graphic: _Graphic.media,
                media: media,
                onClose: () {},
              ),
            ),
            theme: theme,
          ),
        );
        await _settleLook(tester);

        final box = tester.getRect(
          find.descendant(
            of: _close,
            matching: find.byType(StratumFocusBorder),
          ),
        );
        // The glyph's soft edge spills a pixel past its box.
        final glyphBox = tester.getRect(_closeGlyph).inflate(1);
        final glyph = tester.widget<Icon>(_closeGlyph).color!;
        final origin = tester.getTopLeft(find.byKey(_shot));
        final page = await pixelsOf(tester, find.byKey(_shot));
        final ratios = [
          for (var y = box.top + 0.5; y < box.bottom; y++)
            for (var x = box.left + 0.5; x < box.right; x++)
              if (!glyphBox.contains(Offset(x, y)) &&
                  (Offset(x, y) - box.center).distance < box.width / 2 - 2)
                contrastRatio(glyph, _pixelAt(page, Offset(x, y) - origin)),
        ];
        expect(ratios, isNotEmpty, reason: reason);
        expect(ratios, everyElement(greaterThanOrEqualTo(4.5)), reason: reason);
      }
    }
  });

  testWidgets('keyboard and focus: over media the focused close button shows '
      'two ring lines', (tester) async {
    _useView(tester, const Size(1000, 2000));
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );

    await tester.pumpWidget(
      themedHost(
        RepaintBoundary(
          key: _shot,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: _modal(
              position: StratumMarketingModalPosition.top,
              graphic: _Graphic.media,
              media: solidPicture(_red),
              onClose: () {},
            ),
          ),
        ),
        theme: defaultThemeSet.light,
      ),
    );
    await _settleLook(tester);
    final ring = find.descendant(
      of: _close,
      matching: find.byType(StratumFocusBorder),
    );
    Focus.of(tester.element(ring)).requestFocus();
    await tester.pumpAndSettle();

    // The default theme's outside ring: a gap of 2, then 3 px a line.
    final box = tester.getRect(ring);
    final origin = tester.getTopLeft(find.byKey(_shot));
    final page = await pixelsOf(tester, find.byKey(_shot));
    for (final (side, start, step) in [
      ('left', box.centerLeft, const Offset(-1, 0)),
      ('top', box.topCenter, const Offset(0, -1)),
      ('right', box.centerRight, const Offset(1, 0)),
      ('bottom', box.bottomCenter, const Offset(0, 1)),
    ]) {
      expect(
        [
          for (var i = 2; i < 8; i++)
            _pixelAt(page, start + step * (i + 0.5) - origin),
        ],
        [
          for (var i = 0; i < 3; i++) _near(_white),
          for (var i = 0; i < 3; i++) _near(_black),
        ],
        reason: side,
      );
    }
  });

  testWidgets("a blinking caret in the card's field starts no new reading", (
    tester,
  ) async {
    _useView(tester, const Size(1000, 2000));
    final (primary, _, _) = _buttons();
    await tester.pumpWidget(
      themedHost(
        StratumMarketingModal(
          title: _title,
          description: _description,
          position: StratumMarketingModalPosition.top,
          media: solidPicture(_white),
          textInput: const StratumTextInput(label: 'Email'),
          primaryButton: primary,
          onClose: () {},
        ),
      ),
    );
    await _settleLook(tester);
    int readCount() => tester
        .widget<MediaGroundPicture>(find.byType(MediaGroundPicture))
        .link
        .readCount;
    expect(readCount(), 1);

    await tester.tap(find.byType(EditableText));
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settleMediaGround(tester);

    expect(readCount(), 1);
  });

  testWidgets('the media keeps its state when the card narrows to the top '
      'look', (tester) async {
    _useView(tester, const Size(1000, 2000));
    Widget card(double width) => themedHost(
      SizedBox(
        width: width,
        child: _modal(
          graphic: _Graphic.media,
          media: const _Stateful(key: _mediaKey),
          onClose: () {},
        ),
      ),
    );
    await tester.pumpWidget(card(1000));
    final state = tester.state(find.byKey(_mediaKey));

    await tester.pumpWidget(card(500));

    expect(tester.state(find.byKey(_mediaKey)), same(state));
  });

  testWidgets('sits at the top end in right-to-left text', (tester) async {
    _useView(tester, const Size(1000, 2000));

    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themedHost(_modal(onClose: () {}), textDirection: direction),
      );
      final card = tester.getRect(_card);
      final glyph = tester.getCenter(_closeGlyph);
      final theme = StratumTheme.of(tester.element(find.text(_title)));
      // Half of the medium button's 36 px box.
      final inset = theme.space.sm + 18;

      expect(glyph.dy - card.top, inset, reason: '$direction');
      expect(
        direction == TextDirection.ltr
            ? card.right - glyph.dx
            : glyph.dx - card.left,
        inset,
        reason: '$direction',
      );
    }
  });

  testWidgets('keeps the button inside a card with a margin', (tester) async {
    _useView(tester, const Size(1000, 2000));
    await tester.pumpWidget(
      themedHost(
        _modal(
          onClose: () {},
          customStyle: const ModalLayoutCustomStyle(
            surface: WidgetStyle(margin: EdgeInsets.only(top: 20, right: 30)),
          ),
        ),
      ),
    );
    final outer = tester.getRect(_card);
    final glyph = tester.getCenter(_closeGlyph);
    final inset =
        StratumTheme.of(tester.element(find.text(_title))).space.sm + 18;

    expect(glyph.dy - outer.top, inset + 20);
    expect(outer.right - glyph.dx, inset + 30);
  });

  testWidgets('tabs to the close button after content with its own order', (
    tester,
  ) async {
    await tester.pumpWidget(
      keyboardHost(
        StratumMarketingModal(
          title: _title,
          description: _description,
          content: FocusTraversalOrder(
            order: const NumericFocusOrder(5),
            child: StratumButton(label: 'Terms', onPressed: () {}),
          ),
          primaryButton: _buttons().$1,
          onClose: () {},
        ),
      ),
    );

    expect(await tabStops(tester, 3), ['Terms', _buttonLabels.first, 'close']);
  });

  testWidgets("draws the close button in the card's own theme mode", (
    tester,
  ) async {
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: StratumMarketingModal(
              title: _title,
              description: _description,
              themeMode: ThemeMode.dark,
              onClose: () {},
            ),
          ),
        ),
      ),
    );

    expect(
      tester.widget<Icon>(_closeGlyph).color,
      isSameColorAs(defaultThemeSet.dark!.color.icon.defaults.secondary),
    );
  });

  testWidgets('hides the close button when told so', (tester) async {
    await tester.pumpWidget(
      themedHost(
        StratumMarketingModal(
          title: _title,
          description: _description,
          showClose: false,
          onClose: () {},
        ),
      ),
    );

    expect(_close, findsNothing);
  });

  testWidgets('keyboard and focus: Tab reaches the close button after the '
      'buttons and changes its look', (tester) async {
    await tester.pumpWidget(
      keyboardHost(_actionModal(buttons: _buttons(), onClose: () {})),
    );
    List<Color> rings() => [
      for (final ring in borderRings(tester, _close))
        if (ring.color.a > 0) ring.color,
    ];
    final idle = rings();

    expect(await tabStops(tester, 4), [..._buttonLabels, 'close']);
    await tester.pumpAndSettle();
    expect(rings(), isNot(idle));
  });

  testWidgets('mouse cursor: the close button shows the cursor a plain tap '
      'surface shows', (tester) async {
    final plain = await plainInkWellCursor(tester, themedHost);

    await tester.pumpWidget(
      themedHost(withCursorSentinel(_modal(onClose: () {}))),
    );

    expect(await cursorAt(tester, tester.getCenter(_closeGlyph)), plain);
  });

  testWidgets('screen reader: title (header), description, content, then '
      'controls, in that order; a labeled icon and illustration add no node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final graphic = Semantics(
      label: 'Sparkles',
      child: const SizedBox.expand(),
    );
    final (primary, secondary, tertiary) = _buttons();

    for (final (icon, illustration) in [(graphic, null), (null, graphic)]) {
      await tester.pumpWidget(
        keyboardHost(
          StratumMarketingModal(
            title: _title,
            description: _description,
            icon: icon,
            illustration: illustration,
            content: const Text('Offer ends Friday.'),
            primaryButton: primary,
            secondaryButton: secondary,
            tertiaryButton: tertiary,
          ),
        ),
      );

      expect(_readingOrder(tester), [
        _title,
        _description,
        'Offer ends Friday.',
        ..._buttonLabels,
      ]);
      expect(
        tester.getSemantics(find.text(_title)),
        matchesSemantics(label: _title, isHeader: true),
      );
    }
    handle.dispose();
  });

  testWidgets('puts the primary button on top of a stack or column', (
    tester,
  ) async {
    for (final (position, width) in [
      (StratumBottomActionsPosition.horizontal, 300.0),
      (StratumBottomActionsPosition.vertical, 800.0),
    ]) {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: width,
            child: _actionModal(buttons: _buttons(), position: position),
          ),
        ),
      );

      final tops = [
        for (final label in _buttonLabels)
          tester.getRect(find.widgetWithText(StratumButton, label)).top,
      ];
      expect(tops[1], greaterThan(tops[0]), reason: position.name);
      expect(tops[2], greaterThan(tops[1]), reason: position.name);
    }
  });

  testWidgets('screen reader: wrapped buttons beside side media read row by '
      'row', (tester) async {
    _useView(tester, const Size(1200, 900));
    final handle = tester.ensureSemantics();
    final (primary, secondary, tertiary) = _buttons();

    await tester.pumpWidget(
      keyboardHost(
        StratumMarketingModal(
          title: _title,
          description: _description,
          media: Semantics(
            label: 'The new editor',
            child: const SizedBox.expand(),
          ),
          content: const Text('Offer ends Friday.'),
          primaryButton: primary,
          secondaryButton: secondary,
          tertiaryButton: tertiary,
        ),
      ),
    );

    Rect rect(String label) =>
        tester.getRect(find.widgetWithText(StratumButton, label));
    expect(rect(_buttonLabels[1]).top, rect(_buttonLabels[0]).top);
    expect(rect(_buttonLabels[2]).top, greaterThan(rect(_buttonLabels[0]).top));
    expect(_readingOrder(tester).where((label) => label != 'The new editor'), [
      _title,
      _description,
      'Offer ends Friday.',
      ..._buttonLabels,
    ]);
    handle.dispose();
  });

  testWidgets('screen reader: the close button reads last with media at each '
      'position', (tester) async {
    _useView(tester, const Size(1200, 900));
    final handle = tester.ensureSemantics();
    final (primary, secondary, tertiary) = _buttons();

    for (final position in StratumMarketingModalPosition.values) {
      // Only a host with a text direction orders by place, as an app does.
      await tester.pumpWidget(
        keyboardHost(
          StratumMarketingModal(
            title: _title,
            description: _description,
            position: position,
            media: Semantics(
              label: 'The new editor',
              child: const SizedBox.expand(),
            ),
            content: const Text('Offer ends Friday.'),
            primaryButton: primary,
            secondaryButton: secondary,
            tertiaryButton: tertiary,
            onClose: () {},
          ),
        ),
      );

      // Where the picture falls follows its own place on the card.
      expect(
        _readingOrder(tester).where((label) => label != 'The new editor'),
        [_title, _description, 'Offer ends Friday.', ..._buttonLabels, 'Close'],
        reason: '$position',
      );
    }
    handle.dispose();
  });

  testWidgets('reads the picture as its own widget says', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themedHost(
        StratumMarketingModal(
          title: _title,
          description: _description,
          media: Semantics(
            label: 'The new editor',
            image: true,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('The new editor')),
      matchesSemantics(label: 'The new editor', isImage: true),
    );
    handle.dispose();
  });

  testWidgets('takes no focus and says nothing when it appears', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final announced = announceRecorder(tester);
    Widget page({required bool offered}) => keyboardHost(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumButton(label: 'Before', onPressed: () {}),
          if (offered) _actionModal(buttons: _buttons(), onClose: () {}),
        ],
      ),
    );
    await tester.pumpWidget(page(offered: false));
    await tabUntil(tester, 'Before');

    await tester.pumpWidget(page(offered: true));
    await tester.pumpAndSettle();

    expect(focusedPart(), 'Before');
    expect(announced, isEmpty);
    expect(
      find.semantics.byPredicate((node) => node.flagsCollection.isLiveRegion),
      findsNothing,
    );
    handle.dispose();
  });

  testWidgets('lets the page behind it work', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      themedHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StratumButton(label: 'Page action', onPressed: () => taps++),
            _modal(onClose: () {}),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Page action'));

    expect(taps, 1);
  });

  testWidgets('runs no motion of its own', (tester) async {
    await tester.pumpWidget(themedHost(const SizedBox.shrink()));

    await tester.pumpWidget(
      themedHost(_actionModal(buttons: _buttons(), onClose: () {})),
    );
    await tester.pump();

    expect(tester.hasRunningAnimations, isFalse);
  });
}
