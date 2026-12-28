import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/animations/page_transition.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/card_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_end.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_plate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_underline.dart';
import 'package:flutter_stratum_ui/src/components/control/link/linkified_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';
import '../fakes/media_ground_pictures.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _red = Color(0xFFFF0000);

/// Dark enough for the strong look, light enough to show how strong it is.
const _darkGray = Color(0xFF3C3C3C);

/// The lightest gray the faint look is checked over.
const _midGray = Color(0xFF808080);

/// The text and icon color of the page around the picture.
const _pageInk = Color(0xFF112233);

const _shot = Key('shot');
const _groundSide = 240.0;

/// The default theme's `radius.md`.
const _radius = 10.0;
const _fast = Duration(milliseconds: 100);

/// A glyph that draws nothing, so every pixel of a button is its fill.
const _blank = IconData(0x20);
const _glyph = IconData(0x41);

StratumThemeData get _light => defaultThemeSet.light;

/// The package default with [yaml] laid over it.
StratumThemeData _themeWith(String yaml) => StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: const StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: defaultThemeSource,
    ),
    layers: [
      StratumThemeSource(
        id: 'app',
        folder: 'themes/app',
        yaml:
            r'$schema: stratum-theme/v2.11.0'
            '\n$yaml',
      ),
    ],
  ),
).light;

StratumThemeData _plateOpacity(double opacity) =>
    _themeWith('opacity:\n  light:\n    media-plate: $opacity');

/// [child] in the middle of a ground on [picture], or on the bare picture.
Widget _scene(
  Widget child, {
  required Widget picture,
  StratumThemeData? theme,
  bool onGround = true,
  bool reducedMotion = false,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) => themedHost(
  theme: theme ?? _light,
  textDirection: direction,
  MediaQuery(
    data: MediaQueryData(
      disableAnimations: reducedMotion,
      textScaler: TextScaler.linear(textScale),
    ),
    child: DefaultTextStyle(
      style: const TextStyle(color: _pageInk, fontSize: 14),
      child: IconTheme(
        data: const IconThemeData(color: _pageInk),
        child: RepaintBoundary(
          key: _shot,
          child: SizedBox.square(
            dimension: _groundSide,
            child: onGround
                ? MediaGround(
                    media: picture,
                    child: Center(child: child),
                  )
                : Stack(
                    children: [
                      Positioned.fill(child: picture),
                      Center(child: child),
                    ],
                  ),
          ),
        ),
      ),
    ),
  ),
);

Future<void> _show(WidgetTester tester, Widget scene) async {
  await tester.pumpWidget(scene);
  await settleMediaGround(tester);
  await tester.pumpAndSettle();
}

Future<ByteData> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  }))!;
}

/// The drawn color of each whole pixel in [box].
Future<List<Color>> _colorsIn(WidgetTester tester, Rect box) async {
  final bytes = await _pixels(tester);
  final local = box.shift(-tester.getTopLeft(find.byKey(_shot)));
  return [
    for (var y = local.top.ceil(); y < local.bottom.floor(); y++)
      for (var x = local.left.ceil(); x < local.right.floor(); x++)
        () {
          final offset = (y * _groundSide.toInt() + x) * 4;
          return Color.fromARGB(
            255,
            bytes.getUint8(offset),
            bytes.getUint8(offset + 1),
            bytes.getUint8(offset + 2),
          );
        }(),
  ];
}

/// The gray level drawn at [spot].
Future<int> _grayAt(WidgetTester tester, Offset spot) async {
  final pixel = Rect.fromLTWH(
    spot.dx.floorToDouble(),
    spot.dy.floorToDouble(),
    1,
    1,
  );
  return ((await _colorsIn(tester, pixel)).single.r * 255).round();
}

final Finder _plate = find.byType(MediaPlate).first;

/// The fill box the plate paints, the outermost one in it.
Finder get _plateBox =>
    find.descendant(of: _plate, matching: find.byType(DecoratedBox)).first;

StyleDecoration _decoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_plateBox).decoration as StyleDecoration;

Color _textColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

/// The color the glyph [icon] draws in, inherited or its own.
Color _iconColor(WidgetTester tester, IconData icon) => tester
    .renderObject<RenderParagraph>(
      find.descendant(
        of: find.byIcon(icon).first,
        matching: find.byType(RichText),
      ),
    )
    .text
    .style!
    .color!;

double _ratio(Color a, Color b) {
  final (first, second) = (a.computeLuminance(), b.computeLuminance());
  return first > second
      ? (first + 0.05) / (second + 0.05)
      : (second + 0.05) / (first + 0.05);
}

/// A text whose recipe names no color.
class _BareRecipe extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) =>
      Text('recipe', style: StratumTextStyle.body.s14.build(context));
}

/// [around] with a text in it whose style is built above all of it, as an app
/// writes both in one build.
class _StyledAbove extends StatelessWidget {
  const new(this.around, {this.text = 'above'});

  final Widget Function(Widget text) around;
  final String text;

  @override
  Widget build(BuildContext context) => around(
    Text(text, style: StratumTextStyle.body.s14.medium.build(context)),
  );
}

/// [around] with a text in it whose style is built right above it, in a plate
/// that holds this.
class _StyledIn extends StatelessWidget {
  const new(this.around);

  final Widget Function(Widget text) around;

  @override
  Widget build(BuildContext context) =>
      around(Text('in', style: StratumTextStyle.body.s14.build(context)));
}

/// A text whose style is built at the navigator, above every plate.
class _StyledAtRoot extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Text(
    'above',
    style: StratumTextStyle.body.s14.build(
      Navigator.of(context, rootNavigator: true).context,
    ),
  );
}

const _caption = Column(
  mainAxisSize: MainAxisSize.min,
  children: [Text('plain'), _BareRecipe()],
);

Widget _tappable(Widget child) => StratumInkWell(onTap: () {}, child: child);

/// A page on a black picture, whose text is [_pageInk] outside a plate.
Widget _photoPage(Widget child) => DefaultTextStyle(
  style: const TextStyle(color: _pageInk, fontSize: 14),
  child: MediaGround(
    media: solidPicture(_black),
    child: Center(child: child),
  ),
);

/// The color of each text in flight, halfway from [page] to another one.
Future<Map<String, Color?>> _fly(
  WidgetTester tester,
  Widget Function() page,
) async {
  await tester.pumpWidget(_app(page()));
  await tester.pumpAndSettle();
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(
        PageRouteBuilder<void>(
          transitionDuration: _fast,
          pageBuilder: (_, _, _) => page(),
        ),
      )
      .ignore();
  await tester.pump();
  await tester.pump(_fast ~/ 2);
  final texts = find.descendant(
    of: find.byType(SharedElementFlightView),
    matching: find.byType(RichText),
  );
  final colors = {
    for (final text in tester.renderObjectList<RenderParagraph>(texts))
      text.text.toPlainText(): text.text.style!.color,
  };
  await tester.pumpAndSettle();
  return colors;
}

const _bare = Column(
  mainAxisSize: MainAxisSize.min,
  children: [Text('plain'), Icon(_glyph), _BareRecipe(), _StyledAtRoot()],
);

/// The routes that take the themes around their opener along, each on [_bare].
final Map<String, void Function(BuildContext context)> _bareRoutes = {
  "Flutter's own dialog": (context) => showDialog<void>(
    context: context,
    builder: (_) => const AlertDialog(content: _bare),
  ).ignore(),
  'a sheet': (context) => showSheetModal<void>(
    context,
    builder: (_) => _bare,
    semanticsLabel: 'Test',
  ).ignore(),
  'a previewer of the media viewer': (context) => showMediaViewer(
    context,
    items: [
      MediaViewerItem.file(
        MediaViewerFile.bytes(Uint8List.fromList(const [1]), name: 'a.pdf'),
      ),
    ],
    previewers: const [_BarePreviewer()],
  ).ignore(),
  'a page that inherits the themes': (context) => Navigator.of(context)
      .push(
        PageTransition<void>(
          type: ScreenTransitionType.fade,
          inheritTheme: true,
          ctx: context,
          child: _bare,
        ),
      )
      .ignore(),
};

class _BarePreviewer extends MediaViewerPreviewer {
  const new();

  @override
  bool canPreview(MediaViewerPreviewKind kind) => true;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      _bare;
}

/// The styles [_bare] is drawn in.
class _Drawn {
  const new({
    required this.text,
    required this.icon,
    required this.recipe,
    required this.above,
  });

  factory of(WidgetTester tester) {
    TextStyle styleOf(Finder text) =>
        tester.renderObject<RenderParagraph>(text).text.style!;
    return _Drawn(
      text: styleOf(find.text('plain')),
      icon: styleOf(
        find.descendant(
          of: find.byIcon(_glyph),
          matching: find.byType(RichText),
        ),
      ),
      recipe: styleOf(find.text('recipe')),
      above: styleOf(find.text('above')),
    );
  }

  final TextStyle text;
  final TextStyle icon;
  final TextStyle recipe;
  final TextStyle above;
}

/// An app with a navigator, whose first page is [home].
Widget _app(Widget home) => WidgetsApp(
  color: _black,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: child!),
  ),
  localizationsDelegates: const [
    DefaultMaterialLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  home: home,
);

Widget _icon({
  IconData icon = _glyph,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  StratumIconButtonCustomStyle? customStyle,
}) => StratumIconButton(
  icon: icon,
  semanticLabel: 'Like',
  style: style,
  customStyle: customStyle,
  onPressed: () {},
);

const _linkWord = 'Terms';
const _inlineWord = 'guide';
const _running = 'Read [guide](https://example.com) now';

/// A standalone external link over a running text with one link.
Widget _links({
  StratumLinkTextStyle? customStyle,
  bool underlined = true,
  bool disabled = false,
  FullWidgetState state = FullWidgetState.normal,
}) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    StratumLinkText(
      text: _linkWord,
      isExternal: true,
      underlined: underlined,
      disabled: disabled,
      state: state,
      customStyle: customStyle,
      onPressed: () {},
    ),
    LinkifiedText(text: _running, disabled: disabled, onLinkPressed: (_) {}),
    const Text('plain'),
  ],
);

TextStyle _drawnStyle(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

/// The rectangles the underline boxes under [links] paint, in global
/// coordinates, each with its color.
List<(Rect, Color)> _underlines(WidgetTester tester, Finder links) {
  final found = <(Rect, Color)>[];
  final boxes = find.descendant(
    of: links,
    matching: find.byKey(linkUnderlineKey),
  );
  for (var index = 0; index < boxes.evaluate().length; index++) {
    final box = tester.renderObject<RenderBox>(boxes.at(index));
    final canvas = TestRecordingCanvas();
    box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
    final origin = box.localToGlobal(Offset.zero);
    for (final call in canvas.invocations) {
      if (call.invocation.memberName != #drawRect) continue;
      final [rect as Rect, paint as Paint] =
          call.invocation.positionalArguments;
      found.add((rect.shift(origin), paint.color));
    }
  }
  return found;
}

/// The underline of the link that draws [word].
(Rect, Color) _underlineOf(WidgetTester tester, String word) => _underlines(
  tester,
  find.ancestor(of: find.text(word), matching: find.byType(LinkSurface)),
).single;

/// The color of the running text around the inline link.
Color _runningColor(WidgetTester tester) => tester
    .renderObject<RenderParagraph>(
      find.textContaining('Read', findRichText: true),
    )
    .text
    .style!
    .color!;

/// How much of the gap before the external icon the underline covers, as the
/// brightness it adds to a plate on black, per column.
Future<double> _gapUnderline(WidgetTester tester) async {
  final top = _underlineOf(tester, _linkWord).$1.top;
  final icon = tester.getRect(
    find.byIcon(PhosphorIconsRegular.arrowSquareOut).first,
  );
  final left = icon.left.floorToDouble() - 1;
  final column = await _colorsIn(
    tester,
    Rect.fromLTRB(left, top, left + 1, top + 2),
  );
  final above = await _colorsIn(
    tester,
    Rect.fromLTRB(left, top - 2, left + 1, top - 1),
  );
  final plate = above.first.r;
  return column.fold<double>(0, (sum, pixel) => sum + (pixel.r - plate));
}

void main() {
  group("a caption on a picture reads in the look's color", () {
    for (final (name, picture, content) in [
      ('white', _white, _black),
      ('black', _black, _white),
    ]) {
      testWidgets(name, (tester) async {
        await _show(
          tester,
          _scene(
            const MediaPlate(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [Text('plain'), _BareRecipe(), Icon(_glyph)],
              ),
            ),
            picture: solidPicture(picture),
          ),
        );

        expect(_textColor(tester, 'plain'), content);
        expect(_textColor(tester, 'recipe'), content);
        expect(_iconColor(tester, _glyph), content);
      });
    }
  });

  group('a caption whose style was built above its plate is painted in the '
      "look's color", () {
    for (final (name, picture, content) in [
      ('white', _white, _black),
      ('black', _black, _white),
    ]) {
      testWidgets(name, (tester) async {
        await _show(
          tester,
          _scene(
            _StyledAbove((text) => MediaPlate(child: text)),
            picture: solidPicture(picture),
          ),
        );

        final painted = await _colorsIn(
          tester,
          tester.getRect(find.text('above')),
        );
        expect(painted, contains(content));
        expect(_textColor(tester, 'above'), content);
      });
    }
  });

  testWidgets(
    'a caption whose style was built above its plate turns light when '
    'the picture turns dark, under a text color of the app too',
    (tester) async {
      // One instance, so a new picture alone rebuilds none of the texts.
      final plate = _StyledAbove(
        (text) => MediaPlate(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              text,
              DefaultTextStyle.merge(
                style: const TextStyle(color: _red),
                child: text,
              ),
            ],
          ),
        ),
      );
      Iterable<Color?> colors() => tester
          .renderObjectList<RenderParagraph>(find.text('above'))
          .map((text) => text.text.style!.color);

      await _show(tester, _scene(plate, picture: solidPicture(_white)));
      expect(colors(), [_black, _black]);

      // The strong look shows before the new picture is read.
      await tester.pumpWidget(_scene(plate, picture: solidPicture(_black)));
      await tester.pumpAndSettle();
      expect(colors(), [_white, _white]);
    },
  );

  testWidgets('a caption whose style was built above its plate keeps the '
      "plate's color in a text style the app sets in the plate", (
    tester,
  ) async {
    Widget scene(double size) => _scene(
      _StyledAbove(
        (text) => MediaPlate(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DefaultTextStyle.merge(
                style: const TextStyle(color: _red, height: 2),
                child: text,
              ),
              Builder(
                builder: (context) => AnimatedDefaultTextStyle(
                  style: DefaultTextStyle.of(context).style
                      .merge(TextStyle(fontSize: size)),
                  duration: _fast,
                  child: Column(children: [const Text('plain'), text]),
                ),
              ),
            ],
          ),
        ),
      ),
      picture: solidPicture(_black),
    );
    await _show(tester, scene(10));
    await tester.pumpWidget(scene(20));
    await tester.pump(_fast ~/ 2);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    expect(_textColor(tester, 'plain'), _white);
    for (final text in tester.renderObjectList<RenderParagraph>(
      find.text('above'),
    )) {
      expect(text.text.style!.color, _white);
    }
  });

  group("a tappable box in a plate gives its text the plate's color:", () {
    for (final (name, box) in <(String, Widget Function(Widget))>[
      ('an ink well', _tappable),
      (
        'a layout with an interaction',
        (child) => ContainerLayout(
          interaction: Interaction(onTap: () {}),
          child: child,
        ),
      ),
    ]) {
      testWidgets(name, (tester) async {
        await _show(
          tester,
          _scene(
            _StyledAbove(
              (above) => MediaPlate(
                child: box(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [const Text('plain'), const _BareRecipe(), above],
                  ),
                ),
              ),
            ),
            picture: solidPicture(_black),
          ),
        );

        for (final text in ['plain', 'recipe', 'above']) {
          expect(_textColor(tester, text), _white, reason: text);
        }
      });
    }
  });

  testWidgets('a tappable box in a plate changes nothing but the color of its '
      'text, a text style set around it included', (tester) async {
    Future<TextStyle> drawn({required bool onGround}) async {
      await tester.pumpWidget(const SizedBox());
      await _show(
        tester,
        _scene(
          MediaPlate(
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: _red, fontSize: 30),
              child: _tappable(const Text('plain')),
            ),
          ),
          picture: solidPicture(_black),
          onGround: onGround,
        ),
      );
      return tester
          .renderObject<RenderParagraph>(find.text('plain'))
          .text
          .style!;
    }

    final off = await drawn(onGround: false);
    final on = await drawn(onGround: true);

    expect(on.color, _white);
    expect(
      on.compareTo(off.copyWith(color: _white)),
      RenderComparison.identical,
    );
  });

  testWidgets('an opaque tappable box in a plate keeps the text colors it has '
      'off a picture', (tester) async {
    Future<List<Color>> drawn({required bool onGround}) async {
      await tester.pumpWidget(const SizedBox());
      await _show(
        tester,
        _scene(
          _StyledAbove(
            (above) => MediaPlate(
              child: ContainerLayout(
                style: const WidgetStyle(backgroundColor: _white),
                interaction: Interaction(onTap: () {}),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [const Text('plain'), const _BareRecipe(), above],
                ),
              ),
            ),
          ),
          picture: solidPicture(_black),
          onGround: onGround,
        ),
      );
      return [
        for (final text in ['plain', 'recipe', 'above'])
          _textColor(tester, text),
      ];
    }

    final off = await drawn(onGround: false);
    expect(await drawn(onGround: true), off);
  });

  testWidgets('a tappable box in a Flutter Material in a plate keeps the '
      "Material's text color", (tester) async {
    await _show(
      tester,
      _scene(
        MediaPlate(
          child: Material(
            color: _white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [const Text('plain'), _tappable(const Text('tapped'))],
            ),
          ),
        ),
        picture: solidPicture(_black),
      ),
    );

    final around = _textColor(tester, 'plain');
    expect(around, isNot(_white));
    expect(_textColor(tester, 'tapped'), around);
  });

  testWidgets('a caption that names its color keeps it', (tester) async {
    await _show(
      tester,
      _scene(
        MediaPlate(
          child: Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('own', style: TextStyle(color: _red)),
                Text(
                  'role',
                  style: StratumTextStyle.body.colorPrimary.build(context),
                ),
                Text(
                  'custom',
                  style: StratumTextStyle.body.color(_red).build(context),
                ),
              ],
            ),
          ),
        ),
        picture: solidPicture(_black),
      ),
    );

    expect(_textColor(tester, 'own'), _red);
    expect(_textColor(tester, 'role'), _light.color.text.defaults.primary);
    expect(_textColor(tester, 'custom'), _red);
  });

  testWidgets('a color equal to the primary one, named above the plate, '
      'stays', (tester) async {
    final primary = _light.color.text.defaults.primary;
    final material = _light.toTextTheme(
      locale: const Locale('en'),
      windowSize: null,
      textScaler: TextScaler.noScaling,
    );
    await _show(
      tester,
      _scene(
        Builder(
          builder: (context) => MediaPlate(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('own', style: TextStyle(color: primary)),
                Text(
                  'role',
                  style: StratumTextStyle.body.colorPrimary.build(context),
                ),
                Text(
                  'custom',
                  style: StratumTextStyle.body.color(primary).build(context),
                ),
                Text('material', style: material.bodyMedium),
              ],
            ),
          ),
        ),
        picture: solidPicture(_black),
      ),
    );

    for (final text in ['own', 'role', 'custom', 'material']) {
      expect(_textColor(tester, text), primary, reason: text);
    }
  });

  for (final (order, size) in [('first', 13.0), ('last', 15.0)]) {
    testWidgets('a color taken from a built style and named in a recipe stays, '
        'the recipe built $order of two equal ones', (tester) async {
      final primary = _light.color.text.defaults.primary;
      await _show(
        tester,
        _scene(
          Builder(
            builder: (context) {
              final built = StratumTextStyle.body.build(context).color!;
              TextStyle named(Color color) =>
                  StratumTextStyle.body.size(size).color(color).build(context);
              final styles = order == 'first'
                  ? [named(built), named(primary)]
                  : [named(primary), named(built)];
              return MediaPlate(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final style in styles) Text('named', style: style),
                  ],
                ),
              );
            },
          ),
          picture: solidPicture(_black),
        ),
      );

      expect(
        tester
            .renderObjectList<RenderParagraph>(find.text('named'))
            .map((text) => text.text.style!.color),
        [primary, primary],
      );
    });
  }

  testWidgets("a link's own color, taken from a style built above the plate, "
      'stays on its words and its icon', (tester) async {
    await _show(
      tester,
      _scene(
        Builder(
          builder: (context) => MediaPlate(
            child: StratumLinkText(
              text: 'Terms',
              isExternal: true,
              onPressed: () {},
              customStyle: StratumLinkTextStyle(
                color: StratumTextStyle.body.build(context).color,
              ),
            ),
          ),
        ),
        picture: solidPicture(_black),
      ),
    );

    final primary = _light.color.text.defaults.primary;
    expect(_textColor(tester, 'Terms'), primary);
    expect(tester.widget<Icon>(find.byType(Icon)).color, primary);
  });

  testWidgets('a plate off a picture is its child alone', (tester) async {
    const caption = Column(
      mainAxisSize: MainAxisSize.min,
      children: [Text('plain'), _BareRecipe(), Icon(_glyph)],
    );
    Future<void> show(Widget child) => tester.pumpWidget(
      _scene(child, picture: solidPicture(_black), onGround: false),
    );
    await show(caption);
    final size = tester.getSize(find.byType(Column));
    final pixels = await _pixels(tester);
    await show(
      MediaPlate(
        padding: const EdgeInsets.all(20),
        borderRadius: BorderRadius.circular(4),
        child: caption,
      ),
    );

    expect(tester.getSize(_plate), size);
    expect((await _pixels(tester)).buffer.asUint8List(), [
      ...pixels.buffer.asUint8List(),
    ]);
    expect(_textColor(tester, 'plain'), _pageInk);
    expect(_textColor(tester, 'recipe'), _light.color.text.defaults.primary);
    expect(_iconColor(tester, _glyph), _pageInk);
  });

  testWidgets('a plate pads and rounds by default', (tester) async {
    await _show(
      tester,
      _scene(
        const MediaPlate(child: Text('plain')),
        picture: solidPicture(_white),
      ),
    );

    final text = tester.getRect(find.text('plain'));
    expect(
      tester.getRect(_plateBox),
      Rect.fromLTRB(
        text.left - 8,
        text.top - 4,
        text.right + 8,
        text.bottom + 4,
      ),
    );
    expect(_decoration(tester).borderRadius, BorderRadius.circular(_radius));
  });

  testWidgets("a plate takes the app's padding and corner", (tester) async {
    await _show(
      tester,
      _scene(
        MediaPlate(
          padding: const EdgeInsets.fromLTRB(1, 2, 3, 4),
          borderRadius: BorderRadius.circular(5),
          child: const Text('plain'),
        ),
        picture: solidPicture(_white),
      ),
    );

    final text = tester.getRect(find.text('plain'));
    expect(
      tester.getRect(_plateBox),
      Rect.fromLTRB(
        text.left - 1,
        text.top - 2,
        text.right + 3,
        text.bottom + 4,
      ),
    );
    expect(_decoration(tester).borderRadius, BorderRadius.circular(5));
  });

  testWidgets("right to left: an app's start padding mirrors", (tester) async {
    await _show(
      tester,
      _scene(
        const MediaPlate(
          padding: EdgeInsetsDirectional.only(start: 20),
          child: Text('plain'),
        ),
        picture: solidPicture(_white),
        direction: TextDirection.rtl,
      ),
    );

    final text = tester.getRect(find.text('plain'));
    final plate = tester.getRect(_plateBox);
    expect((plate.left, plate.right), (text.left, text.right + 20));
  });

  group('keeps its look in a plate:', () {
    // Over black the plate's fill is black too, so only a color the plate
    // gave the component could differ.
    for (final MapEntry(key: name, value: component)
        in <String, Widget Function()>{
          'a badge': () => const StratumBadge(
            label: 'New',
            icon: Icon(_glyph),
            variant: StratumBadgeVariant.subtle,
          ),
          'a checkbox': () => StratumCheckbox(
            value: true,
            semanticLabel: 'Agree',
            onChanged: (_) {},
          ),
          'a file': () => const StratumFile(name: 'a.pdf', details: '1 MB'),
          'an opaque button': () =>
              _icon(style: StratumButtonStyle.filledBrand),
        }.entries) {
      testWidgets(name, (tester) async {
        final picture = solidPicture(_black);
        await _show(
          tester,
          _scene(component(), picture: picture, onGround: false),
        );
        final off = (await _pixels(tester)).buffer.asUint8List();
        await tester.pumpWidget(const SizedBox());
        await _show(
          tester,
          _scene(MediaPlate(child: component()), picture: picture),
        );

        expect((await _pixels(tester)).buffer.asUint8List(), off);
      });
    }
  });

  testWidgets("a button in a plate takes the plate's look", (tester) async {
    late MediaGroundLook? look;
    await _show(
      tester,
      _scene(
        MediaPlate(
          child: SizedBox(
            height: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('plain'),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _icon(),
                    _icon(icon: Icons.add, style: StratumButtonStyle.shaded),
                    StratumModalCloseButton(
                      semanticLabel: 'Close',
                      showEscHint: false,
                      onPressed: () {},
                    ),
                    Builder(
                      builder: (context) {
                        look = MediaGround.maybeOf(context);
                        return const SizedBox.square(dimension: 10);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        picture: splitPicture(top: _white, bottom: _black),
      ),
    );

    final ground = tester.getCenter(find.byKey(_shot));
    final glyphs = find.byType(Icon);
    expect(glyphs, findsNWidgets(3));
    for (var part = 0; part < 3; part++) {
      expect(tester.getRect(glyphs.at(part)).bottom, lessThan(ground.dy));
      expect(tester.widget<Icon>(glyphs.at(part)).color, _white);
    }
    expect(_textColor(tester, 'plain'), _white);
    expect(look!.content, _white);
    expect(look!.fill, _decoration(tester).color);
  });

  testWidgets('a button in a plate paints no fill at rest', (tester) async {
    for (final color in [_white, _darkGray]) {
      for (final style in [
        StratumButtonStyle.ghost,
        StratumButtonStyle.shaded,
      ]) {
        await _show(
          tester,
          _scene(
            MediaPlate(
              child: _icon(icon: _blank, style: style),
            ),
            picture: solidPicture(color),
          ),
        );

        final button = tester.getRect(find.byType(StratumIconButton));
        final plate = tester.getRect(_plateBox);
        expect(
          await _grayAt(tester, button.center),
          await _grayAt(tester, plate.centerLeft + const Offset(3, 0)),
          reason: '$color ${style.name}',
        );
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  for (final (name, picture, opacity, rest, hover, press) in [
    ('the faint look', _white, 0.6, 245, 240, 235),
    ('the strong look at 0.6', _darkGray, 0.6, 24, 18, 12),
    ('the strong look at 0.8', _darkGray, 0.8, 12, 6, 0),
    ('a plate opacity of 1', _darkGray, 1.0, 0, 0, 0),
  ]) {
    testWidgets("on hover and press the fill under a button's glyph is the "
        "look's own: $name", (tester) async {
      await _show(
        tester,
        _scene(
          MediaPlate(child: _icon(icon: _blank)),
          picture: solidPicture(picture),
          theme: _plateOpacity(opacity),
        ),
      );
      final center = tester.getCenter(find.byType(StratumIconButton));
      expect(await _grayAt(tester, center), closeTo(rest, 1));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(center);
      await tester.pumpAndSettle();
      expect(await _grayAt(tester, center), closeTo(hover, 1));

      await mouse.down(center);
      await tester.pump(kPressTimeout);
      await tester.pumpAndSettle();
      expect(await _grayAt(tester, center), closeTo(press, 1));
      await mouse.up();
    });
  }

  testWidgets("a color of the button's own style wins in a plate", (
    tester,
  ) async {
    await _show(
      tester,
      _scene(
        MediaPlate(
          child: _icon(
            customStyle: const StratumIconButtonCustomStyle(
              background: _white,
              foreground: _red,
            ),
          ),
        ),
        picture: solidPicture(_black),
      ),
    );

    expect(_iconColor(tester, _glyph), _red);
    final button = tester.getRect(find.byType(StratumIconButton));
    expect(await _grayAt(tester, button.centerLeft + const Offset(4, 0)), 255);
  });

  for (final (name, wrap) in <(String, Widget Function(Widget))>[
    ('a plate', (child) => MediaPlate(child: child)),
    (
      'a plate in a plate',
      (child) => MediaPlate(child: MediaPlate(child: child)),
    ),
  ]) {
    testWidgets("a card in $name keeps the theme's text, icon, and button "
        'colors', (tester) async {
      await _show(
        tester,
        _scene(
          _StyledAbove(
            (above) => wrap(
              CardLayout(
                body: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('plain'),
                    const _BareRecipe(),
                    above,
                    const Icon(_glyph),
                    _icon(icon: Icons.add),
                  ],
                ),
              ),
            ),
          ),
          picture: solidPicture(_black),
        ),
      );

      expect(_textColor(tester, 'plain'), _pageInk);
      expect(_textColor(tester, 'recipe'), _light.color.text.defaults.primary);
      expect(_textColor(tester, 'above'), _light.color.text.defaults.primary);
      expect(_iconColor(tester, _glyph), _pageInk);
      expect(_iconColor(tester, Icons.add), _light.color.icon.defaults.primary);
    });
  }

  testWidgets('an opaque card written in one build with its text in a plate '
      'keeps the text colors it has off a picture', (tester) async {
    await _show(
      tester,
      _scene(
        MediaPlate(
          child: Builder(
            builder: (context) {
              final built = StratumTextStyle.body.s10.build(context);
              final named = StratumTextStyle.body.s10.color(built.color!);
              return DefaultTextStyle.merge(
                style: built,
                child: ContainerLayout(
                  style: const WidgetStyle(backgroundColor: _white),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('recipe', style: built),
                      _tappable(Text('tapped', style: built)),
                      Text('page', style: DefaultTextStyle.of(context).style),
                      const Text('around'),
                      Text('named', style: named.build(context)),
                      const Text('own', style: TextStyle(color: _white)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        picture: solidPicture(_black),
      ),
    );

    final primary = _light.color.text.defaults.primary;
    expect(
      {
        for (final text in [
          'recipe',
          'tapped',
          'page',
          'around',
          'named',
          'own',
        ])
          text: _textColor(tester, text),
      },
      {
        'recipe': primary,
        'tapped': primary,
        'page': _pageInk,
        'around': primary,
        'named': _white,
        'own': _white,
      },
    );
  });

  testWidgets("a text styled in a plate takes the theme's color on an opaque "
      "card, on a page whose text has the plate's color", (tester) async {
    await _show(
      tester,
      _scene(
        DefaultTextStyle(
          style: const TextStyle(color: _white),
          child: MediaGround(
            media: solidPicture(_black),
            child: Center(
              child: MediaPlate(
                child: _StyledIn(
                  (text) => ContainerLayout(
                    style: const WidgetStyle(backgroundColor: _white),
                    child: text,
                  ),
                ),
              ),
            ),
          ),
        ),
        picture: solidPicture(_black),
        onGround: false,
      ),
    );

    expect(_textColor(tester, 'in'), _light.color.text.defaults.primary);
  });

  testWidgets("a text styled in a plate takes the color of another picture's "
      'plate on a card in it', (tester) async {
    await _show(
      tester,
      _scene(
        MediaPlate(
          child: _StyledIn(
            (text) => ContainerLayout(
              style: const WidgetStyle(
                backgroundColor: _white,
                width: 200,
                height: 100,
              ),
              child: MediaGround(
                media: solidPicture(_white),
                child: Center(child: MediaPlate(child: text)),
              ),
            ),
          ),
        ),
        picture: solidPicture(_black),
      ),
    );

    // The outer plate's fade rebuilds the inner picture, which then counts as
    // an animated one until it held still.
    await outlastLastReading(tester);
    await settleMediaGround(tester);
    await tester.pumpAndSettle();

    expect(_textColor(tester, 'in'), _black);
  });

  testWidgets("a plate in a plate takes the outer plate's look", (
    tester,
  ) async {
    await _show(
      tester,
      _scene(
        const MediaPlate(
          borderRadius: BorderRadius.zero,
          child: SizedBox(
            height: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('outer'),
                MediaPlate(child: Text('inner')),
                MediaPlate(child: Text(' ')),
              ],
            ),
          ),
        ),
        picture: splitPicture(top: _white, bottom: _black),
      ),
    );

    final text = tester.getSize(find.text('inner'));
    final inner = find.byType(MediaPlate).at(1);
    expect(
      tester.getBottomLeft(inner).dy,
      lessThan(tester.getCenter(find.byKey(_shot)).dy),
    );
    expect(tester.getSize(inner), Size(text.width + 16, text.height + 8));
    final content = _textColor(tester, 'outer');
    expect(_textColor(tester, 'inner'), content);
    final blank = tester.getRect(find.byType(MediaPlate).at(2));
    final worst = (await _colorsIn(
      tester,
      blank,
    )).map((pixel) => _ratio(content, pixel)).reduce((a, b) => a < b ? a : b);
    expect(worst, greaterThanOrEqualTo(4.5));
    expect(
      await _grayAt(tester, blank.center),
      await _grayAt(tester, Offset(blank.left - 2, blank.center.dy)),
    );
  });

  for (final (name, color) in [
    ('size', null),
    ('color', _red),
    ("color, the plate's own white,", _white),
  ]) {
    testWidgets('an opaque box in a plate keeps the $name the app set between '
        'them', (tester) async {
      await _show(
        tester,
        _scene(
          MediaPlate(
            child: DefaultTextStyle.merge(
              style: TextStyle(color: color, fontSize: 20),
              maxLines: 3,
              child: IconTheme.merge(
                data: IconThemeData(color: color, size: 16),
                child: const ContainerLayout(
                  style: WidgetStyle(backgroundColor: _white),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [Text('plain'), Icon(_glyph)],
                  ),
                ),
              ),
            ),
          ),
          picture: solidPicture(_black),
        ),
      );

      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('plain'),
      );
      expect(paragraph.text.style!.fontSize, 20);
      expect(paragraph.maxLines, 3);
      expect(tester.getSize(find.byIcon(_glyph)), const Size.square(16));
      expect(_textColor(tester, 'plain'), color ?? _pageInk);
      expect(_iconColor(tester, _glyph), color ?? _pageInk);
    });
  }

  testWidgets('a caption keeps its color while it flies to another page', (
    tester,
  ) async {
    Widget page() => _photoPage(
      _StyledAbove(
        (above) => MediaPlate(
          child: _StyledIn(
            (styledIn) => SharedElement(
              tag: 'caption',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _caption,
                  above,
                  ContainerLayout(
                    style: const WidgetStyle(backgroundColor: _white),
                    child: Column(
                      children: [const Text('on a card'), styledIn],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final flying = await _fly(tester, page);
    expect(flying, hasLength(greaterThanOrEqualTo(5)));
    for (final MapEntry(key: label, value: color) in flying.entries) {
      final expected = switch (label) {
        'on a card' => _pageInk,
        'in' => _light.color.text.defaults.primary,
        _ => _white,
      };
      expect(color, expected, reason: label);
    }
  });

  testWidgets('a text styled in a plate keeps the color it has on a card there '
      'while it flies to another page', (tester) async {
    final flying = await _fly(
      tester,
      () => _photoPage(
        MediaPlate(
          child: _StyledIn(
            (text) => ContainerLayout(
              style: const WidgetStyle(backgroundColor: _white),
              child: SharedElement(tag: 'text', child: text),
            ),
          ),
        ),
      ),
    );

    expect(flying, {'in': _light.color.text.defaults.primary});
  });

  testWidgets('a text that flies out of a plate still fading in flies at full '
      'strength', (tester) async {
    await tester.pumpWidget(
      _app(
        MediaGround(
          media: solidPicture(_white),
          child: const Center(
            child: MediaPlate(
              child: SharedElement(tag: 'text', child: Text('plain')),
            ),
          ),
        ),
      ),
    );
    var alpha = 0.0;
    while (alpha == 0) {
      await pumpMediaGroundFrame(tester);
      alpha = _textColor(tester, 'plain').a;
    }
    expect(alpha, lessThan(1));

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          PageRouteBuilder<void>(
            transitionDuration: _fast,
            pageBuilder: (_, _, _) => const Center(
              child: SharedElement(tag: 'text', child: Text('there')),
            ),
          ),
        )
        .ignore();
    await tester.pump();
    await tester.pump(_fast ~/ 2);

    final flying = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byType(SharedElementFlightView),
        matching: find.text('plain'),
      ),
    );
    expect(flying.text.style!.color, _black);
    await tester.pumpAndSettle();
  });

  for (final (name, isOnCard) in [
    ('a plate', false),
    ('a card in a plate', true),
  ]) {
    testWidgets('a popover opened in a component with its own window size on '
        '$name keeps its own colors', (tester) async {
      final popover = StratumOverlayController();
      addTearDown(popover.dispose);
      final trigger = _StyledIn(
        (text) => AnchoredOverlay(
          controller: popover,
          side: StratumOverlaySide.bottom,
          overlayBuilder: (_, _, _) =>
              Column(mainAxisSize: MainAxisSize.min, children: [_bare, text]),
          child: const SizedBox.square(dimension: 20),
        ),
      );
      await tester.pumpWidget(
        _app(
          _photoPage(
            IconTheme(
              data: const IconThemeData(color: _pageInk),
              child: MediaPlate(
                child: givenSubtree(
                  windowSize: WindowSize.mobile,
                  themeMode: null,
                  child: isOnCard ? CardLayout(body: trigger) : trigger,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      popover.open();
      await tester.pumpAndSettle();

      final drawn = _Drawn.of(tester);
      expect(drawn.text.color, _pageInk);
      expect(drawn.icon.color, _pageInk);
      expect(drawn.recipe.color, _light.color.text.defaults.primary);
      expect(drawn.above.color, _light.color.text.defaults.primary);
      expect(_textColor(tester, 'in'), _light.color.text.defaults.primary);
    });
  }

  group('keeps its own colors, opened from a plate:', () {
    Future<BuildContext> openFrom(WidgetTester tester) async {
      const trigger = Key('trigger');
      await tester.pumpWidget(
        _app(_photoPage(const MediaPlate(child: SizedBox(key: trigger)))),
      );
      await tester.pumpAndSettle();
      return tester.element(find.byKey(trigger));
    }

    testWidgets('a dialog', (tester) async {
      showCenterModal<void>(
        await openFrom(tester),
        builder: (_) => const ModalLayout(
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [_caption, _StyledAtRoot()],
          ),
        ),
        semanticsLabel: 'Test',
      ).ignore();
      await tester.pumpAndSettle();

      final primary = _light.color.text.defaults.primary;
      expect(_textColor(tester, 'plain'), primary);
      expect(_textColor(tester, 'recipe'), primary);
      expect(_textColor(tester, 'above'), primary);
    });

    void push(BuildContext context, Widget page) => Navigator.of(context)
        .push(
          PageTransition<void>(
            type: ScreenTransitionType.fade,
            inheritTheme: true,
            ctx: context,
            child: page,
          ),
        )
        .ignore();
    for (final (name, open) in <(String, void Function(BuildContext, Widget))>[
      (
        'a dialog',
        (context, text) => showCenterModal<void>(
          context,
          builder: (_) => ModalLayout(body: text),
          semanticsLabel: 'Test',
        ).ignore(),
      ),
      (
        'a sheet',
        (context, text) => showSheetModal<void>(
          context,
          builder: (_) => text,
          semanticsLabel: 'Test',
        ).ignore(),
      ),
      ('a page', push),
      (
        'a page layout',
        (context, text) => push(context, PageLayout(body: text)),
      ),
    ]) {
      testWidgets('$name, its text styled where it was opened', (tester) async {
        final context = await openFrom(tester);
        final style = StratumTextStyle.body.s14.build(context);
        expect(style.color, _white);

        open(context, Text('in', style: style));
        await tester.pumpAndSettle();

        expect(_textColor(tester, 'in'), _light.color.text.defaults.primary);
      });
    }

    /// Opens [open] from below [between], on the bare page or in a plate.
    Future<_Drawn> drawnFrom(
      WidgetTester tester,
      void Function(BuildContext context) open, {
      required Widget Function(Widget trigger) between,
      required bool plate,
    }) async {
      const trigger = Key('trigger');
      final opener = between(const SizedBox(key: trigger));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _app(_photoPage(plate ? MediaPlate(child: opener) : opener)),
      );
      await tester.pumpAndSettle();
      open(tester.element(find.byKey(trigger)));
      await tester.pumpAndSettle();
      return _Drawn.of(tester);
    }

    Future<void> expectOwnColors(
      WidgetTester tester,
      void Function(BuildContext context) open, {
      required Widget Function(Widget trigger) between,
    }) async {
      final expected = await drawnFrom(
        tester,
        open,
        between: between,
        plate: false,
      );
      final drawn = await drawnFrom(
        tester,
        open,
        between: between,
        plate: true,
      );

      expect(drawn.text.color, expected.text.color);
      expect(drawn.text.fontSize, expected.text.fontSize);
      expect(drawn.icon.color, expected.icon.color);
      expect(drawn.icon.fontSize, expected.icon.fontSize);
      expect(drawn.recipe.color, expected.recipe.color);
      expect(drawn.above.color, expected.above.color);
    }

    Widget sized(Widget trigger, double? size) => DefaultTextStyle.merge(
      style: TextStyle(fontSize: size),
      child: IconTheme.merge(
        data: IconThemeData(size: size),
        child: trigger,
      ),
    );

    for (final MapEntry(key: name, value: open) in _bareRoutes.entries) {
      for (final size in [null, 30.0]) {
        testWidgets(
          '$name with no colors of its own'
          '${size == null ? '' : ', a text size set in the plate'}',
          (tester) => expectOwnColors(
            tester,
            open,
            between: (trigger) => sized(trigger, size),
          ),
        );
      }
    }

    for (final (name, theme) in <(String, Widget Function(Widget))>[
      ('a Material theme', (child) => Theme(data: ThemeData(), child: child)),
      (
        'a theme application',
        (child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child,
        ),
      ),
      ('a tappable box', _tappable),
    ]) {
      testWidgets(
        'a page that inherits the themes with no colors of its own, a text '
        'size set below $name in the plate',
        (tester) => expectOwnColors(
          tester,
          _bareRoutes['a page that inherits the themes']!,
          between: (trigger) => theme(sized(trigger, 30)),
        ),
      );
    }
  });

  for (final (reducedMotion, isTappable) in [
    (false, false),
    (false, true),
    (true, false),
    (true, true),
  ]) {
    testWidgets(
      (reducedMotion
              ? "reduced motion: the plate's look jumps"
              : 'a change of look fades the plate and its text together') +
          (isTappable ? ', the text in a tappable box' : ''),
      (tester) async {
        // One instance, so a new picture alone rebuilds none of the texts.
        final plate = _StyledAbove((above) {
          final texts = Column(
            mainAxisSize: MainAxisSize.min,
            children: [const Text('plain'), const _BareRecipe(), above],
          );
          return MediaPlate(child: isTappable ? _tappable(texts) : texts);
        });
        Widget scene(Color color) => _scene(
          plate,
          picture: solidPicture(color),
          theme: motionTheme(theme: _light, fast: _fast),
          reducedMotion: reducedMotion,
        );
        await _show(tester, scene(_darkGray));
        expect(_textColor(tester, 'above'), _white);
        await outlastLastReading(tester);
        await tester.pumpWidget(scene(_white));
        await tester.pump();
        await settleMediaGround(tester);

        if (!reducedMotion) {
          await tester.pump(_fast ~/ 4);
          final faded = 1 - _textColor(tester, 'plain').r;
          expect(faded, closeTo(Curves.easeInOutSine.transform(0.25), 0.01));
          expect(_textColor(tester, 'recipe').r, closeTo(1 - faded, 0.01));
          expect(_textColor(tester, 'above').r, closeTo(1 - faded, 0.01));
          expect(
            (0.6 - _decoration(tester).color!.a) / (0.6 - 0.04),
            closeTo(faded, 0.01),
          );
          await tester.pump(_fast);
        }

        expect(_decoration(tester).color!.a, closeTo(0.04, 0.001));
        expect(_textColor(tester, 'plain'), _black);
        expect(_textColor(tester, 'recipe'), _black);
        expect(_textColor(tester, 'above'), _black);
      },
    );
  }

  for (final (name, child) in [
    ('a plate', const _Stateful()),
    ('the public end in a plate', const MediaGroundEnd(child: _Stateful())),
    ('a tappable box in a plate', _tappable(const _Stateful())),
    ('a page layout in a plate', const PageLayout(body: _Stateful())),
  ]) {
    testWidgets("$name keeps its child's state when the ground ends and starts "
        'again', (tester) async {
      Widget scene({required bool onGround}) => _scene(
        ContainerLayout(
          style: WidgetStyle(backgroundColor: onGround ? null : _white),
          child: MediaPlate(child: child),
        ),
        picture: solidPicture(_black),
      );
      await _show(tester, scene(onGround: true));
      final state = tester.state(find.byType(_Stateful));

      for (final onGround in [false, true]) {
        await _show(tester, scene(onGround: onGround));

        expect(tester.state(find.byType(_Stateful)), same(state));
      }
    });
  }

  testWidgets("a dialog of a navigator in a plate keeps its content's state "
      'when the ground ends and starts again', (tester) async {
    const trigger = Key('trigger');
    Widget scene({required bool onGround}) => _app(
      ContainerLayout(
        style: WidgetStyle(backgroundColor: onGround ? null : _white),
        child: MediaGround(
          media: solidPicture(_black),
          child: ContainerLayout(
            style: WidgetStyle(backgroundColor: onGround ? null : _white),
            child: MediaPlate(
              child: Navigator(
                onGenerateRoute: (_) => PageRouteBuilder<void>(
                  pageBuilder: (_, _, _) => const SizedBox(key: trigger),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(scene(onGround: true));
    await tester.pumpAndSettle();
    showCenterModal<void>(
      tester.element(find.byKey(trigger)),
      builder: (_) => const ModalLayout(body: _Stateful()),
      useRootNavigator: false,
      semanticsLabel: 'Test',
    ).ignore();
    await tester.pumpAndSettle();
    final state = tester.state(find.byType(_Stateful));

    for (final onGround in [false, true]) {
      await tester.pumpWidget(scene(onGround: onGround));
      await tester.pumpAndSettle();

      expect(tester.state(find.byType(_Stateful)), same(state));
    }
  });

  testWidgets('text scale: the fill grows with its text', (tester) async {
    Future<Size> plateAt(double scale) async {
      await _show(
        tester,
        _scene(
          const MediaPlate(child: Text('plain')),
          picture: solidPicture(_white),
          textScale: scale,
        ),
      );
      final text = tester.getSize(find.text('plain'));
      final plate = tester.getSize(_plateBox);
      expect(plate, Size(text.width + 16, text.height + 8));
      return plate;
    }

    final normal = await plateAt(1);
    await tester.pumpWidget(const SizedBox());
    final large = await plateAt(2);

    expect(large.width, greaterThan(normal.width));
    expect(large.height, greaterThan(normal.height));
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen reader: the plate adds no node', (tester) async {
    final handle = tester.ensureSemantics();
    Future<List<String>> labels(Widget child) async {
      await _show(tester, _scene(child, picture: solidPicture(_white)));
      return [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          node.label,
      ];
    }

    int nodes() {
      var root = tester.getSemantics(find.text('plain'));
      while (root.parent != null) {
        root = root.parent!;
      }
      var count = 0;
      bool visit(SemanticsNode node) {
        count++;
        node.visitChildren(visit);
        return true;
      }

      visit(root);
      return count;
    }

    expect(await labels(const Text('plain')), ['plain']);
    final bare = nodes();
    expect(await labels(const MediaPlate(child: Text('plain'))), ['plain']);
    expect(nodes(), bare);
    handle.dispose();
  });

  testWidgets('contrast and labels: a caption and a button in a plate', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final color in [_white, _black]) {
      await _show(
        tester,
        _scene(
          _StyledAbove(
            (caption) => MediaPlate(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  caption,
                  StratumIconButton(
                    icon: _glyph,
                    semanticLabel: 'Like',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
          picture: solidPicture(color),
        ),
      );

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.pumpWidget(const SizedBox());
    }
    handle.dispose();
  });

  testWidgets('theme look: the corner follows the theme', (tester) async {
    await _show(
      tester,
      _scene(
        const MediaPlate(child: Text('plain')),
        picture: solidPicture(_white),
        theme: _themeWith('radius:\n  md: 3'),
      ),
    );

    expect(_decoration(tester).borderRadius, BorderRadius.circular(3));
  });

  group('a link in a plate', () {
    for (final (name, picture, content) in [
      ('white', _white, _black),
      ('black', _black, _white),
    ]) {
      testWidgets('takes the $name picture look for its words, icon, and '
          'whole underline', (tester) async {
        await _show(
          tester,
          _scene(MediaPlate(child: _links()), picture: solidPicture(picture)),
        );

        for (final word in [_linkWord, _inlineWord]) {
          final style = _drawnStyle(tester, word);
          expect(style.color, content, reason: word);
          expect(
            _underlineOf(tester, word).$2,
            isSameColorAs(content),
            reason: word,
          );
          expect(
            await _colorsIn(tester, tester.getRect(find.text(word))),
            contains(content),
            reason: word,
          );
        }
        expect(
          _iconColor(tester, PhosphorIconsRegular.arrowSquareOut),
          content,
        );
        expect(_runningColor(tester), content);
      });
    }

    testWidgets('draws the underline twice as thick while hovered and '
        'pressed, under the icon too', (tester) async {
      await _show(
        tester,
        _scene(MediaPlate(child: _links()), picture: solidPicture(_black)),
      );
      final rest = await _gapUnderline(tester);
      expect(rest, greaterThan(0));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      for (final word in [_linkWord, _inlineWord]) {
        await mouse.moveTo(tester.getCenter(find.text(word)));
        await tester.pumpAndSettle();
        expect(_underlineOf(tester, word).$1.height, 2, reason: word);
        if (word == _linkWord) {
          expect(await _gapUnderline(tester), closeTo(rest * 2, rest * 0.25));
        }

        await mouse.down(tester.getCenter(find.text(word)));
        await tester.pumpAndSettle();
        expect(_underlineOf(tester, word).$1.height, 2, reason: word);
        expect(
          _underlineOf(tester, word).$2,
          isSameColorAs(_white),
          reason: word,
        );
        await mouse.up();
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        expect(_underlineOf(tester, word).$1.height, 1, reason: word);
      }
    });

    for (final reducedMotion in [false, true]) {
      testWidgets('runs the underline thickness to twice over the fast '
          'duration and back, reduced motion $reducedMotion', (tester) async {
        await _show(
          tester,
          _scene(
            MediaPlate(child: _links()),
            picture: solidPicture(_black),
            reducedMotion: reducedMotion,
          ),
        );
        final rest = await _gapUnderline(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        double thickness() => _underlineOf(tester, _linkWord).$1.height;

        await mouse.moveTo(tester.getCenter(find.text(_linkWord)));
        await tester.pump();
        expect(thickness(), 1);
        await tester.pump(_fast ~/ 2);
        expect(thickness(), allOf(greaterThan(1), lessThan(2)));
        expect(
          await _gapUnderline(tester),
          allOf(greaterThan(rest * 1.1), lessThan(rest * 1.9)),
        );
        expect(_underlineOf(tester, _linkWord).$2, isSameColorAs(_white));
        await tester.pump(_fast);
        expect(thickness(), 2);

        await mouse.moveTo(Offset.zero);
        await tester.pump();
        await tester.pump(_fast ~/ 2);
        expect(thickness(), allOf(greaterThan(1), lessThan(2)));
        await tester.pumpAndSettle();
        expect(thickness(), 1);
      });
    }

    testWidgets('keeps its thickness off a plate while hovered', (
      tester,
    ) async {
      await _show(tester, _scene(_links(), picture: solidPicture(_black)));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text(_linkWord)));
      await tester.pumpAndSettle();

      final blue = _light.color.text.color.blue;
      final style = _drawnStyle(tester, _linkWord);
      final (line, color) = _underlineOf(tester, _linkWord);
      expect(style.color, blue);
      expect(line.height, 1);
      expect(color, isSameColorAs(blue.withValues(alpha: 0.6)));
      expect(_runningColor(tester), _light.color.text.defaults.primary);
    });

    testWidgets('has the color of the plain text beside it in every frame of '
        'the first reading and of a flip', (tester) async {
      void expectOneColor() {
        final plain = _textColor(tester, 'plain');
        expect(_runningColor(tester), plain);
        for (final word in [_linkWord, _inlineWord]) {
          final style = _drawnStyle(tester, word);
          expect(style.color, plain, reason: word);
          expect(
            _underlineOf(tester, word).$2,
            isSameColorAs(plain),
            reason: word,
          );
        }
        expect(_iconColor(tester, PhosphorIconsRegular.arrowSquareOut), plain);
      }

      Future<Set<Color>> watch() async {
        final seen = <Color>{};
        for (var frame = 0; frame < 40; frame++) {
          await pumpMediaGroundFrame(tester);
          expectOneColor();
          seen.add(_textColor(tester, 'plain'));
        }
        return seen;
      }

      Widget on(Color picture) =>
          _scene(MediaPlate(child: _links()), picture: solidPicture(picture));

      await tester.pumpWidget(on(_white));
      expectOneColor();
      final first = await watch();
      expect(first.last, _black);
      expect(first.where((color) => color.a > 0 && color.a < 1), isNotEmpty);

      await outlastLastReading(tester);
      await tester.pumpWidget(on(_black));
      final flip = await watch();
      expect(flip.last, _white);
      expect(flip.length, greaterThan(2));
    });

    testWidgets("keeps the app's own color, with a whole underline of it", (
      tester,
    ) async {
      await _show(
        tester,
        _scene(
          MediaPlate(
            child: _links(customStyle: const StratumLinkTextStyle(color: _red)),
          ),
          picture: solidPicture(_black),
        ),
      );

      final style = _drawnStyle(tester, _linkWord);
      expect(style.color, _red);
      expect(_underlineOf(tester, _linkWord).$2, isSameColorAs(_red));
      expect(_iconColor(tester, PhosphorIconsRegular.arrowSquareOut), _red);
    });

    testWidgets("keeps the app's own underline color", (tester) async {
      await _show(
        tester,
        _scene(
          MediaPlate(
            child: _links(
              customStyle: const StratumLinkTextStyle(underlineColor: _red),
            ),
          ),
          picture: solidPicture(_black),
        ),
      );

      final style = _drawnStyle(tester, _linkWord);
      expect(style.color, _white);
      expect(_underlineOf(tester, _linkWord).$2, isSameColorAs(_red));
    });

    testWidgets('draws no underline with underlined false', (tester) async {
      await _show(
        tester,
        _scene(
          MediaPlate(child: _links(underlined: false)),
          picture: solidPicture(_black),
        ),
      );

      expect(_underlines(tester, find.byType(StratumLinkText)), isEmpty);
      expect(_underlines(tester, find.byType(LinkifiedText)), hasLength(1));
    });

    testWidgets('keeps the plate color and a whole underline while disabled', (
      tester,
    ) async {
      await _show(
        tester,
        _scene(
          MediaPlate(
            child: _links(disabled: true, state: FullWidgetState.hovered),
          ),
          picture: solidPicture(_black),
        ),
      );

      for (final word in [_linkWord, _inlineWord]) {
        final style = _drawnStyle(tester, word);
        expect(style.color, _white, reason: word);
        final (line, color) = _underlineOf(tester, word);
        expect(color, isSameColorAs(_white), reason: word);
        expect(line.height, 1, reason: word);
      }
    });

    testWidgets("keeps the color of the caller's style on the running text", (
      tester,
    ) async {
      await _show(
        tester,
        _scene(
          MediaPlate(
            child: LinkifiedText(
              text: _running,
              style: const TextStyle(color: _red),
              onLinkPressed: (_) {},
            ),
          ),
          picture: solidPicture(_black),
        ),
      );

      expect(_runningColor(tester), _red);
      expect(_drawnStyle(tester, _inlineWord).color, _white);
    });

    /// The blue link with its idle underline, as off a plate.
    void expectBlue(WidgetTester tester) {
      final blue = _light.color.text.color.blue;
      for (final word in [_linkWord, _inlineWord]) {
        final style = _drawnStyle(tester, word);
        expect(style.color, blue, reason: word);
        expect(
          _underlineOf(tester, word).$2,
          isSameColorAs(blue.withValues(alpha: 0.2)),
          reason: word,
        );
      }
      expect(_runningColor(tester), _light.color.text.defaults.primary);
    }

    testWidgets('draws its own color, equal to the plate color, on a card '
        'that turns opaque around it', (tester) async {
      final theme = _themeWith(
        'color:\n  light:\n    text:\n      color:\n        blue: "#000000"',
      );
      Widget on({required bool isOpaque}) => _scene(
        MediaPlate(
          child: ContainerLayout(
            style: WidgetStyle(backgroundColor: isOpaque ? _white : null),
            child: _links(),
          ),
        ),
        picture: solidPicture(_white),
        theme: theme,
      );
      await _show(tester, on(isOpaque: false));
      expect(_drawnStyle(tester, _linkWord).color, _black);

      await _show(tester, on(isOpaque: true));

      for (final word in [_linkWord, _inlineWord]) {
        final style = _drawnStyle(tester, word);
        expect(style.color, _black, reason: word);
        expect(
          _underlineOf(tester, word).$2,
          isSameColorAs(_black.withValues(alpha: 0.2)),
          reason: word,
        );
      }
    });

    testWidgets('keeps the blue on an opaque card in the plate', (
      tester,
    ) async {
      await _show(
        tester,
        _scene(
          MediaPlate(
            child: ContainerLayout(
              style: const WidgetStyle(backgroundColor: _white),
              child: _links(),
            ),
          ),
          picture: solidPicture(_black),
        ),
      );

      expectBlue(tester);
    });

    for (final (name, open) in <(String, void Function(BuildContext))>[
      (
        'a dialog',
        (context) => showCenterModal<void>(
          context,
          builder: (_) => ModalLayout(body: _links()),
          semanticsLabel: 'Test',
        ).ignore(),
      ),
      (
        'a sheet',
        (context) => showSheetModal<void>(
          context,
          builder: (_) => _links(),
          semanticsLabel: 'Test',
        ).ignore(),
      ),
    ]) {
      testWidgets('keeps the blue in $name opened from the plate', (
        tester,
      ) async {
        const trigger = Key('trigger');
        await tester.pumpWidget(
          _app(_photoPage(const MediaPlate(child: SizedBox(key: trigger)))),
        );
        await tester.pumpAndSettle();

        open(tester.element(find.byKey(trigger)));
        await tester.pumpAndSettle();

        expectBlue(tester);
      });
    }

    testWidgets('keeps the blue in a popover opened from the plate', (
      tester,
    ) async {
      final popover = StratumOverlayController();
      addTearDown(popover.dispose);
      await tester.pumpWidget(
        _app(
          _photoPage(
            MediaPlate(
              child: AnchoredOverlay(
                controller: popover,
                side: StratumOverlaySide.bottom,
                overlayBuilder: (_, _, _) => _links(),
                child: const SizedBox.square(dimension: 20),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      popover.open();
      await tester.pumpAndSettle();

      expectBlue(tester);
    });
  });

  final pictures = <String, Widget Function()>{
    'white': () => solidPicture(_white),
    'black': () => solidPicture(_black),
    'gray': () => solidPicture(_midGray),
    'split': () => splitPicture(top: _white, bottom: _black),
    'checkerboard': () => checkerPicture(cell: 8),
  };
  for (final MapEntry(key: name, value: theme) in {
    'light': defaultThemeSet.light,
    'dark': defaultThemeSet.dark!,
    'high contrast light': defaultThemeSet.highContrastLight!,
    'high contrast dark': defaultThemeSet.highContrastDark!,
  }.entries) {
    testWidgets('contrast in every theme: $name', (tester) async {
      for (final MapEntry(key: kind, value: picture) in pictures.entries) {
        await _show(
          tester,
          _scene(
            // A space draws no pixel of its own.
            _StyledAbove(
              text: ' ',
              (caption) => MediaPlate(
                borderRadius: BorderRadius.zero,
                child: SizedBox(width: 100, height: 60, child: caption),
              ),
            ),
            picture: picture(),
            theme: theme,
          ),
        );

        final caption = _textColor(tester, ' ');
        final worst = (await _colorsIn(tester, tester.getRect(_plateBox)))
            .map((pixel) => _ratio(caption, pixel))
            .reduce((a, b) => a < b ? a : b);
        expect(worst, greaterThanOrEqualTo(4.5), reason: kind);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('contrast of a link in every theme: $name', (tester) async {
      const box = SizedBox(width: 160, height: 180);
      for (final MapEntry(key: kind, value: picture) in pictures.entries) {
        Widget on(Widget child) => _scene(
          MediaPlate(borderRadius: BorderRadius.zero, child: child),
          picture: picture(),
          theme: theme,
        );
        await _show(tester, on(box));
        final plate = await _colorsIn(tester, tester.getRect(_plateBox));
        await tester.pumpWidget(const SizedBox());

        await _show(
          tester,
          on(SizedBox(width: 160, height: 180, child: _links())),
        );
        final colors = [
          for (final word in [_linkWord, _inlineWord]) ...[
            _drawnStyle(tester, word).color!,
            _underlineOf(tester, word).$2,
          ],
          _iconColor(tester, PhosphorIconsRegular.arrowSquareOut),
        ];
        for (final color in colors) {
          final worst = plate
              .map((pixel) => _ratio(color, pixel))
              .reduce((a, b) => a < b ? a : b);
          expect(worst, greaterThanOrEqualTo(4.5), reason: kind);
        }
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}

class _Stateful extends StatefulWidget {
  const new();

  @override
  State<_Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<_Stateful> {
  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 20);
}
