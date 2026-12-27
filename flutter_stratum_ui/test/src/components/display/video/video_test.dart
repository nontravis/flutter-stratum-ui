import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/blurred_picture.dart';
import '../media/close_button_probe.dart';
import '../media/fake_picture.dart';

const _clip = 'Product tour';
const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _sampleHash = '3OcRJYB4d3h/iIeHeEh3eIhw+j2w';

Finder get _subject => find.byType(StratumVideo);
Finder get _icon => find.byIcon(PhosphorIconsFill.filmStrip);
Finder get _spinner => find.byType(StratumSpinnerIndeterminate);
Finder get _preview => find.byWidgetPredicate(
  (widget) => widget is Image && widget.image is ThumbHashImage,
);

Widget _host(
  StratumVideo video, {
  double width = 200,
  Locale locale = const Locale('en'),
}) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: themedHost(SizedBox(width: width, child: video)),
);

void main() {
  tearDown(() {
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  group('the box', () {
    testWidgets('a 16:9 poster 320 px wide gets a 320 by 180 px box', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumVideo(
            semanticLabel: _clip,
            poster: ReadyPicture(await pictureOf(tester, width: 640)),
            ratio: StratumMediaRatio.r16x9,
          ),
          width: 320,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(_subject), const Size(320, 180));
      expect(tester.getSize(find.byType(RawImage)), const Size(320, 180));
    });

    testWidgets('the ratio defaults to square and portrait swaps the sides', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StratumVideo(semanticLabel: _clip)));
      expect(tester.getSize(_subject), const Size(200, 200));

      await tester.pumpWidget(
        _host(
          const StratumVideo(
            semanticLabel: _clip,
            ratio: StratumMediaRatio.r4x3,
            portrait: true,
          ),
        ),
      );
      expect(tester.getSize(_subject).width, 200);
      expect(tester.getSize(_subject).height, closeTo(266.7, 1));
    });
  });

  group('the loading looks', () {
    testWidgets('a loading poster shows the ThumbHash preview in place of '
        'the spinner', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumVideo(
            semanticLabel: _clip,
            poster: PendingPicture(),
            thumbHash: _sampleHash,
          ),
        ),
      );

      expect(_preview, findsOneWidget);
      expect(_spinner, findsNothing);
    });

    testWidgets('the skeleton look shows one shimmer and no spinner', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumVideo(
            semanticLabel: _clip,
            poster: PendingPicture(),
            loadingLook: StratumMediaLoadingLook.skeleton,
          ),
        ),
      );

      expect(find.byType(SkeletonShape), findsOneWidget);
      expect(_spinner, findsNothing);
    });

    testWidgets('loading with no poster shows the spinner and hides the '
        'icon', (tester) async {
      await tester.pumpWidget(
        _host(const StratumVideo(semanticLabel: _clip, loading: true)),
      );

      expect(_spinner, findsOneWidget);
      expect(_icon, findsNothing);
    });
  });

  testWidgets('a poster arriving after the first frame crossfades in over '
      'the spinner', (tester) async {
    final poster = PendingPicture();
    await tester.pumpWidget(
      _host(StratumVideo(semanticLabel: _clip, poster: poster)),
    );
    poster.arrive(await pictureOf(tester));
    await tester.pump();

    double opacity() => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byType(RawImage),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    expect(_spinner, findsOneWidget);
    expect(opacity(), 0);

    await tester.pump(const Duration(milliseconds: 266));

    expect(_spinner, findsNothing);
    expect(opacity(), 1);
  });

  testWidgets('loading over a shown poster blurs it with no spinner', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        StratumVideo(
          semanticLabel: _clip,
          poster: ReadyPicture(await pictureOf(tester)),
          loading: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expectBlurredAlone(tester, _subject);
    expect(_spinner, findsNothing);
  });

  group('the empty and failed looks', () {
    testWidgets('no poster shows the icon alone, centered', (tester) async {
      await tester.pumpWidget(_host(const StratumVideo(semanticLabel: _clip)));

      expect(_icon, findsOneWidget);
      expect(find.byType(Text), findsNothing);
      expect(tester.getCenter(_icon), tester.getCenter(_subject));
    });

    testWidgets('a failed poster shows the icon above the label', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumVideo(
            semanticLabel: _clip,
            poster: BrokenPicture(),
            label: 'No preview',
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_icon, findsOneWidget);
      expect(find.text('No preview'), findsOneWidget);
      expect(find.text('Video unavailable'), findsNothing);
      expect(
        tester.getBottomLeft(_icon).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.text('No preview')).dy),
      );
    });

    for (final (locale, text) in [
      (const Locale('en'), 'Video unavailable'),
      (const Locale('th'), 'แสดงวิดีโอไม่ได้'),
    ]) {
      testWidgets('a failed poster with no label reads the built-in string '
          'under ${locale.languageCode}', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumVideo(
              semanticLabel: _clip,
              poster: BrokenPicture(),
              ratio: StratumMediaRatio.r2x1,
            ),
            locale: locale,
          ),
        );
        await tester.pumpAndSettle();

        expect(_icon, findsOneWidget);
        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('a failed poster after a ThumbHash preview drops the '
        'preview', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumVideo(
            semanticLabel: _clip,
            poster: BrokenPicture(),
            thumbHash: _sampleHash,
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );
      expect(_preview, findsOneWidget);

      await tester.pumpAndSettle();

      expect(_preview, findsNothing);
      expect(find.text('Video unavailable'), findsOneWidget);
    });

    testWidgets('showIcon false hides the icon and keeps the failed text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumVideo(
            semanticLabel: _clip,
            poster: BrokenPicture(),
            showIcon: false,
            ratio: StratumMediaRatio.r2x1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_icon, findsNothing);
      expect(find.text('Video unavailable'), findsOneWidget);
    });
  });

  group('the close button', () {
    final light = defaultThemeSet.light;

    Widget host(
      StratumVideo video, {
      Locale locale = const Locale('en'),
      TextDirection direction = TextDirection.ltr,
      Widget Function(Widget video)? around,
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
              SizedBox(
                width: 200,
                child: around == null ? video : around(video),
              ),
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

    StratumVideo removable({
      ImageProvider? poster,
      VoidCallback? onRemove,
      String? removeLabel,
      bool loading = false,
      Widget? child,
      StratumMediaStyle? customStyle,
    }) => StratumVideo(
      semanticLabel: _clip,
      poster: poster,
      onRemove: onRemove,
      removeLabel: removeLabel,
      loading: loading,
      customStyle: customStyle,
      child: child,
    );

    bool onCloseButton() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumIconButton>() !=
        null;

    testWidgets('no remove action shows no close button', (tester) async {
      await tester.pumpWidget(host(removable()));

      expect(button(), findsNothing);
    });

    testWidgets('mouse cursor: a mouse on the close button shows the enabled '
        'tap cursor, the forbidden cursor while disabled', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await tester.pumpWidget(
        host(removable(onRemove: () {}), around: withCursorSentinel),
      );
      expect(
        await cursorAt(tester, tester.getCenter(button())),
        enabledTapCursor,
      );

      await tester.pumpWidget(
        host(
          removable(onRemove: () {}),
          around: (video) =>
              withCursorSentinel(StratumDisabled(disabled: true, child: video)),
        ),
      );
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

    testWidgets('a forced-mode video draws its close button in that mode '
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
                child: StratumVideo(
                  semanticLabel: _clip,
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
      ('busy with no poster', 'none'),
      ('busy over a poster that failed', 'failed'),
      ('busy over a shown poster', 'shown'),
    ]) {
      testWidgets('a tap still calls the remove action once while the box '
          'is $name', (tester) async {
        var removals = 0;
        ImageProvider? poster;
        if (picture == 'failed') poster = const BrokenPicture();
        if (picture == 'shown') poster = ReadyPicture(await pictureOf(tester));
        await tester.pumpWidget(
          host(
            removable(
              poster: poster,
              loading: true,
              onRemove: () => removals++,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(button());

        expect(removals, 1);
      });
    }

    testWidgets('it paints last, above a failed poster and a child', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          removable(
            poster: const BrokenPicture(),
            onRemove: () {},
            child: const _Player(),
          ),
        ),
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
      (const Locale('en'), 'Remove video'),
      (const Locale('th'), 'ลบวิดีโอ'),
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
        host(removable(onRemove: () {}, removeLabel: 'Remove intro clip')),
      );

      final node = tester.getSemantics(
        find.bySemanticsLabel('Remove intro clip'),
      );
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
      expect(find.bySemanticsLabel('Remove video'), findsNothing);
      handle.dispose();
    });

    testWidgets('with no child it is the one Tab stop of the video', (
      tester,
    ) async {
      await tester.pumpWidget(host(removable(onRemove: () {})));
      final scope = FocusScope.of(tester.element(button()));

      expect(
        scope.traversalDescendants.where((node) => node.canRequestFocus),
        hasLength(1),
      );
      scope.nextFocus();
      await tester.pump();
      expect(onCloseButton(), isTrue);
    });

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      testWidgets('on ${platform.name} with a child Tab reaches the close '
          'button first, then the controls of the child', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          host(
            removable(
              onRemove: () {},
              child: const Align(
                alignment: AlignmentDirectional.topStart,
                child: _Player(),
              ),
            ),
          ),
        );
        final scope = FocusScope.of(tester.element(button()))..nextFocus();
        await tester.pump();
        expect(onCloseButton(), isTrue);

        scope.nextFocus();
        await tester.pump();
        expect(FocusManager.instance.primaryFocus?.debugLabel, 'Play');

        scope.nextFocus();
        await tester.pump();
        expect(FocusManager.instance.primaryFocus?.debugLabel, 'Pause');
      });
    }

    for (final (name, order) in [
      ('a lexical', const LexicalFocusOrder('a')),
      ('a numeric order of 0', const NumericFocusOrder(0)),
      ('a negative numeric order', const NumericFocusOrder(-5)),
    ]) {
      testWidgets('under $name host order Tab still reaches the close button '
          'first, then the controls of the child', (tester) async {
        await tester.pumpWidget(
          host(
            removable(onRemove: () {}, child: const _Player()),
            around: (video) => FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: FocusTraversalOrder(order: order, child: video),
            ),
          ),
        );
        final scope = FocusScope.of(tester.element(button()))..nextFocus();
        await tester.pump();
        expect(onCloseButton(), isTrue);

        scope.nextFocus();
        await tester.pump();
        expect(FocusManager.instance.primaryFocus?.debugLabel, 'Play');

        scope.nextFocus();
        await tester.pump();
        expect(FocusManager.instance.primaryFocus?.debugLabel, 'Pause');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('with no child its button node is a child of the image '
        'node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(removable(onRemove: () {})));

      final imageNode = find.semantics
          .byFlag(SemanticsFlag.isImage)
          .evaluate()
          .single;
      final buttonNode = find.semantics
          .byLabel('Remove video')
          .evaluate()
          .single;
      expect(_ancestorsOf(buttonNode), contains(imageNode));
      handle.dispose();
    });

    testWidgets('a plain child fills the box, with or without a remove '
        'action', (tester) async {
      const key = Key('plain');
      for (final onRemove in <VoidCallback?>[null, () {}]) {
        await tester.pumpWidget(
          host(
            StratumVideo(
              semanticLabel: _clip,
              onRemove: onRemove,
              child: const Center(key: key, child: SizedBox.shrink()),
            ),
          ),
        );

        expect(
          tester.getSize(find.byKey(key)),
          tester.getSize(find.byType(StratumVideo)),
        );
      }
    });

    testWidgets('with a child its button node is a child of the group node, '
        'beside the controls of the child', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(removable(onRemove: () {}, child: const _Player())),
      );

      final group = find.semantics.byLabel('Video, $_clip').evaluate().single;
      expect(_labelsBelow(group), containsAll(['Remove video', 'Play']));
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
                child: StratumVideo(
                  semanticLabel: _clip,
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

    /// A removable Video wide enough that a cell of the reading is under 6 px.
    Widget wide({
      ImageProvider? poster,
      String? thumbHash,
      Widget? child,
      StratumIconButtonCustomStyle? closeButton,
    }) => SizedBox(
      width: 360,
      child: StratumVideo(
        semanticLabel: _clip,
        poster: poster,
        thumbHash: thumbHash,
        onRemove: () {},
        customStyle: StratumMediaStyle(closeButton: closeButton),
        child: child,
      ),
    );

    testWidgets(
      'over a bright poster the close button takes the faint look, over a '
      'dark one the strong look',
      (tester) async {
        for (final (color, tone) in [
          (_white, MediaTone.faint),
          (_black, MediaTone.strong),
        ]) {
          final poster = await coloredPicture(tester, color);
          await tester.pumpWidget(
            themedHost(wide(poster: poster), theme: light),
          );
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

    testWidgets('a poster that arrives leaves the close button in the strong '
        'look until it has faded in', (tester) async {
      final bright = await coloredPicture(tester, _white);
      final poster = PendingPicture();
      await tester.pumpWidget(themedHost(wide(poster: poster), theme: light));
      await settleCloseButton(tester);
      expectCloseButtonTone(tester, MediaTone.strong, light);

      poster.arrive(bright.image.clone());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expectCloseButtonTone(tester, MediaTone.strong, light);

      await tester.pump(const Duration(seconds: 1));
      await settleCloseButton(tester);
      expectCloseButtonTone(tester, MediaTone.faint, light);
    });

    testWidgets('while the poster loads, and once it fails, the close button '
        'is in the strong look', (tester) async {
      final hash = await brightHash(tester);
      for (final (state, video) in [
        ('loading', wide(poster: PendingPicture())),
        (
          'loading with a preview',
          wide(poster: PendingPicture(), thumbHash: hash),
        ),
        ('failed', wide(poster: const BrokenPicture())),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(themedHost(video, theme: light));
        expectCloseButtonTone(tester, MediaTone.strong, light);

        await settleCloseButton(tester);
        printOnFailure(state);
        expectCloseButtonTone(tester, MediaTone.strong, light);
      }
    });

    testWidgets('with no poster the close button keeps the on-color X on the '
        'shaded fill', (tester) async {
      for (final video in [wide(), inBrightGround(wide())]) {
        await tester.pumpWidget(themedHost(video, theme: light));
        await settleCloseButton(tester);

        expectCloseButtonOffPicture(tester, light);
      }
    });

    testWidgets('with a child on top the close button is in the strong look, '
        'poster or none', (tester) async {
      const child = ColoredBox(color: _white, child: SizedBox.expand());
      final poster = await coloredPicture(tester, _white);
      for (final video in [
        wide(child: child),
        wide(child: child, poster: poster),
      ]) {
        await tester.pumpWidget(themedHost(video, theme: light));
        await settleCloseButton(tester);

        expectCloseButtonTone(tester, MediaTone.strong, light);
      }
    });

    testWidgets('a ghost button in the child keeps its own look', (
      tester,
    ) async {
      final child = Center(
        child: StratumIconButton(
          icon: PhosphorIconsRegular.play,
          semanticLabel: 'Play',
          style: StratumButtonStyle.ghost,
          onPressed: () {},
        ),
      );
      final glyph = find.byIcon(PhosphorIconsRegular.play);
      Color? glyphColor() => tester.widget<Icon>(glyph).color;
      Color? fill() => tester
          .widget<ContainerLayout>(
            find
                .ancestor(of: glyph, matching: find.byType(ContainerLayout))
                .first,
          )
          .style
          ?.backgroundColor;
      await tester.pumpWidget(themedHost(child, theme: light));
      final ownGlyph = glyphColor();
      final ownFill = fill();

      for (final video in [
        wide(child: child),
        inBrightGround(wide(child: child)),
      ]) {
        await tester.pumpWidget(themedHost(video, theme: light));
        await settleCloseButton(tester);

        expect(glyphColor(), ownGlyph);
        expect(fill(), ownFill);
      }
    });

    testWidgets(
      'a closeButton style wins over the look, field by field, and an '
      'opaque background takes none of it',
      (tester) async {
        const red = Color(0xFFFF0000);
        const seeThrough = Color(0x80FF0000);
        final poster = await coloredPicture(tester, _white);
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
              wide(poster: poster, closeButton: own),
              theme: light,
            ),
          );
          await settleCloseButton(tester);

          expectCloseButtonColors(tester, fill: fill, glyph: glyph);
        }
      },
    );
  });

  group('the semantics', () {
    testWidgets('with no child the screen reader reads one image node, the '
        'kind then the name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumVideo(semanticLabel: _clip, poster: BrokenPicture()),
        ),
      );
      await tester.pumpAndSettle();

      final nodes = find.semantics.byFlag(SemanticsFlag.isImage);
      expect(nodes, findsOne);
      expect(
        nodes.evaluate().single.getSemanticsData().label,
        'Video, $_clip\nVideo unavailable',
      );
      handle.dispose();
    });

    testWidgets('a shown or missing poster reads the kind then the name alone, '
        'and a failed one adds its visible label after', (tester) async {
      final handle = tester.ensureSemantics();
      final shown = ReadyPicture(await pictureOf(tester));
      for (final (poster, label, expected)
          in <(ImageProvider?, String?, String)>[
            (shown, 'Could not load', 'Video, $_clip'),
            (null, 'Could not load', 'Video, $_clip'),
            (
              const BrokenPicture(),
              'Could not load',
              'Video, $_clip\nCould not load',
            ),
            (const BrokenPicture(), null, 'Video, $_clip\nVideo unavailable'),
          ]) {
        await tester.pumpWidget(
          _host(
            StratumVideo(semanticLabel: _clip, poster: poster, label: label),
          ),
        );
        await tester.pumpAndSettle();

        final nodes = find.semantics.byFlag(SemanticsFlag.isImage);
        expect(nodes.evaluate().single.getSemanticsData().label, expected);
      }
      handle.dispose();
    });

    testWidgets('a poster that loads after a failed one reads the kind then '
        'the name alone', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumVideo(semanticLabel: _clip, poster: BrokenPicture()),
        ),
      );
      await tester.pumpAndSettle();
      final nodes = find.semantics.byFlag(SemanticsFlag.isImage);
      expect(
        nodes.evaluate().single.getSemanticsData().label,
        'Video, $_clip\nVideo unavailable',
      );

      await tester.pumpWidget(
        _host(
          StratumVideo(
            semanticLabel: _clip,
            poster: ReadyPicture(await pictureOf(tester)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(nodes.evaluate().single.getSemanticsData().label, 'Video, $_clip');
      handle.dispose();
    });

    for (final language in ['en', 'th']) {
      testWidgets('a failed poster reads the built-in $language label after '
          'the name', (tester) async {
        final handle = tester.ensureSemantics();
        final labels = builtInLabelsFor(Locale(language));
        await tester.pumpWidget(
          _host(
            const StratumVideo(semanticLabel: _clip, poster: BrokenPicture()),
            locale: Locale(language),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.semantics.byLabel(
            '${labels.videoKindLabel}, $_clip\n${labels.videoUnavailableLabel}',
          ),
          findsOne,
        );
        handle.dispose();
      });
    }

    testWidgets('with a child and a failed poster the one group reads the '
        'visible label after the name, and the controls follow', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumVideo(
            semanticLabel: _clip,
            poster: BrokenPicture(),
            child: _Player(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final group = find.semantics
          .byLabel('Video, $_clip\nVideo unavailable')
          .evaluate()
          .single;
      expect(_labelsBelow(group), ['Play', 'Pause']);
      handle.dispose();
    });

    testWidgets('with a child the screen reader reads one group, the kind '
        'then the name, then reaches the controls of the child in order', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const StratumVideo(semanticLabel: _clip, child: _Player())),
      );

      expect(find.semantics.byFlag(SemanticsFlag.isImage), findsNothing);
      final group = find.semantics.byLabel('Video, $_clip').evaluate().single;
      expect(_labelsBelow(group), ['Play', 'Pause']);
      handle.dispose();
    });

    testWidgets('Tab reaches the controls of the child in order', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumVideo(semanticLabel: _clip, child: _Player())),
      );
      final scope = FocusScope.of(tester.element(find.byType(_Player)))
        ..nextFocus();
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'Play');

      scope.nextFocus();
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'Pause');
    });

    for (final (locale, kind, withOverride) in [
      (const Locale('en'), 'Video', false),
      (const Locale('th'), 'วิดีโอ', false),
      (const Locale('en'), 'Clip', true),
      (const Locale('th'), 'Clip', true),
    ]) {
      testWidgets('the ${withOverride ? 'given' : 'built-in'} kind word '
          '"$kind" reads before the name under ${locale.languageCode}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumVideo(
              semanticLabel: _clip,
              kindLabel: withOverride ? 'Clip' : null,
            ),
            locale: locale,
          ),
        );

        expect(find.semantics.byLabel('$kind, $_clip'), findsOne);
        handle.dispose();
      });
    }
  });

  group('the layers', () {
    const player = Key('player');
    Finder layers() => find.descendant(
      of: _subject,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget.key == player ||
            widget is StratumSpinnerIndeterminate ||
            (widget is Image && widget.image is ThumbHashImage) ||
            (widget is Icon && widget.icon == PhosphorIconsFill.filmStrip),
      ),
    );

    List<String> order(WidgetTester tester) => [
      for (final element in layers().evaluate())
        switch (element.widget) {
          final Icon _ => 'poster',
          final Image _ => 'poster',
          final StratumSpinnerIndeterminate _ => 'spinner',
          _ => 'child',
        },
    ];

    testWidgets('a loading video over a failed poster paints the poster, the '
        'child, then the spinner', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumVideo(
            semanticLabel: _clip,
            poster: BrokenPicture(),
            loading: true,
            child: SizedBox(key: player),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(order(tester), ['poster', 'child', 'spinner']);
    });

    testWidgets('a loading poster paints its preview, then the child, with '
        'no spinner', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumVideo(
            semanticLabel: _clip,
            poster: PendingPicture(),
            thumbHash: _sampleHash,
            loadingLook: StratumMediaLoadingLook.spinner,
            child: const SizedBox(key: player),
          ),
        ),
      );

      expect(order(tester), ['poster', 'child']);
      expect(_spinner, findsNothing);
    });

    testWidgets('a loading video with no poster paints the child, then the '
        'spinner', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumVideo(
            semanticLabel: _clip,
            loading: true,
            child: SizedBox(key: player),
          ),
        ),
      );

      expect(order(tester), ['child', 'spinner']);
    });

    testWidgets('a poster arriving drops the spinner over the child', (
      tester,
    ) async {
      final poster = PendingPicture();
      await tester.pumpWidget(
        _host(
          StratumVideo(
            semanticLabel: _clip,
            poster: poster,
            child: const SizedBox(key: player),
          ),
        ),
      );
      expect(_spinner, findsOneWidget);

      poster.arrive(await pictureOf(tester));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 266));

      expect(_spinner, findsNothing);
      expect(find.byKey(player), findsOneWidget);
    });

    testWidgets('a failed poster with a child and no loading paints the '
        'poster, then the child, with no spinner', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumVideo(
            semanticLabel: _clip,
            poster: BrokenPicture(),
            child: SizedBox(key: player),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(order(tester), ['poster', 'child']);
      expect(_spinner, findsNothing);
    });

    testWidgets('the skeleton look with a child paints one shimmer, then the '
        'child, with no spinner', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumVideo(
            semanticLabel: _clip,
            poster: PendingPicture(),
            loadingLook: StratumMediaLoadingLook.skeleton,
            loading: true,
            child: const SizedBox(key: player),
          ),
        ),
      );

      expect(find.byType(SkeletonShape), findsOneWidget);
      expect(order(tester), ['child']);
      expect(_spinner, findsNothing);
    });

    testWidgets('a loading video with a preview and no poster paints the '
        'preview, then the child, with no spinner', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumVideo(
            semanticLabel: _clip,
            thumbHash: _sampleHash,
            loading: true,
            child: SizedBox(key: player),
          ),
        ),
      );

      expect(order(tester), ['poster', 'child']);
      expect(_spinner, findsNothing);
    });

    testWidgets('a tap at the center reaches the child while the poster '
        'loads', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          StratumVideo(
            semanticLabel: _clip,
            poster: PendingPicture(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      expect(_spinner, findsOneWidget);
      await tester.tapAt(tester.getCenter(_subject));

      expect(taps, 1);
    });

    testWidgets('a shown poster blurred by loading keeps the child sharp', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumVideo(
            semanticLabel: _clip,
            poster: ReadyPicture(await pictureOf(tester)),
            loading: true,
            child: const SizedBox(key: player),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(ImageFiltered),
          matching: find.byKey(player),
        ),
        findsNothing,
      );
      expect(_spinner, findsNothing);
    });
  });

  test('an empty label asserts in debug builds', () {
    expect(
      () => StratumVideo(semanticLabel: _clip, label: ''),
      throwsAssertionNaming('StratumVideo.label'),
    );
  });

  testWidgets('the frame gets every prop the video passes', (tester) async {
    const child = SizedBox(key: Key('player'));
    final poster = PendingPicture();
    await tester.pumpWidget(
      _host(
        StratumVideo(
          semanticLabel: _clip,
          poster: poster,
          thumbHash: 'abc',
          ratio: StratumMediaRatio.golden,
          portrait: true,
          loadingLook: StratumMediaLoadingLook.skeleton,
          loading: true,
          customStyle: const StratumMediaStyle(gap: 2),
          themeMode: ThemeMode.dark,
          child: child,
        ),
      ),
    );

    final frame = tester.widget<MediaFrame>(find.byType(MediaFrame));
    expect(frame.picture, poster);
    expect(frame.thumbHash, 'abc');
    expect(frame.ratio, StratumMediaRatio.golden);
    expect(frame.portrait, isTrue);
    expect(frame.loadingLook, StratumMediaLoadingLook.skeleton);
    expect(frame.loading, isTrue);
    expect(frame.child, child);
    expect(frame.customStyle, const StratumMediaStyle(gap: 2));
    expect(frame.themeMode, ThemeMode.dark);
    expect(frame.emptyLook, isNotNull);
    expect(frame.failedLook, isNotNull);
  });

  group('metrics', () {
    final tuned = StratumMediaMetrics.of(WidgetSize.medium)
        .copyWith(iconSize: 20, closeInset: 16);
    final tall = StratumSpinnerMetrics.of(WidgetSize.medium).copyWith(side: 24);

    StratumVideo video({
      ImageProvider? poster,
      VoidCallback? onRemove,
      StratumMediaMetrics? metrics,
      StratumSpinnerMetrics? spinnerMetrics,
      StratumMediaStyle? customStyle,
    }) => StratumVideo(
      semanticLabel: _clip,
      poster: poster,
      onRemove: onRemove,
      metrics: metrics,
      spinnerMetrics: spinnerMetrics,
      customStyle: customStyle,
    );

    testWidgets('the metrics close inset is drawn, while a sibling with none '
        'keeps the constant, and a custom style inset wins', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      Future<double> insetOf(
        StratumMediaMetrics? metrics, [
        StratumMediaStyle? style,
      ]) async {
        await tester.pumpWidget(
          _host(video(onRemove: () {}, metrics: metrics, customStyle: style)),
        );
        return tester.getRect(_subject).right -
            tester.getRect(find.byType(MediaCloseButton)).right;
      }

      expect(await insetOf(tuned), 16);
      expect(await insetOf(null), 8);
      expect(await insetOf(tuned, const StratumMediaStyle(closeInset: 3)), 3);
    });

    testWidgets('the metrics icon size is drawn in the placeholder look, '
        'while a sibling with none keeps the constant', (tester) async {
      await tester.pumpWidget(_host(video(metrics: tuned)));
      expect(tester.getSize(_icon), const Size(20, 20));

      await tester.pumpWidget(_host(video()));
      expect(tester.getSize(_icon), const Size(32, 32));
    });

    testWidgets('spinnerMetrics reaches the loading spinner, while a sibling '
        'with none keeps the step', (tester) async {
      final arc = find.byType(CircularProgressIndicator);
      await tester.pumpWidget(
        _host(video(poster: PendingPicture(), spinnerMetrics: tall)),
      );
      expect(tester.getSize(arc), const Size(24, 24));

      await tester.pumpWidget(_host(video(poster: PendingPicture())));
      expect(tester.getSize(arc), const Size(48, 48));
    });
  });
}

/// A stub player: two focusable buttons, play then pause.
class _Player extends StatefulWidget {
  const new();

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  final _play = FocusNode(debugLabel: 'Play');
  final _pause = FocusNode(debugLabel: 'Pause');

  @override
  void dispose() {
    _play.dispose();
    _pause.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Row(children: [_button('Play', _play), _button('Pause', _pause)]);

  Widget _button(String label, FocusNode node) => Semantics(
    button: true,
    label: label,
    focusable: true,
    onTap: () {},
    child: Focus(focusNode: node, child: const SizedBox(width: 40, height: 40)),
  );
}

/// The ancestors of [node], nearest first.
List<SemanticsNode> _ancestorsOf(SemanticsNode node) => [
  for (var up = node.parent; up != null; up = up.parent) up,
];

/// The non-empty labels of the nodes under [node], in reading order.
List<String> _labelsBelow(SemanticsNode node) => [
  for (final child in node.debugListChildrenInOrder(
    DebugSemanticsDumpOrder.traversalOrder,
  )) ...[if (child.label.isNotEmpty) child.label, ..._labelsBelow(child)],
];
