import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_controls.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_plate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_social_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/emoji_button/emoji_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/social_button/social_button.dart';
import 'package:flutter_stratum_ui/src/components/control/split_button/split_button.dart';
import 'package:flutter_stratum_ui/src/components/control/vertical_button/vertical_button.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../display/media/close_button_probe.dart';
import '../../display/media/fake_picture.dart';
import '../fakes/fake_stratum_theme.dart';
import '../fakes/media_ground_pictures.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _red = Color(0xFFFF0000);
const _green = Color(0xFF00FF00);

const _side = 240.0;
const _shot = Key('shot');
const _glyph = IconData(0x41);

/// The longest a component waits for its first look, in frames of
/// [mediaGroundFrame].
const _limitFrames = 16;

StratumThemeData get _light => defaultThemeSet.light;
double get _plateOpacity => _light.opacity.mediaPlate;

/// The fill and the glyph an icon button draws in one frame.
class _Drawn {
  const new({required this.fill, required this.glyph});

  factory of(WidgetTester tester, Finder button) => _Drawn(
    fill: [
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(of: button, matching: find.byType(DecoratedBox)),
      ))
        if (box.decoration case StyleDecoration(:final color?)) color,
    ].single,
    glyph: tester
        .widget<Icon>(find.descendant(of: button, matching: find.byType(Icon)))
        .color!,
  );

  final Color fill;
  final Color glyph;

  bool get isUnseen => fill.a == 0 && glyph.a == 0;

  bool get isFaint =>
      fill.a > 0 && fill.a < 0.05 && _isHueOf(glyph, _black) && glyph.a == 1;

  bool get isStrong =>
      (fill.a - _plateOpacity).abs() < 0.01 &&
      _isHueOf(glyph, _white) &&
      glyph.a == 1;

  @override
  String toString() => 'fill ${fill.a.toStringAsFixed(3)}, glyph $glyph';
}

/// Whether [color] is [hue] at any opacity above none.
bool _isHueOf(Color color, Color hue) =>
    color.a > 0 && color.r == hue.r && color.g == hue.g && color.b == hue.b;

/// Each frame up to a look of [hue] at full strength is unseen or in that one
/// hue, so no other look shows.
void _expectFadesInOnce(List<_Drawn> frames, {required Color hue}) {
  expect(frames.first.isUnseen, isTrue, reason: '${frames.first}');
  final seen = frames.skipWhile((frame) => frame.isUnseen);
  expect(
    seen.map((frame) => _isHueOf(frame.glyph, hue)),
    everyElement(isTrue),
    reason: '$frames',
  );
  final strength = [for (final frame in frames) frame.glyph.a];
  expect(strength, [...strength]..sort(), reason: '$frames');
  final fills = [for (final frame in frames) frame.fill.a];
  expect(fills, [...fills]..sort(), reason: '$frames');
}

/// Pumps [count] frames and gives what [button] draws in each, the one it
/// draws now first.
Future<List<_Drawn>> _watch(
  WidgetTester tester,
  Finder button, {
  int count = 40,
  bool readsFinish = true,
}) async {
  final frames = [_Drawn.of(tester, button)];
  for (var i = 0; i < count; i++) {
    if (readsFinish) {
      await pumpMediaGroundFrame(tester);
    } else {
      await tester.pump(mediaGroundFrame);
    }
    frames.add(_Drawn.of(tester, button));
  }
  return frames;
}

/// How many frames of [frames] pass before the first one drawn at all.
int _firstSeen(List<_Drawn> frames) =>
    frames.indexWhere((frame) => !frame.isUnseen);

Widget _button({VoidCallback? onPressed, StratumIconButtonCustomStyle? own}) =>
    StratumIconButton(
      icon: _glyph,
      semanticLabel: 'Like',
      style: StratumButtonStyle.shaded,
      onPressed: onPressed ?? () {},
      customStyle: own,
    );

Finder get _iconButton => find.byType(StratumIconButton);

Widget _host(
  Widget child, {
  bool reducedMotion = false,
  StratumThemeData? theme,
}) => themedHost(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQueryData(disableAnimations: reducedMotion),
      child: RepaintBoundary(
        key: _shot,
        child: SizedBox.square(dimension: _side, child: child),
      ),
    ),
  ),
  theme: theme ?? _light,
);

Widget _ground(
  Widget child, {
  Widget? picture,
  bool reducedMotion = false,
  StratumThemeData? theme,
}) => _host(
  MediaGround(
    media: picture ?? solidPicture(_white),
    child: Center(child: child),
  ),
  reducedMotion: reducedMotion,
  theme: theme,
);

/// Something on the page that comes to rest only when the test disposes it.
AnimationController _animateForever(WidgetTester tester) =>
    AnimationController(vsync: tester, duration: const Duration(seconds: 1))
      ..repeat().ignore();

/// What [_Reveal] shows on top of a page that stays as it is.
class _Reveal extends StatelessWidget {
  const new({required this.isOn, required this.child});

  final ValueNotifier<bool> isOn;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: isOn,
    builder: (_, isOn, _) => isOn ? child : const SizedBox(),
  );
}

Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }))!;
}

int _readCount(WidgetTester tester) => tester
    .widgetList<MediaGroundPicture>(find.byType(MediaGroundPicture))
    .fold(0, (reads, picture) => reads + picture.link.readCount);

void main() {
  group('a button that appears', () {
    testWidgets('on an Image that held still fades in faint alone, while '
        'something else animates', (tester) async {
      final endless = _animateForever(tester);
      final picture = await coloredPicture(tester, _white);
      Widget page({required bool isRemovable}) => _host(
        StratumImage(
          semanticLabel: 'Beach',
          image: picture,
          onRemove: isRemovable ? () {} : null,
        ),
      );
      await tester.pumpWidget(page(isRemovable: false));
      for (var i = 0; i < 60; i++) {
        await tester.pump(mediaGroundFrame);
      }

      await tester.pumpWidget(page(isRemovable: true));
      final frames = await _watch(tester, closeButton);
      endless.dispose();

      _expectFadesInOnce(frames, hue: _black);
      expect(_firstSeen(frames), lessThan(_limitFrames), reason: '$frames');
      expect(frames.last.isFaint, isTrue, reason: '${frames.last}');
    });

    testWidgets('with its ground fades in faint alone, while something else '
        'animates', (tester) async {
      final endless = _animateForever(tester);
      await tester.pumpWidget(_ground(_button()));

      final frames = await _watch(tester, _iconButton);
      endless.dispose();

      _expectFadesInOnce(frames, hue: _black);
      expect(_firstSeen(frames), lessThan(_limitFrames), reason: '$frames');
      expect(frames.last.isFaint, isTrue, reason: '${frames.last}');
      expect(_readCount(tester), 1);
    });

    for (final (name, color, hue) in [
      ('bright', _white, _black),
      ('dark', _black, _white),
    ]) {
      testWidgets('on a $name ground already read starts to fade in on the '
          'next frame', (tester) async {
        final isOn = ValueNotifier(false);
        addTearDown(isOn.dispose);
        await tester.pumpWidget(
          _ground(
            _Reveal(isOn: isOn, child: _button()),
            picture: solidPicture(color),
          ),
        );
        await settleMediaGround(tester);

        isOn.value = true;
        await tester.pump();
        final frames = await _watch(tester, _iconButton);

        _expectFadesInOnce(frames, hue: hue);
        // The next frame starts the fade; the one after shows its first step.
        expect(_firstSeen(frames), 2, reason: '$frames');
        expect(_readCount(tester), 1);
      });
    }

    testWidgets('on a page pushed with a transition fades in faint alone', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        themedHost(
          Navigator(
            key: navigator,
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => const SizedBox(),
            ),
          ),
          theme: _light,
        ),
      );
      navigator.currentState!
          .push(
            PageRouteBuilder<void>(
              transitionDuration: const Duration(milliseconds: 400),
              pageBuilder: (_, _, _) => Center(
                child: SizedBox.square(
                  dimension: _side,
                  child: MediaGround(
                    media: solidPicture(_white),
                    child: Center(child: _button()),
                  ),
                ),
              ),
              transitionsBuilder: (_, animation, _, child) => SlideTransition(
                position: animation.drive(
                  Tween(begin: const Offset(1, 0), end: Offset.zero),
                ),
                child: child,
              ),
            ),
          )
          .ignore();
      await tester.pump();

      final frames = await _watch(tester, _iconButton);

      _expectFadesInOnce(frames, hue: _black);
      expect(_firstSeen(frames), lessThan(_limitFrames), reason: '$frames');
      expect(frames.last.isFaint, isTrue, reason: '${frames.last}');
    });

    testWidgets('with no reading fades in strong after 250 ms', (tester) async {
      await tester.pumpWidget(_ground(_button()));

      final frames = await _watch(tester, _iconButton, readsFinish: false);

      _expectFadesInOnce(frames, hue: _white);
      expect(
        mediaGroundFrame * _firstSeen(frames),
        greaterThan(const Duration(milliseconds: 250)),
      );
      expect(_firstSeen(frames), lessThan(_limitFrames + 3));
      expect(frames.last.isStrong, isTrue, reason: '${frames.last}');
    });

    testWidgets('in a list that scrolls fades in strong, and turns faint once '
        'the list rests', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final isOn = ValueNotifier(false);
      addTearDown(isOn.dispose);
      await tester.pumpWidget(
        _host(
          ListView(
            controller: scroll,
            children: [
              _Reveal(
                isOn: isOn,
                child: SizedBox(
                  height: _side,
                  child: MediaGround(
                    media: solidPicture(_white),
                    child: Center(child: _button()),
                  ),
                ),
              ),
              const SizedBox(height: 4000),
            ],
          ),
        ),
      );
      scroll
          .animateTo(
            60,
            duration: const Duration(milliseconds: 800),
            curve: Curves.linear,
          )
          .ignore();
      await tester.pump(mediaGroundFrame);
      isOn.value = true;
      await tester.pump(mediaGroundFrame);

      final frames = await _watch(tester, _iconButton);
      expect(_readCount(tester), 0);
      _expectFadesInOnce(frames, hue: _white);
      expect(frames.last.isStrong, isTrue, reason: '${frames.last}');

      final rested = await _watch(tester, _iconButton);
      expect(_readCount(tester), 1);
      expect(rested.last.isFaint, isTrue, reason: '${rested.last}');
    });

    testWidgets('with motion reduced is whole in its first seen frame', (
      tester,
    ) async {
      await tester.pumpWidget(_ground(_button(), reducedMotion: true));

      final frames = await _watch(tester, _iconButton);

      expect(frames.first.isUnseen, isTrue);
      final seen = frames.skipWhile((frame) => frame.isUnseen);
      expect(seen, isNotEmpty);
      expect(
        seen.map((frame) => frame.isFaint),
        everyElement(isTrue),
        reason: '$frames',
      );
    });

    testWidgets('shows the colors of its own style at once', (tester) async {
      await tester.pumpWidget(
        _ground(
          _button(
            own: StratumIconButtonCustomStyle(
              background: _green.withValues(alpha: 0.5),
              foreground: _red,
            ),
          ),
        ),
      );

      final first = _Drawn.of(tester, _iconButton);

      expect(first.fill, isSameColorAs(_green.withValues(alpha: 0.5)));
      expect(first.glyph, isSameColorAs(_red));
    });
  });

  group('a button that appears on a picture that is read again', () {
    Widget page({required Color color, required bool hasButton}) => _ground(
      hasButton ? _button() : const SizedBox(),
      picture: solidPicture(color),
    );

    testWidgets('fades in faint alone when the picture changes with it', (
      tester,
    ) async {
      await tester.pumpWidget(page(color: _black, hasButton: false));
      await settleMediaGround(tester);
      await outlastLastReading(tester);

      await tester.pumpWidget(page(color: _white, hasButton: true));
      final frames = await _watch(tester, _iconButton);

      _expectFadesInOnce(frames, hue: _black);
      expect(frames.last.isFaint, isTrue, reason: '${frames.last}');
      expect(_readCount(tester), 2);
    });

    testWidgets('fades in faint alone when an animation holds that reading '
        'back', (tester) async {
      await tester.pumpWidget(page(color: _black, hasButton: false));
      await settleMediaGround(tester);
      await outlastLastReading(tester);
      final endless = _animateForever(tester);
      await tester.pumpWidget(page(color: _white, hasButton: false));
      for (var i = 0; i < 30; i++) {
        await pumpMediaGroundFrame(tester);
      }
      expect(_readCount(tester), 1);

      final picture = tester.widget<MediaGround>(find.byType(MediaGround));
      await tester.pumpWidget(
        _host(
          MediaGround(
            media: picture.media,
            child: Center(child: _button()),
          ),
        ),
      );
      final frames = await _watch(tester, _iconButton);
      endless.dispose();

      _expectFadesInOnce(frames, hue: _black);
      expect(frames.last.isFaint, isTrue, reason: '${frames.last}');
    });
  });

  group('many grounds that appear together never show strong first', () {
    Future<void> expectAllFaintAlone(
      WidgetTester tester,
      Finder buttons,
      int count,
    ) async {
      expect(buttons, findsNWidgets(count));
      final frames = [for (var i = 0; i < count; i++) <_Drawn>[]];
      for (var frame = 0; frame < 40; frame++) {
        for (var i = 0; i < count; i++) {
          frames[i].add(_Drawn.of(tester, buttons.at(i)));
        }
        await pumpMediaGroundFrame(tester);
      }
      for (final drawn in frames) {
        _expectFadesInOnce(drawn, hue: _black);
        expect(drawn.last.isFaint, isTrue, reason: '${drawn.last}');
      }
    }

    testWidgets('16 grounds', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Wrap(
            children: [
              for (var i = 0; i < 16; i++)
                SizedBox.square(
                  dimension: 100,
                  child: MediaGround(
                    media: solidPicture(_white),
                    child: Center(child: _button()),
                  ),
                ),
            ],
          ),
          theme: _light,
        ),
      );

      await expectAllFaintAlone(tester, _iconButton, 16);
    });

    testWidgets('12 media previews', (tester) async {
      final picture = await coloredPicture(tester, _white);
      await tester.pumpWidget(
        themedHost(
          Wrap(
            children: [
              for (var i = 0; i < 12; i++)
                SizedBox(
                  width: 120,
                  child: StratumMediaPreview(
                    item: MediaViewerItem.image(picture),
                    fileName: '$i.png',
                    onRemove: () {},
                  ),
                ),
            ],
          ),
          theme: _light,
        ),
      );

      await expectAllFaintAlone(tester, closeButton, 12);
    });
  });

  testWidgets('a button moved to a new parent while unseen still turns strong '
      'at its limit', (tester) async {
    final button = KeyedSubtree(key: GlobalKey(), child: _button());
    // The one instance, so a move repaints nothing.
    final picture = solidPicture(_white);
    Widget page({required bool isWrapped}) => _ground(
      isWrapped ? RepaintBoundary(child: button) : button,
      picture: picture,
    );
    await tester.pumpWidget(page(isWrapped: false));
    for (var i = 0; i < 12; i++) {
      await tester.pump(mediaGroundFrame);
    }
    await tester.pumpWidget(page(isWrapped: true));
    expect(_Drawn.of(tester, _iconButton).isUnseen, isTrue);

    final frames = await _watch(tester, _iconButton, readsFinish: false);

    expect(_firstSeen(frames), lessThan(8), reason: '$frames');
    expect(frames.last.isStrong, isTrue, reason: '${frames.last}');
  });

  group('a button not seen yet', () {
    testWidgets('takes a press', (tester) async {
      var presses = 0;
      await tester.pumpWidget(_ground(_button(onPressed: () => presses++)));
      expect(_Drawn.of(tester, _iconButton).isUnseen, isTrue);

      await tester.tap(_iconButton);

      expect(presses, 1);
    });

    testWidgets('takes focus by Tab and Enter runs it', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          FocusScope(
            autofocus: true,
            child: Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: Actions(
                actions: WidgetsApp.defaultActions,
                child: SizedBox.square(
                  dimension: _side,
                  child: MediaGround(
                    media: solidPicture(_white),
                    child: Center(child: _button(onPressed: () => presses++)),
                  ),
                ),
              ),
            ),
          ),
          theme: _light,
        ),
      );
      FocusManager.instance.primaryFocus!.nextFocus();
      await tester.pump();
      expect(_Drawn.of(tester, _iconButton).isUnseen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(presses, 1);
    });

    testWidgets('has its size and its node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_ground(_button()));
      expect(_Drawn.of(tester, _iconButton).isUnseen, isTrue);
      final size = tester.getSize(_iconButton);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Like')),
        isSemantics(
          label: 'Like',
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      await settleMediaGround(tester);
      expect(tester.getSize(_iconButton), size);
      handle.dispose();
    });
  });

  group('every part of a button waits for the look, and shows at once with '
      'tickers off', () {
    final bordered = _light.copyWith(
      color: StratumColorTokens.fromMap({
        ...defaultThemeConfig.color.light,
        'border.control.shaded': _red,
      }),
    );
    final save = StratumKeyboardShortcut(
      id: 'save',
      keys: const [StratumKey.character('K')],
      onInvoked: () {},
    );
    Widget scene(Widget button) => _ground(
      ShortcutSetup(
        hintVisibility: StratumShortcutHintVisibility.always,
        overrides: const {},
        child: StratumShortcutScope(shortcuts: [save], child: button),
      ),
      theme: bordered,
    );
    for (final (name, button) in [
      (
        'a bordered button with a badge and shortcut caps',
        StratumButton(
          label: 'Save',
          style: StratumButtonStyle.shaded,
          badgeText: 'New',
          shortcut: save,
          onPressed: () {},
        ),
      ),
      (
        'a busy button',
        StratumButton(
          label: 'Save',
          style: StratumButtonStyle.shaded,
          loading: true,
          onPressed: () {},
        ),
      ),
      (
        'a button with a progress bar',
        StratumButton(
          label: 'Save',
          style: StratumButtonStyle.shaded,
          loading: true,
          progress: 0.5,
          onPressed: () {},
        ),
      ),
      (
        'a split button with a divider and a badge',
        StratumSplitButton(
          label: 'Save',
          menuLabel: 'More',
          style: StratumButtonStyle.ghost,
          badgeText: 'New',
          onPressed: () {},
          onMenuPressed: () {},
        ),
      ),
      (
        'a filter button with a counter',
        StratumFilterButton(
          semanticLabel: 'Filter',
          count: 3,
          onPressed: () {},
        ),
      ),
      (
        'an emoji button',
        StratumEmojiButton(
          emoji: 'A',
          style: StratumButtonStyle.ghost,
          semanticLabel: 'Smile',
          onPressed: () {},
        ),
      ),
      (
        'a brand button whose mark has colors of its own',
        StratumSocialButton(
          brand: StratumSocialBrand.google,
          style: StratumBrandButtonStyle.shaded,
          onPressed: () {},
        ),
      ),
      (
        'a vertical button',
        StratumVerticalButton(
          icon: _glyph,
          label: 'Save',
          style: StratumButtonStyle.shaded,
          onPressed: () {},
        ),
      ),
      (
        'a modal close button with its key hint',
        StratumModalCloseButton(semanticLabel: 'Close', onPressed: () {}),
      ),
    ]) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(_ground(const SizedBox()));
        final bare = await _pixels(tester);
        await tester.pumpWidget(const SizedBox());

        await tester.pumpWidget(scene(button));
        // The artwork of a mark loads in real time, before any frame passes.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
        expect(await _pixels(tester), bare);

        await settleMediaGround(tester);
        await tester.pump(const Duration(milliseconds: 200));
        final shown = await _pixels(tester);
        expect(shown, isNot(bare));

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          TickerMode(enabled: false, child: scene(button)),
        );
        await settleMediaGround(tester);
        final still = await _pixels(tester);
        // The arc of a spinner stands elsewhere at each moment.
        expect(still, name == 'a busy button' ? isNot(bare) : shown);
        // Shortcut caps show on a desktop platform.
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  });

  testWidgets('a plate and its text fade in faint alone', (tester) async {
    await tester.pumpWidget(_ground(const MediaPlate(child: Text('Morning'))));
    Color text() => tester
        .renderObject<RenderParagraph>(find.text('Morning'))
        .text
        .style!
        .color!;
    Color fill() => [
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(MediaPlate),
          matching: find.byType(DecoratedBox),
        ),
      ))
        if (box.decoration case StyleDecoration(:final color?)) color,
    ].single;
    expect([text().a, fill().a], [0, 0]);

    for (var i = 0; i < 40; i++) {
      await pumpMediaGroundFrame(tester);
      expect(text().a == 0 || _isHueOf(text(), _black), isTrue, reason: '$i');
      expect(fill().a, lessThan(0.05), reason: '$i');
    }

    expect(text(), isSameColorAs(_black));
    expect(fill().a, greaterThan(0));
  });

  testWidgets('a plate and its text show at once with tickers off', (
    tester,
  ) async {
    await tester.pumpWidget(
      TickerMode(
        enabled: false,
        child: _ground(const MediaPlate(child: Text('Morning'))),
      ),
    );
    await settleMediaGround(tester);

    expect(
      tester
          .renderObject<RenderParagraph>(find.text('Morning'))
          .text
          .style!
          .color,
      isSameColorAs(_black),
    );
    expect(await _pixels(tester), contains(245));
  });

  group('tickers that go off during the first fade leave nothing see-through, '
      'also once they are back:', () {
    for (final (name, component) in [
      ('a glyph', _button()),
      (
        'a label and its badge',
        StratumButton(
          label: 'Save',
          style: StratumButtonStyle.shaded,
          badgeText: 'New',
          onPressed: () {},
        ),
      ),
      (
        'an emoji',
        StratumEmojiButton(
          emoji: 'A',
          semanticLabel: 'Smile',
          style: StratumButtonStyle.ghost,
          onPressed: () {},
        ),
      ),
      ('the text of a plate', const MediaPlate(child: Text('Morning'))),
    ]) {
      testWidgets(name, (tester) async {
        final ticks = ValueNotifier(true);
        addTearDown(ticks.dispose);
        final ground = _ground(component);
        Widget page() => ValueListenableBuilder(
          valueListenable: ticks,
          child: ground,
          builder: (_, ticks, child) =>
              TickerMode(enabled: ticks, child: child!),
        );
        await tester.pumpWidget(_ground(const SizedBox()));
        final bare = await _pixels(tester);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(page());
        await settleMediaGround(tester);
        await tester.pump(const Duration(milliseconds: 200));
        final whole = await _pixels(tester);
        await tester.pumpWidget(const SizedBox());

        await tester.pumpWidget(page());
        while (listEquals(await _pixels(tester), bare)) {
          await pumpMediaGroundFrame(tester);
        }
        expect(await _pixels(tester), isNot(whole));

        ticks.value = false;
        await tester.pump();
        expect(await _pixels(tester), whole);

        ticks.value = true;
        await tester.pump();
        expect(await _pixels(tester), whole);
      });
    }
  });

  group('a held picture', () {
    final pictures = <String, Widget Function(ImageProvider picture)>{
      'an Image': (picture) =>
          StratumImage(semanticLabel: 'Beach', image: picture, onRemove: () {}),
      'a Video': (picture) =>
          StratumVideo(semanticLabel: 'Clip', poster: picture, onRemove: () {}),
      'a media preview': (picture) => StratumMediaPreview(
        item: MediaViewerItem.image(picture),
        fileName: 'beach.png',
        onRemove: () {},
      ),
      'a marketing card with an Image': (picture) => StratumMarketingModal(
        title: 'New',
        description: 'Spring sale',
        position: StratumMarketingModalPosition.top,
        media: StratumImage(semanticLabel: 'Beach', image: picture),
        onClose: () {},
      ),
      "a marketing card with the app's own picture": (picture) =>
          StratumMarketingModal(
            title: 'New',
            description: 'Spring sale',
            position: StratumMarketingModalPosition.top,
            media: Image(image: picture, fit: BoxFit.cover),
            onClose: () {},
          ),
    };
    for (final MapEntry(key: name, value: build) in pictures.entries) {
      Finder button() => name.startsWith('a marketing')
          ? find.byType(ModalLayoutCloseButton)
          : closeButton;
      Widget page(ImageProvider picture) => themedHost(
        SizedBox(width: 400, child: build(picture)),
        theme: _light,
      );

      testWidgets('$name that loads gives the strong look from the first '
          'frame, then the look of the picture once', (tester) async {
        final picture = PendingPicture();
        final arrived = await coloredPicture(tester, _white);
        await tester.pumpWidget(page(picture));

        final loading = await _watch(tester, button());
        expect(
          loading.map((frame) => frame.isStrong),
          everyElement(isTrue),
          reason: '$loading',
        );

        picture.arrive(arrived.image);
        final frames = await _watch(tester, button(), count: 60);
        expect(frames.last.isFaint, isTrue, reason: '${frames.last}');
        final fills = [for (final frame in frames) frame.fill.a];
        expect(fills, [...fills]..sort((a, b) => b.compareTo(a)));
      });

      testWidgets('$name that is there at once fades in faint alone', (
        tester,
      ) async {
        final picture = await coloredPicture(tester, _white);
        await tester.pumpWidget(page(picture));

        final frames = await _watch(tester, button());

        _expectFadesInOnce(frames, hue: _black);
        expect(frames.last.isFaint, isTrue, reason: '${frames.last}');
      });
    }
  });

  testWidgets('a picture that changes under a button never hides it again', (
    tester,
  ) async {
    await tester.pumpWidget(_ground(_button()));
    await _watch(tester, _iconButton);

    await tester.pumpWidget(_ground(_button(), picture: solidPicture(_black)));
    final frames = await _watch(tester, _iconButton);

    expect(
      frames.map((frame) => frame.glyph.a),
      everyElement(1),
      reason: '$frames',
    );
    expect(frames.last.isStrong, isTrue, reason: '${frames.last}');
  });

  testWidgets('a picture that is not there yet is not read, and the ground '
      'stops asking for frames', (tester) async {
    await tester.pumpWidget(_ground(_button(), picture: const SizedBox()));

    // Never settling fails by itself.
    await tester.pumpAndSettle();

    expect(_Drawn.of(tester, _iconButton).isStrong, isTrue);
    expect(_readCount(tester), 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a picture that fades in is read once, at its end', (
    tester,
  ) async {
    final fade = AnimationController(
      vsync: tester,
      duration: const Duration(milliseconds: 100),
    );
    addTearDown(fade.dispose);
    await tester.pumpWidget(
      _ground(
        const SizedBox(),
        picture: FadeTransition(opacity: fade, child: solidPicture(_white)),
      ),
    );
    fade.forward().ignore();
    var frames = 0;
    while (_readCount(tester) == 0 && frames < 60) {
      await pumpMediaGroundFrame(tester);
      frames++;
    }

    expect(
      mediaGroundFrame * frames,
      greaterThan(const Duration(milliseconds: 100 + 130)),
    );
    await settleMediaGround(tester);
    expect(_readCount(tester), 1);
  });

  testWidgets("an app's own widget gets a see-through look first", (
    tester,
  ) async {
    final contents = <Color>[];
    await tester.pumpWidget(
      _ground(
        Builder(
          builder: (context) {
            final look = MediaGround.maybeOf(context)!;
            contents.add(look.content);
            expect({
              look.fill.a,
              look.hoverFill.a,
              look.pressFill.a,
            }, look.content.a == 0 ? {0.0} : isNot(contains(0.0)));
            return const SizedBox.square(dimension: 40);
          },
        ),
      ),
    );
    await settleMediaGround(tester);

    expect(contents, [
      isA<ui.Color>().having((color) => color.a, 'alpha', 0),
      mediaLookOf(MediaTone.faint, plateOpacity: _plateOpacity).content,
    ]);
  });
}
