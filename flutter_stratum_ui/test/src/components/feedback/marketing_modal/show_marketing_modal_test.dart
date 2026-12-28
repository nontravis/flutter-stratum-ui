import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_controls.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/show_marketing_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/media_ground_pictures.dart';
import '../message_look_helpers.dart';

const _phone = Size(400, 844);
const _wide = Size(1000, 900);

const _title = 'Try the new editor';
const _description = 'Write faster with shortcuts.';
const _primary = 'Try it';
const _secondary = 'Later';
const _tertiary = 'Learn more';
const _open = 'Open';

const _mediaKey = Key('media');
const _illustrationKey = Key('illustration');
const _contentKey = Key('content');
const _survey = Text('How did we do?');

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// The window and the screen corners that pick each look.
const _looks = <(Size, double?, ModalLayoutStyle)>[
  (_wide, null, ModalLayoutStyle.modal),
  (_phone, 40, ModalLayoutStyle.float),
  (_phone, null, ModalLayoutStyle.bottomSheet),
];

const _sheetLooks = <(Size, double?, ModalLayoutStyle)>[
  (_phone, 40, ModalLayoutStyle.float),
  (_phone, null, ModalLayoutStyle.bottomSheet),
];

enum _Graphic { icon, illustration, media }

void _resize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
}

/// Pumps an app whose one page holds a focusable opener.
Future<void> _pumpApp(
  WidgetTester tester,
  Size size, {
  double? screenRadius,
  MediaQueryData Function(MediaQueryData data)? media,
  StratumThemeData? theme,
  Widget? home,
}) async {
  _resize(tester, size);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: _black,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) {
        var data = MediaQuery.of(context);
        if (screenRadius != null) {
          data = data.applyDisplayCornerRadii(
            BorderRadius.circular(screenRadius),
          );
        }
        return MediaQuery(
          data: media?.call(data) ?? data,
          child: StratumThemeApplication(
            themes: StratumThemeSet(light: theme ?? defaultThemeSet.light),
            themeMode: ThemeMode.light,
            child: ModalPageHeaderScope(
              builder: buildModalPageHeader,
              child: child!,
            ),
          ),
        );
      },
      home:
          home ??
          Align(
            alignment: Alignment.topLeft,
            child: StratumButton(label: _open, onPressed: () {}),
          ),
    ),
  );
}

BuildContext _pageContext(WidgetTester tester) =>
    tester.element(find.text(_open, skipOffstage: false));

StratumButton _button(
  String label, {
  StratumButtonStyle? style,
  VoidCallback? onPressed,
  bool disabled = false,
}) => StratumButton(
  label: label,
  style: style,
  disabled: disabled,
  onPressed: onPressed ?? () {},
);

StratumMarketingModal _modal({
  _Graphic graphic = _Graphic.icon,
  StratumMarketingModalPosition position = StratumMarketingModalPosition.start,
  String description = _description,
  Widget? media,
  Widget? content,
  StratumTextInput? textInput,
  bool hasButtons = true,
  StratumButton? primaryButton,
  StratumButton? secondaryButton,
  StratumButton? tertiaryButton,
  StratumBottomActionsPosition? actionsPosition,
  ModalLayoutSize? layoutSize,
  bool showClose = true,
  VoidCallback? onClose,
  ModalLayoutCustomStyle? customStyle,
  StratumModalCloseButtonCustomStyle? closeButtonStyle,
}) => StratumMarketingModal(
  title: _title,
  description: description,
  position: position,
  illustration: graphic == _Graphic.illustration
      ? const SizedBox.expand(key: _illustrationKey)
      : null,
  media: graphic == _Graphic.media
      ? KeyedSubtree(key: _mediaKey, child: media ?? solidPicture(_white))
      : null,
  content: content,
  textInput: textInput,
  primaryButton: primaryButton ?? (hasButtons ? _button(_primary) : null),
  secondaryButton: secondaryButton ?? (hasButtons ? _button(_secondary) : null),
  tertiaryButton: tertiaryButton,
  actionsPosition: actionsPosition,
  layoutSize: layoutSize,
  showClose: showClose,
  onClose: onClose,
  customStyle: customStyle,
  closeButtonStyle: closeButtonStyle,
);

/// Opens [modal] with its own call and lets it settle.
Future<Future<Object?>> _show(
  WidgetTester tester,
  Widget modal, {
  String? semanticsLabel,
}) async {
  final result = showMarketingModal<Object?>(
    _pageContext(tester),
    semanticsLabel: semanticsLabel,
    builder: (_) => modal,
  );
  await tester.pumpAndSettle();
  return result;
}

Finder get _marketing => find.byType(StratumMarketingModal);
Finder get _close => find.byType(ModalLayoutCloseButton);

Rect _surface(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find
            .descendant(
              of: find.byType(ModalLayout),
              matching: find.byType(AnimatedStyledBox),
            )
            .first,
        matching: find.byType(DecoratedBox),
      )
      .first,
);

/// The brand circle, else the box of the illustration or the media.
Rect _graphicRect(WidgetTester tester, _Graphic graphic) => switch (graphic) {
  _Graphic.icon => Rect.fromCenter(
    center: tester.getCenter(find.byIcon(PhosphorIconsFill.lightbulbFilament)),
    width: 72,
    height: 72,
  ),
  _Graphic.illustration => tester.getRect(find.byKey(_illustrationKey)),
  _Graphic.media => tester.getRect(find.byKey(_mediaKey)),
};

/// The look on screen: a sheet has a handle, and lies on the window's bottom
/// edge or floats 8 px above it.
ModalLayoutStyle _drawnLook(WidgetTester tester) {
  if (find.byType(ModalHandlePill).evaluate().isEmpty) {
    return ModalLayoutStyle.modal;
  }
  final gap = tester.view.physicalSize.height - _surface(tester).bottom;
  return switch (gap) {
    0 => ModalLayoutStyle.bottomSheet,
    8 => ModalLayoutStyle.float,
    _ => fail('a sheet $gap px above the bottom edge'),
  };
}

SemanticsData _routeNode() => find.semantics
    .byPredicate((node) {
      final flags = node.getSemanticsData().flagsCollection;
      return flags.scopesRoute && flags.namesRoute;
    })
    .evaluate()
    .single
    .getSemanticsData();

/// The label of the focused button; null with the focus on no button.
String? get _focusedLabel => FocusManager.instance.primaryFocus?.context
    ?.findAncestorWidgetOfExactType<StratumButton>()
    ?.label;

bool get _isFieldFocused =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumTextInput>() !=
    null;

/// Whether the focus is somewhere in the route of the modal.
bool _isFocusInRoute(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused != null &&
      ModalRoute.of(focused) == ModalRoute.of(tester.element(_marketing));
}

class _Kept extends StatefulWidget {
  const new({super.key});

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  Widget build(BuildContext context) => const SizedBox(height: 48);
}

void main() {
  group('the look', () {
    for (final (size, radius, look) in _looks) {
      testWidgets('its own call picks ${look.name} at ${size.width.toInt()} px '
          'with a corner of $radius, over a backdrop', (tester) async {
        await _pumpApp(tester, size, screenRadius: radius);
        await _show(tester, _modal());

        expect(_drawnLook(tester), look);
        expect(tester.widget<Scrim>(find.byType(Scrim)).showBackground, isTrue);
      });
    }

    testWidgets('a picture in the media slot of a sheet or a centered modal '
        'draws no corner of its own', (tester) async {
      for (final size in [_wide, _phone]) {
        for (final position in StratumMarketingModalPosition.values) {
          await tester.pumpWidget(const SizedBox.shrink());
          await _pumpApp(tester, size);
          await _show(
            tester,
            StratumMarketingModal(
              title: _title,
              description: _description,
              position: position,
              media: const StratumImage(image: null, semanticLabel: 'Art'),
            ),
          );

          final box = tester.widget<StackLayout>(
            find
                .descendant(
                  of: find.byType(StratumImage),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is StackLayout &&
                        widget.style?.borderRadius != null,
                  ),
                )
                .first,
          );
          expect(
            box.style!.borderRadius,
            BorderRadius.zero,
            reason: '$size, $position',
          );
        }
      }
    });

    testWidgets('each of the other calls keeps its look at every width', (
      tester,
    ) async {
      for (final size in [_wide, _phone]) {
        await _pumpApp(tester, size);
        for (final (look, call) in [
          (ModalLayoutStyle.modal, showCenterModal<void>),
          (ModalLayoutStyle.float, showFloatModal<void>),
          (ModalLayoutStyle.bottomSheet, showSheetModal<void>),
        ]) {
          unawaited(call(_pageContext(tester), builder: (_) => _modal()));
          await tester.pumpAndSettle();

          expect(_drawnLook(tester), look, reason: '$size');
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('an empty label asserts with the name of this call', (
      tester,
    ) async {
      await _pumpApp(tester, _wide);

      expect(
        () => showMarketingModal<void>(
          _pageContext(tester),
          semanticsLabel: '',
          builder: (_) => _modal(),
        ),
        throwsAssertionNaming('showMarketingModal semanticsLabel'),
      );
    });

    testWidgets('opens on the root navigator unless told otherwise', (
      tester,
    ) async {
      final nearest = GlobalKey<NavigatorState>();
      await _pumpApp(
        tester,
        _wide,
        home: Navigator(
          key: nearest,
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
      );
      for (final useRoot in [true, false]) {
        unawaited(
          showMarketingModal<void>(
            nearest.currentContext!,
            useRootNavigator: useRoot,
            builder: (_) => _modal(),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(of: find.byKey(nearest), matching: _marketing),
          useRoot ? findsNothing : findsOneWidget,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
    });
  });

  group('centered', () {
    testWidgets('is as wide as its graphic and position ask, or as the size '
        'the app sets', (tester) async {
      await _pumpApp(tester, _wide);
      const top = StratumMarketingModalPosition.top;
      for (final graphic in _Graphic.values) {
        for (final position in StratumMarketingModalPosition.values) {
          await _show(tester, _modal(graphic: graphic, position: position));

          expect(
            _surface(tester).width,
            position == top
                ? 400
                : graphic == _Graphic.media
                ? 800
                : 600,
            reason: '$graphic $position',
          );
          final art = _graphicRect(tester, graphic);
          final title = tester.getRect(find.text(_title));
          expect(
            art.bottom <= title.top,
            position == top,
            reason: '$graphic $position',
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
        }
      }

      await _show(tester, _modal(layoutSize: ModalLayoutSize.huge));
      expect(_surface(tester).width, 800);
      expect(tester.widget<Text>(find.text(_title)).textAlign, TextAlign.start);
    });

    testWidgets('takes the whole top look with less room than its width', (
      tester,
    ) async {
      // The layout keeps 20 px clear at each side of the window.
      for (final (graphic, width) in [
        (_Graphic.icon, 600.0),
        (_Graphic.illustration, 600.0),
        (_Graphic.media, 800.0),
      ]) {
        for (final (window, isTop) in [
          (width + 40, false),
          (width + 39, true),
        ]) {
          await _pumpApp(tester, Size(window, 900));
          unawaited(
            showCenterModal<void>(
              _pageContext(tester),
              builder: (_) => _modal(graphic: graphic),
            ),
          );
          await tester.pumpAndSettle();

          final reason = '$graphic $window';
          expect(_surface(tester).width, isTop ? 400 : width, reason: reason);
          expect(
            tester.widget<Text>(find.text(_title)).textAlign,
            isTop ? TextAlign.center : TextAlign.start,
            reason: reason,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('shows a close button unless told not to', (tester) async {
      await _pumpApp(tester, _wide);
      for (final showClose in [true, false]) {
        await _show(tester, _modal(showClose: showClose));

        expect(_close, showClose ? findsOneWidget : findsNothing);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a close handler that opens a route closes nothing', (
      tester,
    ) async {
      await _pumpApp(tester, _wide);
      final page = _pageContext(tester);
      var isDone = false;
      final result = await _show(
        tester,
        _modal(
          onClose: () => showCenterModal<void>(
            page,
            builder: (_) =>
                const ModalLayout(body: SizedBox(height: 90, child: _survey)),
          ),
        ),
      );
      unawaited(result.then((_) => isDone = true));

      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(find.byWidget(_survey), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byWidget(_survey), findsNothing);
      expect(_marketing, findsOneWidget);
      expect(isDone, isFalse);

      // The other ways out never ask the handler.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_marketing, findsNothing);
      expect(isDone, isTrue);
    });

    testWidgets('a close handler that pops, at once or after a wait, closes it '
        'alone with its own value', (tester) async {
      await _pumpApp(tester, _wide);
      final navigator = Navigator.of(_pageContext(tester))
        ..push(
          PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => const Text('Second page'),
          ),
        );
      await tester.pumpAndSettle();

      for (final wait in [Duration.zero, const Duration(seconds: 1)]) {
        final result = await _show(
          tester,
          _modal(
            onClose: () async {
              if (wait > Duration.zero) await Future<void>.delayed(wait);
              navigator.pop('x');
            },
          ),
        );

        await tester.tap(_close);
        await tester.pumpAndSettle();
        expect(
          _marketing,
          wait > Duration.zero ? findsOneWidget : findsNothing,
        );
        await tester.pump(wait);
        await tester.pumpAndSettle();

        expect(_marketing, findsNothing, reason: '$wait');
        expect(await result, 'x', reason: '$wait');
        expect(find.text('Second page'), findsOneWidget, reason: '$wait');
      }
    });

    testWidgets('gives its close button the passed style', (tester) async {
      await _pumpApp(tester, _wide);
      await _show(
        tester,
        _modal(
          closeButtonStyle: const StratumModalCloseButtonCustomStyle(
            foreground: Color(0xFF123456),
          ),
        ),
      );

      expect(
        tester
            .widget<Icon>(
              find.descendant(of: _close, matching: find.byType(Icon)),
            )
            .color,
        const Color(0xFF123456),
      );
    });
  });

  group('as a sheet', () {
    for (final (size, radius, look) in _sheetLooks) {
      testWidgets('a ${look.name} draws the graphic on top at every position, '
          'with its text and buttons 24 px in', (tester) async {
        await _pumpApp(tester, size, screenRadius: radius);
        for (final graphic in _Graphic.values) {
          for (final position in StratumMarketingModalPosition.values) {
            await _show(tester, _modal(graphic: graphic, position: position));
            final reason = '$graphic $position';
            final sheet = _surface(tester);
            final art = _graphicRect(tester, graphic);

            expect(
              art.bottom,
              lessThan(tester.getRect(find.text(_title)).top),
              reason: reason,
            );
            expect(art.center.dx, sheet.center.dx, reason: reason);
            final row = tester.getRect(find.byType(ModalActionRow));
            expect(row.left - sheet.left, 24, reason: reason);
            expect(sheet.right - row.right, 24, reason: reason);
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await tester.pumpAndSettle();
          }
        }
      });

      testWidgets('a ${look.name} starts media at its top edge, and keeps the '
          "handle's space over an icon or an illustration", (tester) async {
        await _pumpApp(tester, size, screenRadius: radius);
        for (final (graphic, above) in [
          (_Graphic.media, 0.0),
          (_Graphic.icon, 24.0 + 56),
          (_Graphic.illustration, 24.0 + 48),
        ]) {
          await _show(tester, _modal(graphic: graphic));
          final sheet = _surface(tester);
          final art = _graphicRect(tester, graphic);

          expect(art.top - sheet.top, above, reason: '$graphic');
          if (graphic == _Graphic.media) {
            expect(art.width, sheet.width);
            expect(art.height, sheet.width * 10 / 16);
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
        }
      });

      testWidgets('a ${look.name} draws no close button', (tester) async {
        await _pumpApp(tester, size, screenRadius: radius);
        await _show(tester, _modal(onClose: () {}));

        expect(_close, findsNothing);
      });
    }

    testWidgets('shares the row in equal buttons unless the app sets their '
        'position', (tester) async {
      await _pumpApp(tester, _phone);
      double widthOf(String label) =>
          tester.getSize(find.widgetWithText(StratumButton, label)).width;

      await _show(tester, _modal());
      expect(widthOf(_primary), widthOf(_secondary));
      expect(widthOf(_primary), greaterThan(150));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await _show(
        tester,
        _modal(actionsPosition: StratumBottomActionsPosition.center),
      );
      expect(widthOf(_primary), lessThan(150));
    });

    testWidgets('over media the handle takes the look of the picture', (
      tester,
    ) async {
      await _pumpApp(tester, _phone);
      final theme = defaultThemeSet.light;
      for (final (color, tone) in [
        (_white, MediaTone.faint),
        (_black, MediaTone.strong),
      ]) {
        await _show(
          tester,
          _modal(graphic: _Graphic.media, media: solidPicture(color)),
        );
        await settleMediaGround(tester);
        await tester.pump(const Duration(milliseconds: 300));

        final look = mediaLookOf(tone, plateOpacity: theme.opacity.mediaPlate);
        expect(fillColors(tester, find.byType(ModalHandlePill)), [
          isSameColorAs(look.fill),
          isSameColorAs(look.content),
        ]);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
    });
  });

  group('each way out gives null:', () {
    for (final (size, radius, look) in _looks) {
      final ways = <String, Future<void> Function(WidgetTester tester)>{
        'a tap on the backdrop': (tester) => tester.tapAt(const Offset(5, 5)),
        'Escape': (tester) async {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        },
        'back': (tester) => tester.binding.handlePopRoute(),
        'a dismiss button': (tester) => tester.tap(find.text(_secondary)),
        if (look == ModalLayoutStyle.modal)
          'the close button': (tester) => tester.tap(_close)
        else
          'a drag down': (tester) =>
              tester.fling(find.text(_title), const Offset(0, 500), 2000),
      };
      for (final MapEntry(key: name, value: leave) in ways.entries) {
        testWidgets('$name on ${look.name}', (tester) async {
          await _pumpApp(tester, size, screenRadius: radius);
          var isDone = false;
          final result = await _show(
            tester,
            Builder(
              builder: (context) => _modal(
                secondaryButton: _button(
                  _secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          );
          unawaited(result.then((_) => isDone = true));

          await leave(tester);
          await tester.pumpAndSettle();

          expect(isDone, isTrue);
          expect(await result, isNull);
          expect(_marketing, findsNothing);
        });
      }
    }

    testWidgets('and a button gives the value it pops with', (tester) async {
      await _pumpApp(tester, _wide);
      final result = await _show(
        tester,
        Builder(
          builder: (context) => _modal(
            primaryButton: _button(
              _primary,
              onPressed: () => Navigator.of(context).pop('yes'),
            ),
          ),
        ),
      );

      await tester.tap(find.text(_primary));
      await tester.pumpAndSettle();

      expect(await result, 'yes');
    });
  });

  group('the first focus', () {
    for (final (size, radius, look) in _looks) {
      testWidgets('is on the primary button of a ${look.name}, never on the '
          'text input', (tester) async {
        await _pumpApp(tester, size, screenRadius: radius);
        await _show(
          tester,
          _modal(textInput: const StratumTextInput(label: 'Email')),
        );

        expect(_focusedLabel, _primary);
      });
    }

    testWidgets('goes by rank, a destructive button last and a disabled one '
        'passed over', (tester) async {
      await _pumpApp(tester, _wide);
      for (final (modal, expected) in [
        (
          _modal(
            primaryButton: _button(
              _primary,
              style: StratumButtonStyle.destructive,
            ),
          ),
          _secondary,
        ),
        (_modal(primaryButton: _button(_primary, disabled: true)), _secondary),
        (
          _modal(hasButtons: false, tertiaryButton: _button(_tertiary)),
          _tertiary,
        ),
      ]) {
        await _show(tester, modal);

        expect(_focusedLabel, expected);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('with no button is on the first other control, past the text '
        'input, else on the modal itself', (tester) async {
      await _pumpApp(tester, _wide);

      await _show(tester, _modal(hasButtons: false, content: _button('Terms')));
      expect(_focusedLabel, 'Terms');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await _show(
        tester,
        _modal(
          hasButtons: false,
          textInput: const StratumTextInput(label: 'Email'),
        ),
      );
      expect(_isFieldFocused, isFalse);
      expect(_focusedLabel, isNull);
      expect(_isFocusInRoute(tester), isTrue);
    });

    for (final (size, radius, look) in _looks) {
      testWidgets('goes back to the opener as a ${look.name} closes', (
        tester,
      ) async {
        await _pumpApp(tester, size, screenRadius: radius);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focusedLabel, _open);

        await _show(tester, _modal());
        expect(_focusedLabel, _primary);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        expect(_focusedLabel, _open);
      });
    }
  });

  group('inside another modal layout', () {
    testWidgets(
      'opened on a nearest navigator inside a modal layout, draws its '
      'own surface, width, and close button',
      (tester) async {
        final nearest = GlobalKey<NavigatorState>();
        await _pumpApp(tester, _wide);
        unawaited(
          showCenterModal<void>(
            _pageContext(tester),
            builder: (_) => ModalLayout(
              size: ModalLayoutSize.huge,
              scrollBody: false,
              body: SizedBox(
                height: 600,
                child: Navigator(
                  key: nearest,
                  onGenerateRoute: (_) => PageRouteBuilder<void>(
                    pageBuilder: (_, _, _) => const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        unawaited(
          showMarketingModal<void>(
            nearest.currentContext!,
            useRootNavigator: false,
            builder: (_) => _modal(layoutSize: ModalLayoutSize.medium),
          ),
        );
        await tester.pumpAndSettle();

        final own = find.descendant(
          of: _marketing,
          matching: find.byType(ModalLayout),
        );
        expect(own, findsOneWidget);
        expect(tester.getSize(own).width, 400);
        expect(
          find.descendant(
            of: own,
            matching: find.byType(ModalLayoutCloseButton),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('draws its content alone', (tester) async {
      await _pumpApp(tester, _wide);
      unawaited(
        showCenterModal<void>(
          _pageContext(tester),
          builder: (_) => ModalLayout(
            body: _modal(
              onClose: () {},
              layoutSize: ModalLayoutSize.huge,
              customStyle: const ModalLayoutCustomStyle(
                surface: WidgetStyle(backgroundColor: _black),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_close, findsOneWidget);
      expect(_surface(tester).width, 400);
      expect(tester.getRect(_marketing).width, 400);
      expect(
        tester.widget<Text>(find.text(_title)).textAlign,
        TextAlign.center,
      );
    });

    testWidgets('on a pushed page draws its content under the header', (
      tester,
    ) async {
      await _pumpApp(tester, _phone);
      late BuildContext inside;
      unawaited(
        showSheetModal<void>(
          _pageContext(tester),
          builder: (_) => ModalLayout(
            body: Builder(
              builder: (context) {
                inside = context;
                return const SizedBox(height: 100);
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      unawaited(
        ModalPages.of(inside).push<void>(
          ModalPage(
            title: 'Offer',
            body: _modal(graphic: _Graphic.media),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsOneWidget);
      expect(
        tester.getRect(find.byKey(_mediaKey)).top,
        tester.getRect(find.byType(ModalPageHeader)).bottom,
      );
    });
  });

  testWidgets('keeps the state of its slots when the window changes size', (
    tester,
  ) async {
    await _pumpApp(tester, _wide);
    unawaited(
      showCenterModal<void>(
        _pageContext(tester),
        builder: (_) => _modal(
          graphic: _Graphic.media,
          media: const _Kept(),
          content: const _Kept(key: _contentKey),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final media = tester.state(
      find.descendant(of: find.byKey(_mediaKey), matching: find.byType(_Kept)),
    );
    final content = tester.state(find.byKey(_contentKey));
    expect(_surface(tester).width, 800);

    for (final size in [const Size(500, 900), _wide]) {
      _resize(tester, size);
      await tester.pumpAndSettle();

      expect(_surface(tester).width, size == _wide ? 800 : 400);
      expect(
        tester.state(
          find.descendant(
            of: find.byKey(_mediaKey),
            matching: find.byType(_Kept),
          ),
        ),
        same(media),
      );
      expect(tester.state(find.byKey(_contentKey)), same(content));
      expect(_focusedLabel, _primary);
    }
  });

  for (final (size, radius, look) in [
    ..._looks,
    (const Size(320, 600), 40.0, ModalLayoutStyle.float),
    (const Size(320, 600), null, ModalLayoutStyle.bottomSheet),
    (const Size(320, 600), null, ModalLayoutStyle.modal),
  ]) {
    testWidgets('text scale: at twice the text size the content of a '
        '${look.name} in ${size.width.toInt()} px scrolls to its last button '
        'and cuts no text off', (tester) async {
      await _pumpApp(
        tester,
        size,
        screenRadius: radius,
        media: (data) => data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      final long = List.filled(4, _description).join(' ');
      for (final graphic in _Graphic.values) {
        final call = look == ModalLayoutStyle.modal
            ? showCenterModal<void>
            : showMarketingModal<void>;
        unawaited(
          call(
            _pageContext(tester),
            builder: (_) => _modal(
              graphic: graphic,
              description: long,
              tertiaryButton: _button(_tertiary),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$graphic');

        for (final text in [_title, long, _primary, _secondary, _tertiary]) {
          await tester.ensureVisible(find.text(text));
          await tester.pumpAndSettle();
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: text);
          final drawn = tester.getRect(find.text(text));
          final sheet = _surface(tester);
          expect(drawn.left, greaterThanOrEqualTo(sheet.left), reason: text);
          expect(drawn.right, lessThanOrEqualTo(sheet.right), reason: text);
        }
        expect(
          tester.getRect(find.widgetWithText(StratumButton, _tertiary)).bottom,
          lessThanOrEqualTo(size.height),
          reason: '$graphic',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
    });
  }

  for (final (size, radius, look) in _looks) {
    testWidgets('screen reader: a ${look.name} is a dialog named by its title '
        'and description, and says nothing more', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpApp(tester, size, screenRadius: radius);
      final announced = announceRecorder(tester);
      await _show(tester, _modal());

      final node = _routeNode();
      expect(node.role, SemanticsRole.dialog);
      expect(node.label, '$_title, $_description');
      expect(announced, isEmpty);
      expect([
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          node.label,
      ], isNot(contains(_open)));
      expect(
        tester.getSemantics(find.text(_title)),
        isSemantics(label: _title, isHeader: true),
      );
      semantics.dispose();
    });
  }

  testWidgets("screen reader: the call's label takes the title's place", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester, _wide);
    await _show(tester, _modal(), semanticsLabel: 'New editor');

    expect(_routeNode().label, 'New editor, $_description');
    semantics.dispose();
  });

  testWidgets('screen reader: the close button reads last', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester, _wide);
    // On top, the graphic puts every text below the button.
    await _show(tester, _modal(position: StratumMarketingModalPosition.top));

    final labels = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        node.label,
    ];
    expect(labels.indexOf('Close'), greaterThan(labels.indexOf(_secondary)));
    semantics.dispose();
  });

  testWidgets('contrast and labels: text contrast and labeled tap targets '
      'pass', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (size, radius, _) in _looks) {
      await _pumpApp(tester, size, screenRadius: radius);
      // The brand fill's own contrast is held by the button's tests.
      await _show(
        tester,
        _modal(
          primaryButton: _button(_primary, style: StratumButtonStyle.filled),
        ),
      );

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }
    semantics.dispose();
  });

  testWidgets('contrast in every theme: text contrast passes in every bundled '
      'theme', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final theme in bundledThemes) {
      await _pumpApp(tester, _wide, theme: theme.data);
      await _show(tester, _modal(hasButtons: false));

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }
    semantics.dispose();
  });

  testWidgets('keyboard and focus: Tab goes round inside the modal, the close '
      'button last', (tester) async {
    await _pumpApp(tester, _wide);
    await _show(tester, _modal(content: _button('Terms')));

    expect(focusedPart(), _primary);
    expect(await tabStops(tester, 5), [
      _secondary,
      'close',
      'Terms',
      _primary,
      _secondary,
    ]);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    // With the focus on the modal itself, the first Tab shows where the round
    // starts.
    await _show(
      tester,
      _modal(
        hasButtons: false,
        textInput: const StratumTextInput(label: 'Email'),
      ),
    );
    expect(_isFieldFocused, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_isFieldFocused, isTrue);
    expect(await tabStops(tester, 1), ['close']);
  });

  for (final (size, radius, look) in _looks) {
    testWidgets("reduced motion: with the platform's disableAnimations or "
        'reduceMotion set, a ${look.name} opens in its place', (tester) async {
      final platform = tester.platformDispatcher;
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      for (final features in const [
        FakeAccessibilityFeatures(disableAnimations: true),
        FakeAccessibilityFeatures(reduceMotion: true),
      ]) {
        platform.accessibilityFeaturesTestValue = features;
        await _pumpApp(tester, size, screenRadius: radius);
        unawaited(
          showMarketingModal<void>(
            _pageContext(tester),
            builder: (_) => _modal(graphic: _Graphic.media),
          ),
        );
        await tester.pump();
        await tester.pump();
        final first = _surface(tester);
        await tester.pumpAndSettle();

        expect(_surface(tester), first, reason: '$features');
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('target size: every target meets the platform size', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final (size, radius, _) in _looks) {
      await _pumpApp(tester, size, screenRadius: radius);
      await _show(tester, _modal(graphic: _Graphic.media));

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }
    semantics.dispose();
  });

  testWidgets('pointer and drag: a tap on the backdrop closes a sheet as a '
      'drag down does', (tester) async {
    await _pumpApp(tester, _phone);
    for (final leave in [
      () => tester.tapAt(const Offset(200, 5)),
      () => tester.fling(find.text(_title), const Offset(0, 500), 2000),
    ]) {
      await _show(tester, _modal());
      await leave();
      await tester.pumpAndSettle();

      expect(_marketing, findsNothing);
    }
  });

  testWidgets("mouse cursor: a sheet's handle over media shows the grab "
      'cursor', (tester) async {
    await _pumpApp(tester, _phone);
    await _show(tester, _modal(graphic: _Graphic.media));

    expect(
      await cursorAt(tester, tester.getCenter(find.byType(ModalHandlePill))),
      SystemMouseCursors.grab,
    );
  });

  testWidgets('theme look: the surface follows the theme', (tester) async {
    final fills = <Color>{};
    for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
      await _pumpApp(tester, _wide, theme: theme);
      await _show(tester, _modal(hasButtons: false));
      fills.add(
        tester
            .widget<AnimatedStyledBox>(
              find
                  .descendant(
                    of: find.byType(ModalLayout),
                    matching: find.byType(AnimatedStyledBox),
                  )
                  .first,
            )
            .style!
            .backgroundColor!,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }

    expect(fills, hasLength(2));
  });

  testWidgets('custom style: a set part field draws and the rest keep the '
      'theme', (tester) async {
    await _pumpApp(tester, _wide);
    await _show(
      tester,
      _modal(
        customStyle: const ModalLayoutCustomStyle(
          surface: WidgetStyle(backgroundColor: Color(0xFF123456)),
        ),
      ),
    );

    final fill = paintCalls(tester, find.byType(ModalLayout), #drawRRect)
        .singleWhere(
          (call) =>
              (call[1]! as Paint).color.toARGB32() ==
              const Color(0xFF123456).toARGB32(),
        );
    expect((fill[0]! as RRect).tlRadiusX, 24);
  });
}
