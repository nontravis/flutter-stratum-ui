import 'dart:async';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_controls.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_parts_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../themes/system/system_style_fakes.dart';
import '../fakes/fake_stratum_theme.dart';
import '../fakes/media_ground_pictures.dart';
import '../fakes/rendered_pixels.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _red = Color(0xFFFF0000);
const _seeThroughRed = Color(0x80FF0000);

const _bodyKey = Key('body');
const _shot = Key('shot');

const _sheets = <ModalLayoutStyle>[
  ModalLayoutStyle.bottomSheet,
  ModalLayoutStyle.float,
];

StratumThemeData get _light => defaultThemeSet.light;

/// Content that hands its [picture] to the layout, as a component that fills
/// the top of a modal does.
class _Photo extends StatelessWidget {
  const new(this.picture);

  final Widget picture;

  @override
  Widget build(BuildContext context) {
    final link = ModalPartsScope.maybeOf(context)?.picture;
    final photo = SizedBox(key: _bodyKey, height: 240, child: picture);
    return link == null ? photo : MediaGroundPicture(link: link, child: photo);
  }
}

Widget _layout({
  required Widget body,
  ModalLayoutStyle style = ModalLayoutStyle.bottomSheet,
  bool showIndicatorSpace = false,
  bool? reachesTop,
  Widget? top,
  ModalLayoutCustomStyle? customStyle,
}) => ModalLayout(
  style: style,
  showIndicatorSpace: showIndicatorSpace,
  reachesTop: reachesTop,
  top: top,
  body: body,
  customStyle: customStyle,
  onClose: () {},
);

Widget _host(Widget child, {StratumThemeData? theme}) => themedHost(
  RepaintBoundary(
    key: _shot,
    child: ModalPageHeaderScope(builder: buildModalPageHeader, child: child),
  ),
  theme: theme ?? _light,
);

Finder get _surface => find
    .descendant(
      of: find.byType(ModalLayout),
      matching: find.byType(AnimatedStyledBox),
    )
    .first;

/// The top edge of the painted surface, inside a floating sheet's margin.
double _surfaceTop(WidgetTester tester) => tester
    .getTopLeft(
      find.descendant(of: _surface, matching: find.byType(DecoratedBox)).first,
    )
    .dy;

Finder _part(String label) => find.byWidgetPredicate(
  (widget) => widget is ContainerLayout && widget.semantics?.label == label,
);

Finder get _close => _part('Close');
Finder get _glyph => find.byIcon(PhosphorIconsRegular.x);

Finder get _pill => find.byWidgetPredicate(
  (widget) =>
      widget is ContainerLayout &&
      widget.style?.width == 40 &&
      widget.style?.height == 4,
);

/// The colors [part] paints rounded shapes in, the unseen ones left out.
List<Color> _fillsOf(WidgetTester tester, Finder part) {
  final colors = <Color>[];
  expect(
    tester.renderObject(part),
    paints..everything((method, arguments) {
      if (method == #drawRRect) {
        final color = (arguments[1] as Paint).color;
        if (color.a > 0) colors.add(color);
      }
      return true;
    }),
  );
  return colors;
}

/// The box around the pill, whose fill lies under it on a picture.
Finder get _pillPlate =>
    find.ancestor(of: _pill, matching: find.byType(ContainerLayout)).first;

Color _glyphColor(WidgetTester tester) => tester.widget<Icon>(_glyph).color!;

void _expectCloseTone(WidgetTester tester, MediaTone tone, {String? reason}) {
  final look = mediaLookOf(tone, plateOpacity: _light.opacity.mediaPlate);
  expect(_fillsOf(tester, _close), [isSameColorAs(look.fill)], reason: reason);
  expect(_glyphColor(tester), isSameColorAs(look.content), reason: reason);
}

void _expectHandleTone(WidgetTester tester, MediaTone tone, {String? reason}) {
  final look = mediaLookOf(tone, plateOpacity: _light.opacity.mediaPlate);
  expect(_fillsOf(tester, _pillPlate), [
    isSameColorAs(look.fill),
    isSameColorAs(look.content),
  ], reason: reason);
}

void _expectPlainHandle(WidgetTester tester, {String? reason}) => expect(
  _fillsOf(tester, _pill),
  [isSameColorAs(_light.color.misc.sheetHandle)],
  reason: reason,
);

void _expectPlainControl(
  WidgetTester tester,
  ModalLayoutStyle style, {
  String? reason,
}) {
  if (style != ModalLayoutStyle.modal) {
    return expect(_fillsOf(tester, _pillPlate), [
      isSameColorAs(_light.color.misc.sheetHandle),
    ], reason: reason);
  }
  expect(_fillsOf(tester, _close), isEmpty, reason: reason);
  expect(
    _glyphColor(tester),
    isSameColorAs(_light.color.icon.defaults.secondary),
    reason: reason,
  );
}

/// A layout 300 px high whose content, a [picture] 240 px high after [above],
/// scrolls.
Widget _scrollingLayout(
  ModalLayoutStyle style,
  Widget picture, {
  double above = 0,
}) => SizedBox(
  height: 300,
  child: _layout(
    style: style,
    body: Column(
      children: [
        SizedBox(height: above),
        _Photo(picture),
        const SizedBox(height: 600),
      ],
    ),
  ),
);

ScrollPosition _scrollOf(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(ModalLayout),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

/// How far the content scrolls until the picture ends in the middle of the
/// control of [style].
double _halfOff(WidgetTester tester, ModalLayoutStyle style) =>
    tester.getRect(find.byKey(_bodyKey)).bottom -
    tester.getCenter(style == ModalLayoutStyle.modal ? _glyph : _pill).dy;

Future<void> _settleLook(WidgetTester tester) async {
  await tester.pump();
  await settleMediaGround(tester);
  await tester.pump(const Duration(milliseconds: 300));
}

/// Each look over a picture: the layout's style and what checks its control.
final _controls =
    <
      (
        ModalLayoutStyle,
        void Function(WidgetTester, MediaTone, {String? reason}),
      )
    >[
      (ModalLayoutStyle.modal, _expectCloseTone),
      for (final sheet in _sheets) (sheet, _expectHandleTone),
    ];

void main() {
  group('with no indicator space', () {
    for (final style in _sheets) {
      testWidgets('a ${style.name} starts its content at its top edge, with '
          'the handle over it at its own place', (tester) async {
        Future<(double, double)> placesWith({required bool space}) async {
          await tester.pumpWidget(
            _host(
              _layout(
                style: style,
                showIndicatorSpace: space,
                body: const SizedBox(key: _bodyKey, height: 200),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final top = _surfaceTop(tester);
          return (
            tester.getTopLeft(find.byKey(_bodyKey)).dy - top,
            tester.getCenter(_pill).dy - top,
          );
        }

        expect(await placesWith(space: true), (24, 20));
        expect(await placesWith(space: false), (0, 20));
      });
    }

    testWidgets('a centered modal looks as it does with it', (tester) async {
      for (final space in [true, false]) {
        await tester.pumpWidget(
          _host(
            _layout(
              style: ModalLayoutStyle.modal,
              showIndicatorSpace: space,
              body: const SizedBox(key: _bodyKey, height: 200),
            ),
          ),
        );
        expect(
          tester.getTopLeft(find.byKey(_bodyKey)).dy,
          _surfaceTop(tester),
          reason: '$space',
        );
        expect(_pill, findsNothing, reason: '$space');
      }
    });

    testWidgets('a centered modal still keeps clear of the status bar when '
        'told to', (tester) async {
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(padding: const EdgeInsets.only(top: 40)),
              child: const ModalLayout(
                style: ModalLayoutStyle.modal,
                showIndicatorSpace: false,
                safeArea: true,
                body: SizedBox(key: _bodyKey, height: 200),
              ),
            ),
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.byKey(_bodyKey)).dy - _surfaceTop(tester),
        40,
      );
    });

    testWidgets('a sheet at the status bar keeps its content at its top edge '
        'and its handle under the bar', (tester) async {
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(padding: const EdgeInsets.only(top: 40)),
              child: _layout(
                reachesTop: true,
                body: const SizedBox(key: _bodyKey, height: 200),
              ),
            ),
          ),
        ),
      );

      final top = _surfaceTop(tester);
      expect(tester.getTopLeft(find.byKey(_bodyKey)).dy, top);
      expect(tester.getCenter(_pill).dy - top, 40 + 20);
    });

    testWidgets('a page pushed over the first one starts under the handle', (
      tester,
    ) async {
      late BuildContext inside;
      await tester.pumpWidget(
        _host(
          _layout(
            body: Builder(
              builder: (context) {
                inside = context;
                return const SizedBox(key: _bodyKey, height: 200);
              },
            ),
          ),
        ),
      );
      unawaited(
        ModalPages.of(inside).push<void>(
          const ModalPage(title: 'Terms', body: SizedBox(height: 100)),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.byType(ModalPageHeader)).dy -
            _surfaceTop(tester),
        24,
      );
    });

    testWidgets('the handle keeps its target, its tap, and its label', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var closed = 0;
      await tester.pumpWidget(
        _host(
          ModalLayout(
            style: ModalLayoutStyle.bottomSheet,
            showIndicatorSpace: false,
            onClose: () => closed++,
            body: const SizedBox(height: 200),
          ),
        ),
      );

      final target = tester.getRect(_part('Dismiss'));
      expect(target.center.dx, tester.getCenter(_pill).dx);
      expect(target.contains(tester.getCenter(_pill)), isTrue);
      expect(target.size.shortestSide, greaterThanOrEqualTo(48));
      await tester.tapAt(tester.getCenter(_pill));
      expect(closed, 1);
      expect(find.bySemanticsLabel('Dismiss'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('over a picture', () {
    for (final (style, expectTone) in _controls) {
      testWidgets('the control of a ${style.name} takes the faint look on a '
          'bright one and the strong look on a dark one', (tester) async {
        for (final (color, tone) in [
          (_white, MediaTone.faint),
          (_black, MediaTone.strong),
        ]) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            _host(_layout(style: style, body: _Photo(solidPicture(color)))),
          );
          await _settleLook(tester);

          expectTone(tester, tone);
        }
      });

      testWidgets('the control of a ${style.name} takes the strong look in the '
          'first frame while the picture is held', (tester) async {
        await tester.pumpWidget(
          _host(
            _layout(
              style: style,
              body: _Photo(MediaGroundHold(child: solidPicture(_white))),
            ),
          ),
        );

        expectTone(tester, MediaTone.strong);
      });

      testWidgets('the control of a ${style.name} draws nothing until the '
          'first reading, then fades in in one color', (tester) async {
        await tester.pumpWidget(
          _host(_layout(style: style, body: _Photo(solidPicture(_white)))),
        );
        final part = style == ModalLayoutStyle.modal ? _close : _pillPlate;
        List<Color> drawn() => [
          ..._fillsOf(tester, part),
          if (style == ModalLayoutStyle.modal)
            if (_glyphColor(tester) case final color when color.a > 0) color,
        ];
        expect(drawn(), isEmpty);

        final strengths = <double>[];
        for (var frame = 0; frame < 40; frame++) {
          await pumpMediaGroundFrame(tester);
          final colors = drawn();
          expect(
            colors.map((c) => (c.r, c.g, c.b)).toSet().difference({
              (0.0, 0.0, 0.0),
            }),
            isEmpty,
          );
          if (colors.isNotEmpty) strengths.add(colors.last.a);
        }
        expect(strengths, [...strengths]..sort());
        expect(strengths.first, lessThan(1));
        expectTone(tester, MediaTone.faint);
      });
    }

    for (final (style, expectTone) in _controls) {
      testWidgets('the control of a ${style.name} fades out of the look as the '
          'picture scrolls away, and back into it', (tester) async {
        await tester.pumpWidget(
          _host(_scrollingLayout(style, solidPicture(_black))),
        );
        await _settleLook(tester);
        expectTone(tester, MediaTone.strong);
        final part = style == ModalLayoutStyle.modal ? _close : _pillPlate;
        final fill = mediaLookOf(
          MediaTone.strong,
          plateOpacity: _light.opacity.mediaPlate,
        ).fill;

        _scrollOf(tester).jumpTo(300);
        await tester.pump();
        final strengths = <double>[];
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(mediaGroundFrame);
          strengths.add(_fillsOf(tester, part).firstOrNull?.a ?? 0);
        }
        expect(
          strengths.where((alpha) => alpha > 0 && alpha < fill.a),
          isNotEmpty,
        );
        await tester.pumpAndSettle();
        _expectPlainControl(tester, style);

        _scrollOf(tester).jumpTo(0);
        await tester.pumpAndSettle();
        expectTone(tester, MediaTone.strong);
      });

      testWidgets('the control of a ${style.name} partly on the picture takes '
          'the look of that part', (tester) async {
        for (final (color, tone) in [
          (_white, MediaTone.faint),
          (_black, MediaTone.strong),
        ]) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            _host(_scrollingLayout(style, solidPicture(color))),
          );
          await _settleLook(tester);

          _scrollOf(tester).jumpTo(_halfOff(tester, style));
          await tester.pumpAndSettle();
          expectTone(tester, tone, reason: '$color');
        }
      });

      testWidgets('the control of a ${style.name} over content above the '
          'picture keeps its own look until the picture scrolls under it', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(_scrollingLayout(style, solidPicture(_black), above: 80)),
        );
        await _settleLook(tester);
        _expectPlainControl(tester, style);

        _scrollOf(tester).jumpTo(80);
        await tester.pumpAndSettle();
        expectTone(tester, MediaTone.strong);
      });

      testWidgets('a ${style.name} with a picture at rest asks for no frame '
          'and rebuilds nothing in one', (tester) async {
        await tester.pumpWidget(
          _host(_scrollingLayout(style, solidPicture(_white))),
        );
        for (final offset in [0.0, 300.0]) {
          _scrollOf(tester).jumpTo(offset);
          await _settleLook(tester);
          await tester.pumpAndSettle();
          expect(tester.binding.hasScheduledFrame, isFalse, reason: '$offset');

          final rebuilt = <Type>[];
          debugOnRebuildDirtyWidget = (element, _) =>
              rebuilt.add(element.widget.runtimeType);
          await tester.pump(mediaGroundFrame);
          await tester.pump(mediaGroundFrame);
          debugOnRebuildDirtyWidget = null;
          expect(rebuilt, isEmpty, reason: '$offset');
          expect(tester.binding.hasScheduledFrame, isFalse, reason: '$offset');
        }
      });
    }

    testWidgets('hover and press lay the look of the picture on the close '
        'button', (tester) async {
      await tester.pumpWidget(
        _host(
          _layout(
            style: ModalLayoutStyle.modal,
            body: _Photo(solidPicture(_black)),
          ),
        ),
      );
      await _settleLook(tester);
      final look = mediaLookOf(
        MediaTone.strong,
        plateOpacity: _light.opacity.mediaPlate,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(_glyph));
      await tester.pumpAndSettle();
      expect(_fillsOf(tester, _close), [isSameColorAs(look.hoverFill)]);

      await mouse.down(tester.getCenter(_glyph));
      await tester.pumpAndSettle();
      expect(_fillsOf(tester, _close), [isSameColorAs(look.pressFill)]);
      expect(_glyphColor(tester), isSameColorAs(look.content));
    });

    testWidgets('a handle in its own space keeps the color of the theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _layout(showIndicatorSpace: true, body: _Photo(solidPicture(_black))),
        ),
      );
      await _settleLook(tester);

      _expectPlainHandle(tester);
    });

    testWidgets('a close button over a top slot keeps its own look', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _layout(
            style: ModalLayoutStyle.modal,
            top: const SizedBox(height: 60),
            body: _Photo(solidPicture(_black)),
          ),
        ),
      );
      await _settleLook(tester);

      expect(_fillsOf(tester, _close), isEmpty);
      expect(
        _glyphColor(tester),
        isSameColorAs(_light.color.icon.defaults.secondary),
      );
    });

    testWidgets('the handle leaves the look while a pushed page shows, and '
        'takes it again after', (tester) async {
      await tester.pumpWidget(
        _host(_layout(body: _Photo(solidPicture(_black)))),
      );
      await _settleLook(tester);
      _expectHandleTone(tester, MediaTone.strong);
      final pages = ModalPages.of(tester.element(find.byKey(_bodyKey)));

      unawaited(
        pages.push<void>(
          const ModalPage(title: 'Terms', body: SizedBox(height: 100)),
        ),
      );
      await tester.pumpAndSettle();
      _expectPlainHandle(tester);

      pages.pop<void>();
      await tester.pumpAndSettle();
      await _settleLook(tester);
      _expectHandleTone(tester, MediaTone.strong);
    });

    testWidgets('a layout on a ground of the app keeps its own looks', (
      tester,
    ) async {
      for (final style in ModalLayoutStyle.values) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(
            MediaGround(
              media: solidPicture(_black),
              child: Center(
                child: _layout(style: style, body: const SizedBox(height: 200)),
              ),
            ),
          ),
        );
        await _settleLook(tester);

        if (style == ModalLayoutStyle.modal) {
          expect(_fillsOf(tester, _close), isEmpty);
          expect(
            _glyphColor(tester),
            isSameColorAs(_light.color.icon.defaults.secondary),
          );
        } else {
          _expectPlainHandle(tester, reason: style.name);
        }
      }
    });

    testWidgets("a color of the app's own wins over the look", (tester) async {
      await tester.pumpWidget(
        _host(
          _layout(
            body: _Photo(solidPicture(_white)),
            customStyle: const ModalLayoutCustomStyle(
              handle: WidgetStyle(backgroundColor: _red),
            ),
          ),
        ),
      );
      await _settleLook(tester);
      expect(_fillsOf(tester, _pill), [isSameColorAs(_red)]);

      for (final (fill, glyph) in [
        (_red, _light.color.icon.defaults.secondary),
        (_seeThroughRed, _black),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(
            _layout(
              style: ModalLayoutStyle.modal,
              body: _Photo(solidPicture(_white)),
              customStyle: ModalLayoutCustomStyle(
                close: WidgetStyle(backgroundColor: fill),
              ),
            ),
          ),
        );
        await _settleLook(tester);

        expect(_fillsOf(tester, _close), [isSameColorAs(fill)]);
        expect(_glyphColor(tester), isSameColorAs(glyph), reason: '$fill');
      }
    });

    testWidgets('contrast in every theme: the handle holds 3:1 on a white, a '
        'black, and a half white, half black picture', (tester) async {
      final pictures = {
        'white': solidPicture(_white),
        'black': solidPicture(_black),
        'gray': solidPicture(const Color(0xFF808080)),
        // The colors meet under the pill.
        'half': const Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ColoredBox(color: _white)),
            Expanded(child: ColoredBox(color: _black)),
          ],
        ),
      };
      for (final theme in [
        defaultThemeSet.light,
        defaultThemeSet.dark!,
        defaultThemeSet.highContrastLight!,
        defaultThemeSet.highContrastDark!,
      ]) {
        for (final MapEntry(key: name, value: picture) in pictures.entries) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            _host(_layout(body: _Photo(picture)), theme: theme),
          );
          await _settleLook(tester);

          final pill = tester.getRect(_pill);
          final color = _fillsOf(tester, _pill).single;
          expect(color.a, 1);
          final origin = tester.getTopLeft(find.byKey(_shot));
          final page = await pixelsOf(tester, find.byKey(_shot));
          Color at(Offset global) {
            final spot = global - origin;
            final offset = (spot.dy.floor() * page.width + spot.dx.floor()) * 4;
            return Color.fromARGB(
              255,
              page.rgba[offset],
              page.rgba[offset + 1],
              page.rgba[offset + 2],
            );
          }

          // Two pixels clear of the pill, along its top and bottom edges.
          final ratios = [
            for (var x = pill.left + 2.5; x < pill.right - 2; x++)
              for (final y in [pill.top - 1.5, pill.bottom + 1.5])
                contrastRatio(color, at(Offset(x, y))),
          ];
          expect(
            ratios,
            everyElement(greaterThanOrEqualTo(3)),
            reason: '$name ${theme.color.background.defaults.normal}',
          );
        }
      }
    });

    testWidgets('keyboard and focus: the focused handle shows a white and a '
        'black ring line', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(
        _host(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(
                autofocus: true,
                child: _layout(body: _Photo(solidPicture(_black))),
              ),
            ),
          ),
        ),
      );
      await _settleLook(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final rings = <Color>{};
      expect(
        tester.renderObject(_part('Dismiss')),
        paints..everything((method, arguments) {
          if (method == #drawDRRect) {
            rings.add(arguments.whereType<Paint>().single.color);
          }
          return true;
        }),
      );
      expect(
        rings,
        containsAll([isSameColorAs(_white), isSameColorAs(_black)]),
      );
    });

    testWidgets('the content keeps its state when the space comes and goes', (
      tester,
    ) async {
      Future<Element> elementWith({required bool space}) async {
        await tester.pumpWidget(
          _host(
            _layout(
              showIndicatorSpace: space,
              body: const _Kept(key: _bodyKey),
            ),
          ),
        );
        return tester.element(find.byKey(_bodyKey));
      }

      final first = await elementWith(space: true);
      expect(await elementWith(space: false), same(first));
    });
  });

  group('a sheet with its picture under the status bar', () {
    /// Opens a sheet taller than the window with [picture] at its top.
    Future<void> openTall(
      WidgetTester tester,
      Widget picture, {
      ThemeMode themeMode = ThemeMode.light,
    }) async {
      systemBarsView(tester);
      tester.view
        ..physicalSize = const Size(1170, 1500)
        ..devicePixelRatio = 3
        // A sheet hands its content the insets of the view padding.
        ..viewPadding = const FakeViewPadding(top: 72, bottom: 48);
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        systemStyleApp(
          navigatorKey: navigator,
          themeMode: themeMode,
          home: const SizedBox.expand(),
        ),
      );
      unawaited(
        showSheetModal<void>(
          navigator.currentContext!,
          builder: (_) => ModalLayout(
            showIndicatorSpace: false,
            body: Column(
              children: [_Photo(picture), const SizedBox(height: 900)],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _settleLook(tester);
      expect(tester.getTopLeft(find.byKey(_bodyKey)).dy, 0);
    }

    Future<void> scrollTo(WidgetTester tester, double offset) async {
      _scrollOf(tester).jumpTo(offset);
      await tester.pumpAndSettle();
    }

    testWidgets('contrast in every theme: the bar icons hold 3:1 on a dark and '
        'on a bright one, and on the surface once it scrolled away', (
      tester,
    ) async {
      for (final (mode, theme) in [
        (ThemeMode.light, defaultThemeSet.light),
        (ThemeMode.dark, defaultThemeSet.dark!),
      ]) {
        for (final color in [_white, _black]) {
          final reason = '$mode $color';
          await openTall(tester, solidPicture(color), themeMode: mode);
          expect(
            contrastRatio(latestStatusIconColor(), color),
            greaterThanOrEqualTo(3),
            reason: reason,
          );

          await scrollTo(tester, 300);
          expect(
            contrastRatio(
              latestStatusIconColor(),
              theme.color.background.defaults.normal,
            ),
            greaterThanOrEqualTo(3),
            reason: reason,
          );

          await scrollTo(tester, 0);
          expect(
            contrastRatio(latestStatusIconColor(), color),
            greaterThanOrEqualTo(3),
            reason: reason,
          );
        }
      }
    });

    testWidgets('gives the bar icons the reading of the part under the bar', (
      tester,
    ) async {
      await openTall(tester, splitPicture(top: _white, bottom: _black));
      expect(latestStatusIconColor(), _black);

      await scrollTo(tester, 150);
      expect(latestStatusIconColor(), _white);
    });

    testWidgets('gives the bar icons back to the surface while a stand-in '
        "holds the picture's place", (tester) async {
      final isHeld = ValueNotifier(false);
      addTearDown(isHeld.dispose);
      await openTall(
        tester,
        ValueListenableBuilder(
          valueListenable: isHeld,
          builder: (_, held, picture) =>
              held ? MediaGroundHold(child: picture) : picture!,
          child: solidPicture(_black),
        ),
      );
      expect(latestStatusIconColor(), _white);

      isHeld.value = true;
      await tester.pumpAndSettle();
      expect(latestStatusIconColor(), _black);
    });
  });

  testWidgets('with no picture the close button and the handle ignore the '
      'ticker mode', (tester) async {
    for (final style in ModalLayoutStyle.values) {
      final layout = _layout(style: style, body: const SizedBox(height: 200));
      Widget page({required bool ticks}) =>
          _host(TickerMode(enabled: ticks, child: layout));
      await tester.pumpWidget(page(ticks: true));
      final rebuilt = <Type>{};
      debugOnRebuildDirtyWidget = (element, _) =>
          rebuilt.add(element.widget.runtimeType);
      await tester.pumpWidget(page(ticks: false));
      debugOnRebuildDirtyWidget = null;

      expect(
        rebuilt.intersection({ModalLayoutCloseButton, ModalHandlePill}),
        isEmpty,
        reason: style.name,
      );
    }
  });

  testWidgets('a close button style from the scope sets each of its fields', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        ModalPartsScope(
          closeButtonStyle: const StratumModalCloseButtonCustomStyle(
            side: 44,
            glyphSide: 12,
            borderRadius: BorderRadius.all(Radius.circular(3)),
            background: _red,
            foreground: _white,
            borderColor: _black,
          ),
          child: _layout(
            style: ModalLayoutStyle.modal,
            body: const SizedBox(height: 200),
          ),
        ),
      ),
    );

    expect(_glyphColor(tester), _white);
    expect(tester.getSize(_glyph), const Size.square(12));
    final shapes = <RRect>[];
    expect(
      tester.renderObject(_close),
      paints..everything((method, arguments) {
        if (method == #drawRRect &&
            (arguments[1] as Paint).color.toARGB32() == _red.toARGB32()) {
          shapes.add(arguments[0] as RRect);
        }
        return true;
      }),
    );
    expect(shapes.single.width, 44);
    expect(shapes.single.tlRadiusX, 3);
    expect(
      tester.widget<ContainerLayout>(_close).style?.border?.top.color,
      _black,
    );
  });
}

class _Kept extends StatefulWidget {
  const new({super.key});

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  Widget build(BuildContext context) => const SizedBox(height: 200);
}
