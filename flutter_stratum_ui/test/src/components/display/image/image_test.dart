import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:octo_image/octo_image.dart' show OctoImage;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/close_button_probe.dart';
import '../media/fake_picture.dart';

const _alt = 'Beach at dusk';
const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

Finder get _subject => find.byType(StratumImage);

Widget _imageIn(double width, StratumImage image) =>
    themedHost(SizedBox(width: width, child: image));

/// A component given a theme mode that shows [child].
class _Given extends StratumStatelessWidget {
  const new({super.themeMode, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

void main() {
  testWidgets('a 16:9 picture 320 px wide gets a 320 by 180 px box', (
    tester,
  ) async {
    await tester.pumpWidget(
      _imageIn(
        320,
        StratumImage(
          image: ReadyPicture(await pictureOf(tester, width: 640, height: 640)),
          semanticLabel: _alt,
          ratio: StratumMediaRatio.r16x9,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(_subject), const Size(320, 180));
    expect(tester.getSize(find.byType(RawImage)), const Size(320, 180));
    expect(tester.widget<RawImage>(find.byType(RawImage)).fit, BoxFit.cover);
  });

  testWidgets('the ratio defaults to square and portrait swaps the sides', (
    tester,
  ) async {
    await tester.pumpWidget(
      _imageIn(200, const StratumImage(image: null, semanticLabel: _alt)),
    );
    expect(tester.getSize(_subject), const Size(200, 200));

    await tester.pumpWidget(
      _imageIn(
        200,
        const StratumImage(
          image: null,
          semanticLabel: _alt,
          ratio: StratumMediaRatio.r4x3,
          portrait: true,
        ),
      ),
    );
    expect(tester.getSize(_subject).width, 200);
    expect(tester.getSize(_subject).height, closeTo(266.7, 1));
  });

  testWidgets('the picture decodes at the box size, from the caller provider', (
    tester,
  ) async {
    final picture = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(
      _imageIn(
        320,
        StratumImage(
          image: picture,
          semanticLabel: _alt,
          ratio: StratumMediaRatio.r16x9,
        ),
      ),
    );

    final guard = tester.widget<OctoImage>(find.byType(OctoImage)).image;
    final handed = (guard as GuardedImage).inner;
    expect(handed, isA<CoverResizeImage>());
    expect((handed as CoverResizeImage).inner, picture);
    expect(handed.box, const Size(320, 180));
  });

  testWidgets('with no picture the box keeps its ratio', (tester) async {
    await tester.pumpWidget(
      _imageIn(
        320,
        const StratumImage(
          image: null,
          semanticLabel: _alt,
          ratio: StratumMediaRatio.r16x9,
        ),
      ),
    );

    expect(tester.getSize(_subject), const Size(320, 180));
    expect(find.byType(OctoImage), findsNothing);
  });

  group('the screen reader node', () {
    const settle = Duration(milliseconds: 300);
    SemanticsFinder imageNodes() =>
        find.semantics.byFlag(SemanticsFlag.isImage);

    Future<Map<String, ImageProvider?>> pictures(WidgetTester tester) async => {
      'loading': PendingPicture(),
      'shown': ReadyPicture(await pictureOf(tester)),
      'missing': null,
      'failed': const BrokenPicture(),
    };

    // The alt text, then the placeholder's visible label while one shows.
    const read = {
      'loading': _alt,
      'shown': _alt,
      'missing': _alt,
      'failed': '$_alt\nImage unavailable',
    };

    for (final state in ['loading', 'shown', 'missing', 'failed']) {
      testWidgets('exactly one image node reads ${read[state]!.split('\n')}, '
          'with no value and no state, while the picture is $state', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _imageIn(
            100,
            StratumImage(
              image: (await pictures(tester))[state],
              semanticLabel: _alt,
            ),
          ),
        );
        await tester.pump(settle);

        expect(imageNodes(), findsOne);
        final data = imageNodes().evaluate().single.getSemanticsData();
        expect(data.label, read[state]);
        expect(data.value, isEmpty);
        expect(data.hint, isEmpty);
        expect(data.actions, 0);
        final flags = data.flagsCollection;
        expect(flags.isImage, isTrue);
        expect(flags.isButton, isFalse);
        expect(flags.isChecked, CheckedState.none);
        for (final tristate in [
          flags.isSelected,
          flags.isEnabled,
          flags.isToggled,
          flags.isExpanded,
          flags.isRequired,
          flags.isFocused,
        ]) {
          expect(tristate, Tristate.none);
        }
        expect(find.bySemanticsLabel(read[state]!), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('an empty look reads the alt text, then its visible label, and '
        'a shown picture reads the alt text alone', (tester) async {
      final handle = tester.ensureSemantics();
      final shown = ReadyPicture(await pictureOf(tester));
      for (final (image, expected) in [
        (null, '$_alt\nAdd a photo'),
        (shown, _alt),
      ]) {
        await tester.pumpWidget(
          _imageIn(
            100,
            StratumImage(
              image: image,
              semanticLabel: _alt,
              label: 'Add a photo',
            ),
          ),
        );
        await tester.pump(settle);

        expect(imageNodes().evaluate().single.label, expected);
      }
      handle.dispose();
    });

    testWidgets('a failed picture reads the alt text, then the given label in '
        'place of the built-in one', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _imageIn(
          100,
          const StratumImage(
            image: BrokenPicture(),
            semanticLabel: _alt,
            label: 'Could not load',
          ),
        ),
      );
      await tester.pump(settle);

      expect(imageNodes().evaluate().single.label, '$_alt\nCould not load');
      handle.dispose();
    });

    for (final language in ['en', 'th']) {
      testWidgets('a failed picture reads the built-in $language label after '
          'the alt text', (tester) async {
        final handle = tester.ensureSemantics();
        final built = builtInLabelsFor(Locale(language)).imageUnavailableLabel;
        await tester.pumpWidget(
          Localizations(
            locale: Locale(language),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: _imageIn(
              100,
              const StratumImage(image: BrokenPicture(), semanticLabel: _alt),
            ),
          ),
        );
        await tester.pump(settle);

        expect(imageNodes().evaluate().single.label, '$_alt\n$built');
        handle.dispose();
      });
    }

    testWidgets('a picture that loads after a failed one reads the alt text '
        'alone', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _imageIn(
          100,
          const StratumImage(image: BrokenPicture(), semanticLabel: _alt),
        ),
      );
      await tester.pump(settle);
      expect(imageNodes().evaluate().single.label, read['failed']);

      await tester.pumpWidget(
        _imageIn(
          100,
          StratumImage(
            image: ReadyPicture(await pictureOf(tester)),
            semanticLabel: _alt,
          ),
        ),
      );
      await tester.pump(settle);

      expect(imageNodes().evaluate().single.label, _alt);
      expect(find.bySemanticsLabel(RegExp('unavailable')), findsNothing);
      handle.dispose();
    });

    testWidgets('a decorative image adds no image node in any state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final state in ['loading', 'shown', 'missing', 'failed']) {
        await tester.pumpWidget(
          _imageIn(
            100,
            StratumImage.decorative(image: (await pictures(tester))[state]),
          ),
        );
        await tester.pump(settle);

        expect(imageNodes(), findsNothing, reason: state);
        expect(
          find.bySemanticsLabel(RegExp('unavailable')),
          findsNothing,
          reason: state,
        );
      }
      handle.dispose();
    });

    testWidgets('a failed picture shows its text on screen, for a named and '
        'a decorative image alike', (tester) async {
      final handle = tester.ensureSemantics();
      for (final image in const [
        StratumImage(image: BrokenPicture(), semanticLabel: _alt),
        StratumImage.decorative(image: BrokenPicture()),
      ]) {
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('en'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: _imageIn(200, image),
          ),
        );
        await tester.pump(settle);

        expect(find.text('Image unavailable'), findsOneWidget);
      }
      handle.dispose();
    });
  });

  testWidgets('the frame gets every prop the image passes', (tester) async {
    await tester.pumpWidget(
      _imageIn(
        100,
        const StratumImage(
          image: null,
          semanticLabel: _alt,
          thumbHash: 'abc',
          ratio: StratumMediaRatio.golden,
          portrait: true,
          loadingLook: StratumMediaLoadingLook.skeleton,
          loading: true,
          placeholder: SizedBox(key: Key('stand-in')),
          customStyle: StratumMediaStyle(gap: 2),
        ),
      ),
    );

    final frame = tester.widget<MediaFrame>(find.byType(MediaFrame));
    expect(frame.thumbHash, 'abc');
    expect(frame.ratio, StratumMediaRatio.golden);
    expect(frame.portrait, isTrue);
    expect(frame.loadingLook, StratumMediaLoadingLook.skeleton);
    expect(frame.loading, isTrue);
    expect(frame.customStyle, const StratumMediaStyle(gap: 2));
    expect(frame.emptyLook, isNotNull);
    expect(frame.failedLook, isNotNull);
    expect(
      frame.placeholder,
      isA<SizedBox>().having((w) => w.key, 'key', const Key('stand-in')),
    );
  });

  testWidgets('the decorative frame gets the placeholder too', (tester) async {
    await tester.pumpWidget(
      _imageIn(
        100,
        const StratumImage.decorative(
          image: null,
          placeholder: SizedBox(key: Key('stand-in')),
        ),
      ),
    );

    final frame = tester.widget<MediaFrame>(find.byType(MediaFrame));
    expect(
      frame.placeholder,
      isA<SizedBox>().having((w) => w.key, 'key', const Key('stand-in')),
    );
  });

  testWidgets('a null themeMode inside a component given dark draws the '
      'empty placeholder in the dark look', (tester) async {
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 200,
              child: _Given(
                themeMode: ThemeMode.dark,
                child: StratumImage(image: null, semanticLabel: _alt),
              ),
            ),
          ),
        ),
      ),
    );

    final dark = defaultThemeSet.dark!;
    final light = defaultThemeSet.light;
    expect(
      tester.widget<Icon>(find.byType(Icon)).color,
      isSameColorAs(dark.color.icon.defaults.tertiary),
    );
    expect(
      dark.color.icon.defaults.tertiary,
      isNot(isSameColorAs(light.color.icon.defaults.tertiary)),
    );
  });

  group('the close button', () {
    final light = defaultThemeSet.light;

    Widget host(
      StratumImage image, {
      Locale locale = const Locale('en'),
      TextDirection direction = TextDirection.ltr,
    }) => Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: Actions(
          actions: WidgetsApp.defaultActions,
          child: FocusScope(
            autofocus: true,
            child: themedHost(
              SizedBox(width: 200, child: image),
              textDirection: direction,
            ),
          ),
        ),
      ),
    );

    Finder button() => find.byType(StratumIconButton);

    /// The painted square of the button, which stays smaller than its
    /// tap target.
    Finder drawn() => find
        .descendant(of: button(), matching: find.byType(DecoratedBox))
        .first;

    StratumImage removable({
      ImageProvider? image,
      VoidCallback? onRemove,
      String? removeLabel,
      bool decorative = false,
      bool loading = false,
      StratumMediaStyle? customStyle,
      Widget? placeholder,
    }) => decorative
        ? StratumImage.decorative(
            image: image,
            onRemove: onRemove,
            removeLabel: removeLabel,
            loading: loading,
          )
        : StratumImage(
            image: image,
            semanticLabel: _alt,
            onRemove: onRemove,
            removeLabel: removeLabel,
            loading: loading,
            customStyle: customStyle,
            placeholder: placeholder,
          );

    testWidgets('no remove action shows no close button', (tester) async {
      await tester.pumpWidget(host(removable()));

      expect(button(), findsNothing);
    });

    testWidgets('mouse cursor: a mouse on the close button shows the enabled '
        'tap cursor, the forbidden cursor while disabled', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      Widget hovered({required bool disabled}) => themedHost(
        withCursorSentinel(
          SizedBox(
            width: 200,
            child: StratumDisabled(
              disabled: disabled,
              child: removable(onRemove: () {}),
            ),
          ),
        ),
      );

      await tester.pumpWidget(hovered(disabled: false));
      expect(
        await cursorAt(tester, tester.getCenter(button())),
        enabledTapCursor,
      );

      await tester.pumpWidget(hovered(disabled: true));
      await tester.pumpAndSettle();
      expect(
        await cursorAt(tester, tester.getCenter(button())),
        SystemMouseCursors.forbidden,
      );
    });

    testWidgets('a remove action shows one 24 px close button drawing the X '
        'glyph, 12 px in from the top-end corner on touch', (tester) async {
      await tester.pumpWidget(host(removable(onRemove: () {})));

      expect(button(), findsOne);
      expect(find.byIcon(PhosphorIconsRegular.x), findsOne);
      expect(tester.getSize(drawn()), const Size.square(24));
      final box = tester.getRect(_subject);
      final rect = tester.getRect(drawn());
      expect(box.right - rect.right, 12);
      expect(rect.top - box.top, 12);
    });

    testWidgets('under right-to-left text it sits top-left and its glyph '
        'does not mirror', (tester) async {
      await tester.pumpWidget(
        host(removable(onRemove: () {}), direction: TextDirection.rtl),
      );

      final box = tester.getRect(_subject);
      final rect = tester.getRect(drawn());
      expect(rect.left - box.left, 12);
      expect(rect.top - box.top, 12);
      expect(
        tester
            .widget<Icon>(find.byIcon(PhosphorIconsRegular.x))
            .icon
            ?.matchTextDirection,
        isFalse,
      );
      expect(
        find.descendant(of: button(), matching: find.byType(Transform)),
        findsNothing,
      );
    });

    testWidgets('a forced-mode image draws its close button in that mode '
        'over the ambient one', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: 200,
                child: StratumImage(
                  image: null,
                  semanticLabel: _alt,
                  onRemove: () {},
                  themeMode: ThemeMode.dark,
                ),
              ),
            ),
          ),
        ),
      );

      final dark = defaultThemeSet.dark!;
      final fills = [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(of: button(), matching: find.byType(DecoratedBox)),
        ))
          if (box.decoration case StyleDecoration(:final color?)) color,
      ];
      expect(fills.single, isSameColorAs(dark.color.button.shaded.normal));
      expect(
        dark.color.button.shaded.normal,
        isNot(isSameColorAs(light.color.button.shaded.normal)),
      );
      expect(
        tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.x)).color,
        isSameColorAs(dark.color.icon.defaults.primaryOnColor),
      );
    });

    testWidgets('a closeButton style replaces the fill and the glyph color '
        'and keeps the rest of the default look', (tester) async {
      const fill = Color(0xFF123456);
      const glyph = Color(0xFFFEDCBA);
      await tester.pumpWidget(
        host(
          removable(
            onRemove: () {},
            customStyle: const StratumMediaStyle(
              closeButton: StratumIconButtonCustomStyle(
                background: fill,
                foreground: glyph,
              ),
            ),
          ),
        ),
      );

      final fills = [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(of: button(), matching: find.byType(DecoratedBox)),
        ))
          if (box.decoration case StyleDecoration(:final color?)) color,
      ];
      expect(fills.single, isSameColorAs(fill));
      expect(
        tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.x)).color,
        glyph,
      );
      expect(tester.getSize(drawn()), const Size.square(24));
      expect(tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.x)).size, 16);
    });

    testWidgets('a tap calls the remove action once', (tester) async {
      var removals = 0;
      await tester.pumpWidget(host(removable(onRemove: () => removals++)));

      await tester.tap(button());

      expect(removals, 1);
    });

    for (final (name, key) in [
      ('Enter', LogicalKeyboardKey.enter),
      ('Space', LogicalKeyboardKey.space),
    ]) {
      testWidgets('$name on the focused close button calls the remove '
          'action once', (tester) async {
        var removals = 0;
        await tester.pumpWidget(host(removable(onRemove: () => removals++)));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pump();

        expect(removals, 1);
      });
    }

    for (final (name, picture) in [
      ('busy with no picture', 'none'),
      ('busy over a picture that failed', 'failed'),
      ('busy over a shown picture', 'shown'),
    ]) {
      testWidgets('a tap still calls the remove action once while the box '
          'is $name', (tester) async {
        var removals = 0;
        ImageProvider? image;
        if (picture == 'failed') image = const BrokenPicture();
        if (picture == 'shown') image = ReadyPicture(await pictureOf(tester));
        await tester.pumpWidget(
          host(
            removable(image: image, loading: true, onRemove: () => removals++),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(button());

        expect(removals, 1);
      });
    }

    testWidgets('it paints last, above a failed picture', (tester) async {
      await tester.pumpWidget(
        host(removable(image: const BrokenPicture(), onRemove: () {})),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final frame = tester.widget<StackLayout>(
        find
            .descendant(
              of: find.byType(MediaFrame),
              matching: find.byType(StackLayout),
            )
            .first,
      );
      final last = frame.children.last;
      expect(last, isA<PositionedDirectional>());
      expect(
        find.descendant(
          of: find.byWidget(last),
          matching: find.byType(StratumIconButton),
        ),
        findsOne,
      );
    });

    for (final (locale, name) in [
      (const Locale('en'), 'Remove photo'),
      (const Locale('th'), 'ลบรูปภาพ'),
    ]) {
      testWidgets('a screen reader reads the built-in "$name" as a button '
          'under ${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(removable(onRemove: () {}), locale: locale),
        );

        final node = tester.getSemantics(find.bySemanticsLabel(name));
        expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
        handle.dispose();
      });
    }

    testWidgets('a screen reader reads the given remove label as a button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(removable(onRemove: () {}, removeLabel: 'Remove cover')),
      );

      final node = tester.getSemantics(find.bySemanticsLabel('Remove cover'));
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
      expect(find.bySemanticsLabel('Remove photo'), findsNothing);
      handle.dispose();
    });

    testWidgets('it is the one Tab stop of the image', (tester) async {
      await tester.pumpWidget(host(removable(onRemove: () {})));
      final scope = FocusScope.of(tester.element(button()));

      expect(
        scope.traversalDescendants.where((node) => node.canRequestFocus),
        hasLength(1),
      );
      scope.nextFocus();
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumIconButton>(),
        isNotNull,
      );
    });

    testWidgets('a placeholder leaves the close button on top and focused by '
        'Tab', (tester) async {
      var removals = 0;
      await tester.pumpWidget(
        host(
          removable(
            onRemove: () => removals++,
            placeholder: const ColoredBox(
              key: Key('stand-in'),
              color: Color(0xFF000000),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('stand-in')), findsOneWidget);
      await tester.tap(button());
      expect(removals, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumIconButton>(),
        isNotNull,
      );
    });

    testWidgets('its button node is a child of the image node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(removable(onRemove: () {})));

      final imageNode = find.semantics
          .byFlag(SemanticsFlag.isImage)
          .evaluate()
          .single;
      final buttonNode = find.semantics
          .byLabel('Remove photo')
          .evaluate()
          .single;
      expect(_ancestorsOf(buttonNode), contains(imageNode));
      handle.dispose();
    });

    testWidgets('a decorative image keeps the button node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(removable(decorative: true, onRemove: () {})),
      );

      expect(find.semantics.byFlag(SemanticsFlag.isImage), findsNothing);
      expect(find.semantics.byLabel('Remove photo'), findsOne);
      handle.dispose();
    });

    testWidgets('the drawn size stays 24 px while the tap target meets each '
        'platform minimum', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(removable(onRemove: () {})));

      expect(tester.getSize(drawn()), const Size.square(24));
      expect(tester.getSize(button()).shortestSide, greaterThanOrEqualTo(44));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('it draws a 16 px glyph in the on-color icon color, 4 px '
        'in from a full-radius square', (tester) async {
      await tester.pumpWidget(host(removable(onRemove: () {})));

      final glyph = tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.x));
      expect(glyph.size, 16);
      expect(glyph.color, fakeTheme.color.icon.defaults.primaryOnColor);
      final inset =
          tester.getTopLeft(find.byIcon(PhosphorIconsRegular.x)) -
          tester.getTopLeft(drawn());
      expect(inset, const Offset(4, 4));
      final style = tester
          .widget<ContainerLayout>(
            find.descendant(
              of: button(),
              matching: find.byType(ContainerLayout),
            ),
          )
          .style!;
      final full = StratumTheme.of(tester.element(button())).radius.full;
      expect(style.borderRadius, BorderRadius.circular(full));
      expect(style.padding, const EdgeInsets.all(4));
    });

    testWidgets('on android a closeButton style with a larger side keeps the '
        'drawn square 12 px in from the corner and the target inside the '
        'box', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        host(
          removable(
            onRemove: () {},
            customStyle: const StratumMediaStyle(
              closeButton: StratumIconButtonCustomStyle(side: 40),
            ),
          ),
        ),
      );

      final box = tester.getRect(_subject);
      final rect = tester.getRect(drawn());
      final area = tester.getRect(button());
      expect(rect.size, const Size.square(40));
      expect(box.right - rect.right, 12);
      expect(rect.top - box.top, 12);
      expect(area.right, lessThanOrEqualTo(box.right));
      expect(area.top, greaterThanOrEqualTo(box.top));
    });

    for (final (platform, target, inset) in [
      (TargetPlatform.android, 48.0, 12.0),
      (TargetPlatform.iOS, 44.0, 12.0),
      (TargetPlatform.fuchsia, 48.0, 12.0),
      (TargetPlatform.macOS, 24.0, 8.0),
      (TargetPlatform.windows, 24.0, 8.0),
      (TargetPlatform.linux, 24.0, 8.0),
    ]) {
      testWidgets('on ${platform.name} the target is $target px and the '
          'drawn square sits $inset px in from the corner', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(host(removable(onRemove: () {})));

        expect(tester.getSize(button()), Size.square(target));
        final box = tester.getRect(_subject);
        final rect = tester.getRect(drawn());
        expect(rect.size, const Size.square(24));
        expect(box.right - rect.right, inset);
        expect(rect.top - box.top, inset);
      });

      testWidgets('on ${platform.name} a tap at each corner of the whole '
          'target calls the remove action and the target lies inside the '
          'box', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        var removals = 0;
        await tester.pumpWidget(host(removable(onRemove: () => removals++)));

        final box = tester.getRect(_subject);
        final area = tester.getRect(button());
        expect(box.contains(area.topLeft), isTrue);
        expect(box.contains(area.bottomRight - const Offset(1, 1)), isTrue);
        expect(area.right, lessThanOrEqualTo(box.right));
        expect(area.top, greaterThanOrEqualTo(box.top));
        for (final corner in [
          area.topLeft + const Offset(1, 1),
          area.topRight + const Offset(-1, 1),
          area.bottomLeft + const Offset(1, -1),
          area.bottomRight + const Offset(-1, -1),
        ]) {
          await tester.tapAt(corner);
        }

        expect(removals, 4);
      });
    }

    for (final withAction in [false, true]) {
      testWidgets(
        'a tight parent fills the box ${withAction ? 'with' : 'without'}'
        ' a remove action',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                width: 100,
                height: 100,
                child: StratumImage(
                  image: null,
                  semanticLabel: _alt,
                  ratio: StratumMediaRatio.r16x9,
                  onRemove: withAction ? () {} : null,
                ),
              ),
            ),
          );

          final surface = find
              .descendant(of: _subject, matching: find.byType(DecoratedBox))
              .first;
          expect(tester.getSize(surface), const Size(100, 100));
        },
      );
    }

    testWidgets('a remove action arriving later keeps the picture state', (
      tester,
    ) async {
      final picture = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(host(removable(image: picture)));
      final before = tester.state(find.byType(CoverPicture));

      await tester.pumpWidget(host(removable(image: picture, onRemove: () {})));

      expect(tester.state(find.byType(CoverPicture)), same(before));
    });

    /// A removable Image wide enough that a cell of the reading is under 6 px.
    Widget wide({
      ImageProvider? image,
      String? thumbHash,
      Widget? placeholder,
      StratumIconButtonCustomStyle? closeButton,
    }) => SizedBox(
      width: 360,
      child: StratumImage(
        semanticLabel: _alt,
        image: image,
        thumbHash: thumbHash,
        onRemove: () {},
        customStyle: StratumMediaStyle(closeButton: closeButton),
        placeholder: placeholder,
      ),
    );

    testWidgets(
      'over a bright picture the close button takes the faint look, over a '
      'dark one the strong look',
      (tester) async {
        for (final (color, tone) in [
          (_white, MediaTone.faint),
          (_black, MediaTone.strong),
        ]) {
          final image = await coloredPicture(tester, color);
          await tester.pumpWidget(themedHost(wide(image: image), theme: light));
          await settleCloseButton(tester);

          expectCloseButtonTone(tester, tone, light);
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('a picture that arrives leaves the close button in the strong '
        'look until it has faded in', (tester) async {
      final bright = await coloredPicture(tester, _white);
      final image = PendingPicture();
      await tester.pumpWidget(themedHost(wide(image: image), theme: light));
      await settleCloseButton(tester);
      expectCloseButtonTone(tester, MediaTone.strong, light);

      image.arrive(bright.image.clone());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expectCloseButtonTone(tester, MediaTone.strong, light);

      await tester.pump(const Duration(seconds: 1));
      await settleCloseButton(tester);
      expectCloseButtonTone(tester, MediaTone.faint, light);
    });

    testWidgets('while the picture loads, and once it fails, the close button '
        'is in the strong look', (tester) async {
      final hash = await brightHash(tester);
      const still = ColoredBox(color: _white, child: SizedBox.expand());
      for (final (state, image) in [
        ('loading', wide(image: PendingPicture())),
        (
          'loading with a preview',
          wide(image: PendingPicture(), thumbHash: hash),
        ),
        (
          'loading with a placeholder',
          wide(image: PendingPicture(), placeholder: still),
        ),
        ('failed', wide(image: const BrokenPicture())),
        (
          'failed with a placeholder',
          wide(image: const BrokenPicture(), placeholder: still),
        ),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(themedHost(image, theme: light));
        expectCloseButtonTone(tester, MediaTone.strong, light);

        await settleCloseButton(tester);
        printOnFailure(state);
        expectCloseButtonTone(tester, MediaTone.strong, light);
      }
    });

    testWidgets('with no picture the close button keeps the on-color X on the '
        'shaded fill', (tester) async {
      const still = ColoredBox(color: _white, child: SizedBox.expand());
      for (final image in [
        wide(),
        wide(placeholder: still),
        inBrightGround(wide()),
        inBrightGround(wide(placeholder: still)),
      ]) {
        await tester.pumpWidget(themedHost(image, theme: light));
        await settleCloseButton(tester);

        expectCloseButtonOffPicture(tester, light);
      }
    });

    testWidgets(
      'a closeButton style wins over the look, field by field, and an '
      'opaque background takes none of it',
      (tester) async {
        const red = Color(0xFFFF0000);
        const seeThrough = Color(0x80FF0000);
        final image = await coloredPicture(tester, _white);
        final look = mediaLookOf(
          MediaTone.faint,
          plateOpacity: light.opacity.mediaPlate,
        );
        for (final (own, fill, glyph) in [
          (
            const StratumIconButtonCustomStyle(background: red),
            red,
            light.color.icon.defaults.primaryOnColor,
          ),
          (
            const StratumIconButtonCustomStyle(background: seeThrough),
            seeThrough,
            look.content,
          ),
          (const StratumIconButtonCustomStyle(foreground: red), look.fill, red),
        ]) {
          await tester.pumpWidget(
            themedHost(
              wide(image: image, closeButton: own),
              theme: light,
            ),
          );
          await settleCloseButton(tester);

          expectCloseButtonColors(tester, fill: fill, glyph: glyph);
        }
      },
    );
  });

  group('the empty and failed looks', () {
    const cover = 'Add a cover';
    const sampleHash = '3OcRJYB4d3h/iIeHeEh3eIhw+j2w';

    Finder icon() => find.byIcon(PhosphorIconsFill.image);
    Finder preview() => find.byWidgetPredicate(
      (widget) => widget is Image && widget.image is ThumbHashImage,
    );

    Widget host(
      StratumImage image, {
      double width = 200,
      double textScale = 1,
      TextHeightBehavior? heightBehavior,
      Locale locale = const Locale('en'),
    }) => Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: DefaultTextHeightBehavior(
          textHeightBehavior: heightBehavior ?? const TextHeightBehavior(),
          child: themedHost(SizedBox(width: width, child: image)),
        ),
      ),
    );

    testWidgets('a placeholder replaces the icon and label while empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: null,
            semanticLabel: _alt,
            label: cover,
            placeholder: SizedBox(key: Key('stand-in')),
          ),
        ),
      );

      expect(find.byKey(const Key('stand-in')), findsOneWidget);
      expect(find.byType(MediaPlaceholder), findsNothing);
    });

    testWidgets('removing the placeholder over a failed picture brings back '
        'the failed look', (tester) async {
      Widget image({Widget? placeholder}) => host(
        StratumImage(
          image: const BrokenPicture(),
          semanticLabel: _alt,
          placeholder: placeholder,
        ),
      );
      await tester.pumpWidget(
        image(placeholder: const SizedBox(key: Key('stand-in'))),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('stand-in')), findsOneWidget);
      expect(find.byType(MediaPlaceholder), findsNothing);

      await tester.pumpWidget(image());
      await tester.pumpAndSettle();

      expect(find.byType(MediaPlaceholder), findsOneWidget);
    });

    testWidgets('an image with a placeholder and no hash keeps it through a '
        'load that then fails', (tester) async {
      final pending = PendingPicture();
      await tester.pumpWidget(
        host(
          StratumImage(
            image: pending,
            semanticLabel: _alt,
            placeholder: const SizedBox(key: Key('stand-in')),
          ),
        ),
      );
      await tester.pump();

      void expectPlaceholderOnly() {
        expect(find.byKey(const Key('stand-in')), findsOneWidget);
        expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
        expect(find.byType(MediaPlaceholder), findsNothing);
      }

      expectPlaceholderOnly();

      pending.fail();
      await tester.pumpAndSettle();

      expectPlaceholderOnly();
    });

    for (final picture in ['empty', 'failed']) {
      for (final (label, showIcon) in [
        (null, true),
        (cover, true),
        (null, false),
        (cover, false),
      ]) {
        testWidgets('label and showIcon change nothing beside a placeholder '
            'over an $picture picture (label $label, icon $showIcon)', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            host(
              StratumImage(
                image: picture == 'failed' ? const BrokenPicture() : null,
                semanticLabel: _alt,
                label: label,
                showIcon: showIcon,
                placeholder: const SizedBox(key: Key('stand-in')),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(MediaPlaceholder), findsNothing);
          expect(find.byKey(const Key('stand-in')), findsOneWidget);
          final nodes = find.semantics.byFlag(SemanticsFlag.isImage);
          expect(nodes.evaluate().single.label, _alt);
          handle.dispose();
        });
      }
    }

    testWidgets('no picture shows the icon above the label', (tester) async {
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: null,
            semanticLabel: _alt,
            label: cover,
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );

      expect(icon(), findsOneWidget);
      expect(find.text(cover), findsOneWidget);
      expect(
        tester.getBottomLeft(icon()).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.text(cover)).dy),
      );
      expect(
        tester.getCenter(icon()).dx,
        tester.getCenter(find.text(cover)).dx,
      );
    });

    testWidgets('no picture and no label shows the icon alone', (tester) async {
      await tester.pumpWidget(
        host(const StratumImage(image: null, semanticLabel: _alt)),
      );

      expect(icon(), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('a failed picture shows the icon above the label', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: BrokenPicture(),
            semanticLabel: _alt,
            label: cover,
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(icon(), findsOneWidget);
      expect(find.text(cover), findsOneWidget);
      expect(find.text('Image unavailable'), findsNothing);
    });

    for (final (locale, text) in [
      (const Locale('en'), 'Image unavailable'),
      (const Locale('th'), 'แสดงรูปภาพไม่ได้'),
    ]) {
      testWidgets('a failed picture with no label reads the built-in string '
          'under ${locale.languageCode}', (tester) async {
        await tester.pumpWidget(
          host(
            const StratumImage(
              image: BrokenPicture(),
              semanticLabel: _alt,
              ratio: StratumMediaRatio.r2x1,
            ),
            locale: locale,
          ),
        );
        await tester.pumpAndSettle();

        expect(icon(), findsOneWidget);
        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('a failed picture after a ThumbHash preview drops the '
        'preview', (tester) async {
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: BrokenPicture(),
            semanticLabel: _alt,
            thumbHash: sampleHash,
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );
      expect(preview(), findsOneWidget);

      await tester.pumpAndSettle();

      expect(preview(), findsNothing);
      expect(icon(), findsOneWidget);
      expect(find.text('Image unavailable'), findsOneWidget);
    });

    testWidgets('showIcon false hides the icon and keeps the label', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: null,
            semanticLabel: _alt,
            label: cover,
            showIcon: false,
          ),
        ),
      );

      expect(icon(), findsNothing);
      expect(find.text(cover), findsOneWidget);
    });

    testWidgets('the empty look hides while loading holds', (tester) async {
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: null,
            semanticLabel: _alt,
            label: cover,
            loading: true,
          ),
        ),
      );

      expect(icon(), findsNothing);
      expect(find.text(cover), findsNothing);
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    });

    testWidgets('at twice the text scale the label wraps and the icon hides '
        'with no overflow', (tester) async {
      const long = 'Add a cover for this album';
      Future<Size> labelAt(double scale, String text) async {
        await tester.pumpWidget(
          host(
            StratumImage(
              image: null,
              semanticLabel: _alt,
              label: text,
              ratio: StratumMediaRatio.r2x1,
            ),
            textScale: scale,
          ),
        );
        return tester.getSize(find.text(text));
      }

      final oneLine = await labelAt(2, 'Add');
      expect(icon(), findsOneWidget);

      final wrapped = await labelAt(2, long);

      expect(wrapped.height, greaterThan(oneLine.height));
      expect(icon(), findsNothing);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), const Size(200, 100));
    });

    testWidgets('a box smaller than its label clips it without an overflow '
        'error', (tester) async {
      await tester.pumpWidget(
        host(
          const StratumImage(image: null, semanticLabel: _alt, label: cover),
          width: 40,
        ),
      );

      expect(icon(), findsNothing);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), const Size(40, 40));
    });

    testWidgets('the icon shows when the drawn column fits the box, whatever '
        'the ambient text height behavior', (tester) async {
      const tight = TextHeightBehavior(
        applyHeightToFirstAscent: false,
        applyHeightToLastDescent: false,
      );
      StratumImage image() =>
          const StratumImage(image: null, semanticLabel: _alt, label: 'Add');
      await tester.pumpWidget(host(image(), heightBehavior: tight));
      final drawn = tester.getSize(find.text('Add')).height;
      final iconSize = tester.getSize(icon()).height;
      const gap = 4.0;

      await tester.pumpWidget(
        host(
          image(),
          width: iconSize + gap + drawn + 0.5,
          heightBehavior: tight,
        ),
      );

      expect(icon(), findsOneWidget);
    });

    testWidgets('a label taller than the box starts at the box top', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const StratumImage(image: null, semanticLabel: _alt, label: cover),
          width: 40,
        ),
      );

      expect(
        tester.getTopLeft(find.text(cover)).dy,
        tester.getTopLeft(_subject).dy,
      );
    });

    for (final (name, build) in <(String, Widget Function())>[
      (
        'StratumImage.label',
        () => StratumImage(image: null, semanticLabel: _alt, label: ''),
      ),
      (
        'StratumImage.decorative.label',
        () => StratumImage.decorative(image: null, label: ''),
      ),
    ]) {
      test('an empty label asserts in debug builds: $name', () {
        expect(build, throwsAssertionNaming(name));
      });
    }

    testWidgets('showLabel false draws no label text and the image node '
        'still reads the alt text then the label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: null,
            semanticLabel: _alt,
            label: cover,
            showLabel: false,
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );

      expect(icon(), findsOneWidget);
      expect(find.text(cover), findsNothing);
      final nodes = find.semantics.byFlag(SemanticsFlag.isImage);
      expect(nodes.evaluate().single.label, '$_alt\n$cover');
      handle.dispose();
    });

    testWidgets('showLabel true, the default, draws the label in the empty '
        'look', (tester) async {
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: null,
            semanticLabel: _alt,
            label: cover,
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );

      expect(find.text(cover), findsOneWidget);
    });

    testWidgets('a decorative image with showLabel false draws no label text '
        'and adds no semantics node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const StratumImage.decorative(
            image: null,
            label: cover,
            showLabel: false,
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );

      expect(icon(), findsOneWidget);
      expect(find.text(cover), findsNothing);
      expect(find.bySemanticsLabel(cover), findsNothing);
      expect(find.semantics.byFlag(SemanticsFlag.isImage), findsNothing);
      handle.dispose();
    });

    testWidgets('showLabel false still draws the caller label in the failed '
        'look', (tester) async {
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: BrokenPicture(),
            semanticLabel: _alt,
            label: cover,
            showLabel: false,
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(cover), findsOneWidget);
    });

    for (final (locale, text) in [
      (const Locale('en'), 'Image unavailable'),
      (const Locale('th'), 'แสดงรูปภาพไม่ได้'),
    ]) {
      testWidgets('showLabel false still draws the built-in unavailable text '
          'in a failed look under ${locale.languageCode}', (tester) async {
        await tester.pumpWidget(
          host(
            const StratumImage(
              image: BrokenPicture(),
              semanticLabel: _alt,
              showLabel: false,
              ratio: StratumMediaRatio.r2x1,
            ),
            locale: locale,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('the custom style sets the icon size and color, the gap, and '
        'the label style', (tester) async {
      await tester.pumpWidget(
        host(
          const StratumImage(
            image: null,
            semanticLabel: _alt,
            label: cover,
            ratio: StratumMediaRatio.r2x1,
            customStyle: StratumMediaStyle(
              iconSize: 20,
              gap: 10,
              iconColor: Color(0xFFFF0000),
              labelStyle: TextStyle(color: Color(0xFF0000FF)),
            ),
          ),
        ),
      );

      expect(tester.getSize(icon()), const Size(20, 20));
      expect(tester.widget<Icon>(icon()).color, const Color(0xFFFF0000));
      expect(
        tester.getTopLeft(find.text(cover)).dy -
            tester.getBottomLeft(icon()).dy,
        10,
      );
      expect(
        tester.widget<Text>(find.text(cover)).style?.color,
        const Color(0xFF0000FF),
      );
    });
  });

  group('metrics', () {
    final tuned = StratumMediaMetrics.of(WidgetSize.medium)
        .copyWith(iconSize: 20, closeInset: 16);
    final tall = StratumSpinnerMetrics.of(WidgetSize.medium).copyWith(side: 24);

    /// Both constructors over the same arguments, by name.
    final builders =
        <
          String,
          StratumImage Function({
            ImageProvider? image,
            bool loading,
            VoidCallback? onRemove,
            StratumMediaMetrics? metrics,
            StratumSpinnerMetrics? spinnerMetrics,
            StratumMediaStyle? customStyle,
          })
        >{
          'the default constructor':
              ({
                image,
                loading = false,
                onRemove,
                metrics,
                spinnerMetrics,
                customStyle,
              }) => StratumImage(
                image: image,
                semanticLabel: _alt,
                label: 'Add',
                loading: loading,
                onRemove: onRemove,
                metrics: metrics,
                spinnerMetrics: spinnerMetrics,
                customStyle: customStyle,
              ),
          'the decorative constructor':
              ({
                image,
                loading = false,
                onRemove,
                metrics,
                spinnerMetrics,
                customStyle,
              }) => StratumImage.decorative(
                image: image,
                label: 'Add',
                loading: loading,
                onRemove: onRemove,
                metrics: metrics,
                spinnerMetrics: spinnerMetrics,
                customStyle: customStyle,
              ),
        };

    for (final MapEntry(key: name, value: build) in builders.entries) {
      testWidgets('$name draws the metrics close inset, while a sibling with '
          'none keeps the constant, and a custom style inset wins', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        Future<double> insetOf(
          StratumMediaMetrics? metrics, [
          StratumMediaStyle? style,
        ]) async {
          await tester.pumpWidget(
            _imageIn(
              200,
              build(onRemove: () {}, metrics: metrics, customStyle: style),
            ),
          );
          return tester.getRect(_subject).right -
              tester.getRect(find.byType(MediaCloseButton)).right;
        }

        expect(await insetOf(tuned), 16);
        expect(await insetOf(null), 8);
        expect(await insetOf(tuned, const StratumMediaStyle(closeInset: 3)), 3);
      });

      testWidgets('$name draws the metrics icon size in its placeholder '
          'look, while a sibling with none keeps the constant', (tester) async {
        final icon = find.byIcon(PhosphorIconsFill.image);
        await tester.pumpWidget(_imageIn(200, build(metrics: tuned)));
        expect(tester.getSize(icon), const Size(20, 20));

        await tester.pumpWidget(_imageIn(200, build()));
        expect(tester.getSize(icon), const Size(32, 32));
      });

      testWidgets('$name passes spinnerMetrics to its loading spinner, while '
          'a sibling with none keeps the step', (tester) async {
        final arc = find.byType(CircularProgressIndicator);
        await tester.pumpWidget(
          _imageIn(200, build(image: PendingPicture(), spinnerMetrics: tall)),
        );
        expect(tester.getSize(arc), const Size(24, 24));

        await tester.pumpWidget(_imageIn(200, build(image: PendingPicture())));
        expect(tester.getSize(arc), const Size(48, 48));
      });
    }
  });
}

/// The ancestors of [node], nearest first.
List<SemanticsNode> _ancestorsOf(SemanticsNode node) => [
  for (var up = node.parent; up != null; up = up.parent) up,
];
