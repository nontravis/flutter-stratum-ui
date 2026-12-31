import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, SystemMouseCursors;
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart'
    show ModalShapeSurface;
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_action.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/guarded_picture_fixtures.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'fake_open_with_action.dart';
import 'load_reports.dart';

const Size _tablet = Size(800, 1000);
const String _prompt = 'Delete this item?';
const String _failedText = 'Delete failed. Try again.';
final GlobalKey _openerKey = GlobalKey();

final Finder _checkIcon = find.byIcon(PhosphorIconsFill.checkCircle);
final Finder _errorIcon = find.byIcon(PhosphorIconsFill.warning);

void main() {
  late List<MediaViewerItem> deleted;
  late List<MediaViewerItem> shown;
  late FutureOr<bool> Function(MediaViewerItem item) outcome;

  /// Opens the viewer on [count] items titled `one`, `two`, and so on, at
  /// [initialIndex], with a Delete action built from [confirm], [label], and
  /// [promptLabel].
  Future<MediaViewerState> open(
    WidgetTester tester, {
    int count = 3,
    int initialIndex = 1,
    bool confirm = true,
    String? label,
    String? promptLabel,
    bool reduceMotion = false,
    double textScale = 1,
    bool hasHost = true,
    bool isPopBlocked = false,
    Size window = _tablet,
    ThemeMode mode = ThemeMode.light,
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
    List<MediaViewerAction> otherActions = const [],
    String Function(int position, int count, MediaViewerItem item)?
    positionLabelBuilder,
    bool settles = true,
    List<MediaViewerItem>? items,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late ReadyPicture picture;
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    shown =
        items ??
        [
          for (var i = 0; i < count; i++)
            MediaViewerItem.image(picture, title: _titles[i]),
        ];
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: const [Locale('en'), Locale('th')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduceMotion,
            textScaler: TextScaler.linear(textScale),
          ),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            highContrast: highContrast,
            child: hasHost ? StratumToastHost(child: child!) : child!,
          ),
        ),
        home: SizedBox(key: _openerKey),
      ),
    );
    final actions = [
      MediaViewerAction.ready(
        MediaViewerDeleteAction(
          confirm: confirm,
          label: label,
          promptLabel: promptLabel,
          onDelete: (item) async {
            deleted.add(item);
            return outcome(item);
          },
        ),
      ),
      ...otherActions,
    ];
    final opener = tester.element(find.byKey(_openerKey));
    unawaited(
      isPopBlocked
          ? Navigator.of(opener).push(
              PageRouteBuilder<void>(
                pageBuilder: (_, _, _) => PopScope(
                  canPop: false,
                  child: MediaViewer(
                    items: shown,
                    initialIndex: initialIndex,
                    actions: actions,
                  ),
                ),
              ),
            )
          : showMediaViewer(
              opener,
              items: shown,
              initialIndex: initialIndex,
              actions: actions,
              positionLabelBuilder: positionLabelBuilder,
            ),
    );
    if (settles) {
      await tester.pumpAndSettle();
    } else {
      // The spinner of a picture on its way never settles.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    return tester.state<MediaViewerState>(find.byType(MediaViewer));
  }

  setUp(() {
    deleted = [];
    outcome = (_) => true;
  });

  Finder barDelete([String label = 'Delete']) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  Finder dialogButton(String label) =>
      find.widgetWithText(StratumButton, label);

  /// Whether the focused node sits inside [owner].
  bool hasFocusIn(Finder owner) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;
    return find
        .ancestor(
          of: find.byElementPredicate((element) => element == focused),
          matching: owner,
        )
        .evaluate()
        .isNotEmpty;
  }

  /// Presses the bar's Delete and lets the confirm open; the bar button's
  /// busy spinner runs under it, so the frames are counted, not settled.
  Future<void> pressBarDelete(
    WidgetTester tester, [
    String label = 'Delete',
  ]) async {
    await tester.tap(barDelete(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  /// Tabs to the bar's Delete and opens the confirm with Enter, as a keyboard
  /// user does.
  Future<void> openByKeyboard(WidgetTester tester) async {
    for (var i = 0; i < 20 && !hasFocusIn(barDelete()); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(hasFocusIn(barDelete()), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  /// Lets a Toast's close timer run out, so no timer outlives the test.
  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 12));
    await tester.pumpAndSettle();
  }

  group('confirm before deleting', () {
    testWidgets('confirm on opens a modal with focus on Cancel', (
      tester,
    ) async {
      await open(tester);
      await pressBarDelete(tester);

      expect(find.text(_prompt), findsOneWidget);
      expect(dialogButton('Delete'), findsOneWidget);
      expect(dialogButton('Cancel'), findsOneWidget);
      expect(hasFocusIn(dialogButton('Cancel')), isTrue);
      expect(deleted, isEmpty);
    });

    testWidgets('Enter presses the focused confirm button', (tester) async {
      final viewer = await open(tester);
      await pressBarDelete(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text(_prompt), findsNothing);
      expect(deleted, isEmpty);
      expect(viewer.index, 1);
      expect(find.text('2 of 3'), findsOneWidget);

      await pressBarDelete(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(hasFocusIn(dialogButton('Delete')), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(deleted, [shown[1]]);
      expect(find.text('2 of 2'), findsOneWidget);
    });

    for (final (name, close) in <(String, Future<void> Function(WidgetTester))>[
      ('Esc', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
      ('Cancel', (tester) => tester.tap(dialogButton('Cancel'))),
    ]) {
      testWidgets('Esc or Cancel keeps the item and returns focus to Delete '
          '($name)', (tester) async {
        final viewer = await open(tester);
        await openByKeyboard(tester);
        expect(find.text(_prompt), findsOneWidget);

        await close(tester);
        await tester.pumpAndSettle();

        expect(find.text(_prompt), findsNothing);
        expect(deleted, isEmpty);
        expect(viewer.index, 1);
        expect(find.text('2 of 3'), findsOneWidget);
        expect(find.byType(MediaViewer), findsOneWidget);
        expect(hasFocusIn(barDelete()), isTrue);
      });
    }

    testWidgets('reduced motion fades the confirm', (tester) async {
      await open(tester, reduceMotion: true);
      await tester.tap(barDelete());
      await tester.pump();
      await tester.pump();

      final fades = tester
          .widgetList<FadeTransition>(
            find.ancestor(
              of: find.byType(ModalLayout),
              matching: find.byType(FadeTransition),
            ),
          )
          .map((fade) => fade.opacity.value);
      expect(fades.any((opacity) => opacity < 1), isTrue);
      await tester.pumpAndSettle();
      expect(find.text(_prompt), findsOneWidget);
    });

    testWidgets('long prompt text wraps and scrolls at a high text scale', (
      tester,
    ) async {
      final long = List.filled(12, 'Delete this photo for good?').join(' ');
      await open(tester, promptLabel: long, textScale: 3);
      await pressBarDelete(tester);

      expect(tester.takeException(), isNull);
      final text = find.text(long);
      expect(tester.getSize(text).width, lessThan(_tablet.width));
      expect(tester.getSize(text).height, greaterThan(_tablet.height));
      expect(dialogButton('Delete').hitTestable(), findsNothing);

      await tester.drag(
        find
            .descendant(
              of: find.byType(ModalLayout),
              matching: find.byType(Scrollable),
            )
            .first,
        const Offset(0, -5000),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(dialogButton('Cancel').hitTestable(), findsOneWidget);
      expect(dialogButton('Delete').hitTestable(), findsOneWidget);
    });

    for (final width in [320.0, 390.0, 800.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('the prompt keeps a gap to all four edges of its modal in '
            'a $width px window at ${scale}x text', (tester) async {
          await open(tester, window: Size(width, 900), textScale: scale);
          await tester.tap(barDelete());
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));

          final gap = StratumTheme.of(tester.element(find.text(_prompt)))
              .space
              .lg;
          final surface = tester.getRect(
            find
                .descendant(
                  of: find.byType(ModalLayout),
                  matching: find.byType(ModalShapeSurface),
                )
                .first,
          );
          final prompt = tester.getRect(find.text(_prompt));
          final buttons = tester
              .getRect(find.byType(WrapLayout))
              .expandToInclude(tester.getRect(dialogButton('Delete')));
          expect(prompt.left - surface.left, closeTo(gap, 0.5));
          expect(prompt.top - surface.top, closeTo(gap, 0.5));
          expect(surface.right - buttons.right, closeTo(gap, 0.5));
          expect(surface.bottom - buttons.bottom, closeTo(gap, 0.5));
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('confirm off runs onDelete at once', (tester) async {
      await open(tester, confirm: false);
      await tester.tap(barDelete());
      await tester.pumpAndSettle();

      expect(find.text(_prompt), findsNothing);
      expect(deleted, [shown[1]]);
    });
  });

  group('accessibility gate of the delete prompt', () {
    /// The prompt's words but the Delete label, whose light theme colors are
    /// the destructive button's own look, under the ratio by design.
    final ownWords = CustomMinimumContrastGuideline(
      finder: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            (widget.data == _prompt || widget.data == 'Cancel'),
      ),
    );

    testWidgets('contrast and labels: the prompt text and its buttons pass', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      await pressBarDelete(tester);

      await expectLater(tester, meetsGuideline(ownWords));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast in every theme: the prompt text and its buttons pass '
        'in every bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final contrast in [
          StratumHighContrastMode.off,
          StratumHighContrastMode.on,
        ]) {
          await tester.pumpWidget(const SizedBox());
          await open(tester, mode: mode, highContrast: contrast);
          await pressBarDelete(tester);

          expect(find.text(_prompt), findsOneWidget);
          await expectLater(
            tester,
            meetsGuideline(
              mode == ThemeMode.light ? ownWords : textContrastGuideline,
            ),
            reason: '$mode $contrast',
          );
        }
      }
      handle.dispose();
    });

    testWidgets(
      'target size: the prompt buttons meet the platform size',
      (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester);
        await pressBarDelete(tester);

        await expectLater(
          tester,
          meetsGuideline(switch (defaultTargetPlatform) {
            TargetPlatform.android => androidTapTargetGuideline,
            TargetPlatform.iOS => iOSTapTargetGuideline,
            _ => const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          }),
        );
        handle.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );

    testWidgets(
      'mouse cursor: the prompt buttons show the cursor of a tap surface and '
      'the prompt text shows the arrow',
      (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        await open(tester);
        await pressBarDelete(tester);

        for (final label in ['Cancel', 'Delete']) {
          expect(
            await cursorAt(tester, tester.getCenter(dialogButton(label))),
            plain,
            reason: label,
          );
        }
        expect(
          await cursorAt(tester, tester.getCenter(find.text(_prompt))),
          SystemMouseCursors.basic,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  group('remove the item after a delete', () {
    testWidgets('a true result removes the item and shows the next', (
      tester,
    ) async {
      final viewer = await open(tester);
      await pressBarDelete(tester);
      await tester.tap(dialogButton('Delete'));
      await tester.pumpAndSettle();

      expect(deleted, [shown[1]]);
      expect(viewer.index, 1);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('three'), findsWidgets);
      expect(find.text('two'), findsNothing);
      expect(shown, hasLength(3));
    });

    testWidgets('removing the last item shows the previous', (tester) async {
      final viewer = await open(tester, initialIndex: 2);
      await pressBarDelete(tester);
      await tester.tap(dialogButton('Delete'));
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('two'), findsWidgets);
      expect(find.text('three'), findsNothing);
    });

    testWidgets('removing the only item closes the viewer', (tester) async {
      await open(tester, count: 1, initialIndex: 0);
      await pressBarDelete(tester);
      await tester.tap(dialogButton('Delete'));
      await tester.pumpAndSettle();

      expect(deleted, [shown[0]]);
      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('with no Toast host a delete still removes the item, and the '
        'missing host is reported', (tester) async {
      final viewer = await open(tester, confirm: false, hasHost: false);
      await tester.tap(barDelete());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isAssertionError);
      expect(deleted, [shown[1]]);
      expect(viewer.index, 1);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('two'), findsNothing);
    });

    testWidgets('a success shows no Toast', (tester) async {
      await open(tester);
      await pressBarDelete(tester);
      await tester.tap(dialogButton('Delete'));
      await tester.pumpAndSettle();

      expect(_checkIcon, findsNothing);
      expect(_errorIcon, findsNothing);
      expect(find.text(_failedText), findsNothing);
    });

    testWidgets('a delete that ends after the viewer paged on removes the '
        'item it started on and keeps the item in view', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      final viewer = await open(tester, confirm: false);
      await tester.tap(barDelete());
      await tester.pump();

      viewer.showItem(2);
      await tester.pump(const Duration(milliseconds: 600));
      expect(viewer.index, 2);
      done.complete(true);
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('three'), findsWidgets);
      expect(find.text('two'), findsNothing);
    });

    testWidgets('a delete of a later item that ends after the viewer paged '
        'back keeps the item in view and the counter right', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      final viewer = await open(tester, initialIndex: 2, confirm: false);
      await tester.tap(barDelete());
      await tester.pump();

      viewer.showItem(1);
      await tester.pump(const Duration(milliseconds: 600));
      done.complete(true);
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('two'), findsWidgets);
      expect(find.text('three'), findsNothing);
    });

    testWidgets('a delete that ends after the viewer paged away leaves the '
        'page in view mounted', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      final viewer = await open(tester, initialIndex: 2, confirm: false);
      await tester.tap(barDelete());
      await tester.pump();
      viewer.showItem(1);
      await tester.pump(const Duration(milliseconds: 600));
      Element pageInView() => tester.element(
        find.descendant(
          of: find.byKey(const ValueKey(1)),
          matching: find.byType(MediaViewerPage),
        ),
      );
      final before = pageInView();

      done.complete(true);
      await tester.pumpAndSettle();

      expect(pageInView(), same(before));
    });

    testWidgets('a delete of an earlier item leaves the page in view mounted '
        'and zoomed', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      final viewer = await open(tester, initialIndex: 0, confirm: false);
      await tester.tap(barDelete());
      await tester.pump();
      viewer.showItem(2);
      await tester.pump(const Duration(milliseconds: 600));
      viewer.zoom.zoomIn();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final scale = viewer.zoom.scale;
      expect(scale, greaterThan(1));
      Element pageInView() => tester.element(
        find.byWidgetPredicate(
          (widget) =>
              widget is MediaViewerPage && identical(widget.item, shown[2]),
        ),
      );
      final before = pageInView();

      done.complete(true);
      await tester.pumpAndSettle();

      expect(viewer.index, 1);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(pageInView(), same(before));
      expect(viewer.zoom.scale, scale);
    });

    testWidgets('a delete of an earlier item keeps the scroll place and the '
        'selection of the text in view', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      final text = [for (var i = 0; i < 400; i++) 'line $i'].join('\n');
      final viewer = await open(
        tester,
        initialIndex: 0,
        confirm: false,
        items: [
          MediaViewerItem.file(
            MediaViewerFile.bytes(Uint8List(1), name: 'note.bin'),
          ),
          MediaViewerItem.file(
            MediaViewerFile.bytes(utf8.encode(text), name: 'log.txt'),
          ),
        ],
      );
      await tester.tap(barDelete());
      await tester.pump();
      viewer.showItem(1);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      viewer.zoom.scrollBy(700);
      await tester.pump();
      expect(viewer.zoom.scroller!.offset, 700);
      final region = find.byType(SelectableRegion);
      final selection = tester.state<SelectableRegionState>(region)
        ..selectAll();
      await tester.pump();

      done.complete(true);
      await tester.pumpAndSettle();

      expect(viewer.index, 0);
      expect(viewer.zoom.scroller!.offset, 700);
      expect(tester.state<SelectableRegionState>(region), same(selection));
    });

    testWidgets('a delete that ends while a page settles lands on a valid '
        'neighbor', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      final viewer = await open(tester, confirm: false);
      await tester.tap(barDelete());
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 40));
      done.complete(true);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(viewer.index, inInclusiveRange(0, 1));
      expect(find.text('${viewer.index + 1} of 2'), findsOneWidget);
    });

    testWidgets('a delete that ends while the strip scrubs lands on a valid '
        'neighbor', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      final viewer = await open(
        tester,
        count: 20,
        initialIndex: 8,
        confirm: false,
      );
      await tester.tap(barDelete());
      await tester.pump();

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)),
      );
      await gesture.moveBy(const Offset(-kTouchSlop - 2, 0));
      for (var i = 0; i < 4; i++) {
        await gesture.moveBy(const Offset(-8, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      done.complete(true);
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await gesture.moveBy(const Offset(-8, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(viewer.index, inInclusiveRange(0, 18));
      expect(find.text('${viewer.index + 1} of 19'), findsOneWidget);
    });
  });

  group('tell a screen reader what is in view after a delete', () {
    /// Stands in for a platform that takes an announcement, as iOS does.
    void useAnnouncements(WidgetTester tester) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }

    for (final confirm in [true, false]) {
      testWidgets('screen reader: on Android a live region says the position '
          '${confirm ? 'after the prompt' : 'with no prompt'}, and nothing is '
          'announced', (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester, confirm: confirm);
        tester.takeAnnouncements();
        final live = find.semantics.byPredicate(
          (node) => node.getSemanticsData().flagsCollection.isLiveRegion,
        );

        await tester.tap(barDelete());
        if (confirm) {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
          await tester.tap(dialogButton('Delete'));
        }
        final spoken = <String>{};
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          spoken.addAll(live.evaluate().map((node) => node.label));
        }

        expect(spoken, {'2 of 2'});
        expect(live.evaluate(), isEmpty);
        expect(tester.takeAnnouncements(), isEmpty);
        handle.dispose();
      }, variant: TargetPlatformVariant.only(TargetPlatform.android));
    }

    testWidgets('screen reader: a delete announces the position of the item '
        'now in view', (tester) async {
      useAnnouncements(tester);
      await open(tester, confirm: false);
      tester.takeAnnouncements();

      await tester.tap(barDelete());
      await tester.pumpAndSettle();

      expect(
        [for (final said in tester.takeAnnouncements()) said.message],
        ['2 of 2'],
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets("screen reader: the announcement reads the app's own position "
        'words', (tester) async {
      useAnnouncements(tester);
      await open(
        tester,
        confirm: false,
        positionLabelBuilder: (position, count, item) =>
            '${item.title}, $position/$count',
      );
      tester.takeAnnouncements();

      await tester.tap(barDelete());
      await tester.pumpAndSettle();

      expect(tester.takeAnnouncements().single.message, 'three, 2/2');
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('screen reader: a delete that closes the viewer announces '
        'nothing', (tester) async {
      useAnnouncements(tester);
      await open(tester, count: 1, initialIndex: 0, confirm: false);
      tester.takeAnnouncements();

      await tester.tap(barDelete());
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
      expect(tester.takeAnnouncements(), isEmpty);
    });
  });

  group('end the viewer when its last item goes', () {
    Finder pageOf(MediaViewerItem item) => find.byWidgetPredicate(
      (widget) => widget is MediaViewerPage && identical(widget.item, item),
    );

    testWidgets('a last delete that ends under another route hides the item '
        'at once, and the viewer closes as that route leaves', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      await open(tester, count: 1, initialIndex: 0, confirm: false);
      await tester.tap(barDelete());
      await tester.pump();
      final navigator = Navigator.of(tester.element(find.byKey(_openerKey)))
        ..push(
          PageRouteBuilder<void>(
            opaque: false,
            pageBuilder: (_, _, _) => const Center(child: Text('on top')),
          ),
        );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      done.complete(true);
      await tester.pumpAndSettle();
      expect(find.text('on top'), findsOneWidget);
      expect(pageOf(shown[0]), findsNothing);
      expect(find.text('one'), findsNothing);
      expect(barDelete(), findsNothing);

      navigator.pop();
      await tester.pump();
      expect(pageOf(shown[0]), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsNothing);
      expect(find.byKey(_openerKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a viewer a PopScope keeps open shows its back arrow after '
        'the last delete, though a tap had hidden the chrome', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      await open(
        tester,
        count: 1,
        initialIndex: 0,
        confirm: false,
        isPopBlocked: true,
      );
      await tester.tap(barDelete());
      await tester.pump();
      await tester.tapAt(_tablet.center(Offset.zero));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(StratumBackButton).hitTestable(), findsNothing);

      done.complete(true);
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(find.byType(StratumBackButton).hitTestable(), findsOneWidget);
    });

    testWidgets('a last delete with the More menu open closes the menu and the '
        'viewer', (tester) async {
      final done = Completer<bool>();
      outcome = (_) => done.future;
      await open(tester, count: 1, initialIndex: 0, confirm: false);
      tester.view.physicalSize = const Size(390, 844);
      await tester.pump();
      await tester.tap(barDelete());
      await tester.pump();
      await tester.tap(barDelete('More'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Zoom in'), findsOneWidget);

      done.complete(true);
      await tester.pumpAndSettle();

      expect(find.text('Zoom in'), findsNothing);
      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('a PopScope that keeps the viewer open after its last delete '
        'leaves an empty stage with only the back arrow', (tester) async {
      await open(
        tester,
        count: 1,
        initialIndex: 0,
        confirm: false,
        isPopBlocked: true,
      );
      await tester.tap(barDelete());
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(pageOf(shown[0]), findsNothing);
      expect(find.text('one'), findsNothing);
      expect(find.byType(StratumIconButton).hitTestable(), findsNothing);
      expect(find.byType(StratumBackButton).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'a Retry left on screen runs nothing on an item deleted since',
      (tester) async {
        final share = FakeOpenWithAction(
          outcome: MediaViewerActionOutcome.failed(StateError('denied')),
        );
        await open(
          tester,
          confirm: false,
          otherActions: [MediaViewerAction.ready(share)],
          items: [
            for (final name in ['one.bin', 'two.bin', 'three.bin'])
              MediaViewerItem.file(
                MediaViewerFile.bytes(Uint8List(1), name: name),
              ),
          ],
        );
        await tester.tap(barDelete('Open with'));
        await tester.pumpAndSettle();
        expect(share.runs, hasLength(1));

        await tester.tap(barDelete());
        await tester.pumpAndSettle();
        expect(deleted, [shown[1]]);
        await tester.tap(dialogButton('Retry'));
        await tester.pumpAndSettle();

        expect(share.runs, hasLength(1));
        await finish(tester);
      },
    );
  });

  group('keep the files beside the item in view after a delete', () {
    /// Bytes that load and then show the card, not being UTF-8.
    Uint8List notText() => Uint8List(40 << 20)..[0] = 0xFF;

    /// A 40 MiB file whose loader counts its runs in [calls] and, with
    /// [gate], waits for it.
    MediaViewerItem big(List<int> calls, [Completer<Uint8List>? gate]) =>
        MediaViewerItem.file(
          MediaViewerFile.load((_) {
            calls.add(calls.length);
            return gate?.future ?? Future.syncValue(notText());
          }, name: 'slide.txt'),
        );

    MediaViewerItem small() => MediaViewerItem.file(
      MediaViewerFile.bytes(Uint8List(1), name: 'note.bin'),
    );

    /// Shows the item at [index] without waiting on a spinner or a busy
    /// button that never stops.
    Future<void> show(
      WidgetTester tester,
      MediaViewerState state,
      int index,
    ) async {
      state.showItem(index);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Finder pageSpinner() => find.descendant(
      of: find.byType(MediaViewerPage),
      matching: find.byType(StratumSpinner),
    );

    testWidgets('a delete that ends after the viewer paged on keeps the '
        'neighbor after the item in view', (tester) async {
      final gate = Completer<bool>();
      outcome = (_) => gate.future;
      final calls = <int>[];
      final state = await open(
        tester,
        initialIndex: 0,
        confirm: false,
        items: [small(), small(), big(calls), big(calls)],
      );
      await tester.tap(barDelete());
      await tester.pump();
      await show(tester, state, 3);
      await show(tester, state, 2);
      expect(calls, hasLength(2));

      gate.complete(true);
      await tester.pumpAndSettle();
      await show(tester, state, 2);

      expect(state.index, 2);
      expect(calls, hasLength(2));
      expect(pageSpinner(), findsNothing);
    });

    testWidgets('a delete of the item in view keeps the file that becomes its '
        'neighbor', (tester) async {
      final gate = Completer<Uint8List>();
      final slow = <int>[];
      final kept = <int>[];
      final state = await open(
        tester,
        initialIndex: 0,
        confirm: false,
        items: [small(), big(slow, gate), big(kept)],
      );
      await show(tester, state, 1);
      await show(tester, state, 2);
      await show(tester, state, 0);
      await tester.tap(barDelete());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      gate.complete(notText());
      await tester.pumpAndSettle();
      await show(tester, state, 1);

      expect(kept, hasLength(1));
      expect(pageSpinner(), findsNothing);
    });
  });

  group('keep the picture of a removed page until it unmounts', () {
    testWidgets('a removed animated file is let go only after its page is '
        'gone', (tester) async {
      final gate = Completer<bool>();
      outcome = (_) => gate.future;
      final item = MediaViewerItem.file(
        MediaViewerFile.load(
          (_) async => animatedGif(40, 30, loops: true),
          name: 'photo.gif',
          mimeType: 'image/gif',
        ),
      );
      final state = await open(
        tester,
        initialIndex: 0,
        confirm: false,
        settles: false,
        items: [
          item,
          MediaViewerItem.file(
            MediaViewerFile.bytes(Uint8List(1), name: 'note.bin'),
          ),
        ],
      );
      Future<void> settle() async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      await settle();
      final files = tester
          .widget<MediaViewerFilePage>(find.byType(MediaViewerFilePage))
          .files;
      final file = files.stateOf(item);
      for (var i = 0; i < 50 && file.value is! MediaViewerFileReady; i++) {
        await settle();
      }
      final held = (file.value as MediaViewerFileReady).held;
      // The strip opens a codec of its own until its thumbnail is made.
      for (var i = 0; i < 50 && held.liveCodecs != 1; i++) {
        await settle();
      }
      expect(held.liveCodecs, 1);
      await tester.tap(barDelete());
      await tester.pump();

      gate.complete(true);
      await tester.idle();

      expect(state.index, 0);
      expect(held.bytes, isNotNull);
      expect(held.liveCodecs, 1);
      await settle();
      expect(tester.takeException(), isNull);
      expect(held.bytes, isNull);
      expect(held.liveCodecs, 0);
    });
  });

  group('keep focus on the page after a delete', () {
    testFailedLoads('keyboard and focus: a delete that ends with focus on the '
        "card's button leaves Tab on the next page's button", (tester) async {
      final ended = Completer<bool>();
      outcome = (_) => ended.future;
      await open(
        tester,
        confirm: false,
        items: [
          for (final name in ['one.txt', 'two.txt', 'three.txt'])
            MediaViewerItem.file(
              MediaViewerFile.load(
                (_) async => throw StateError('offline'),
                name: name,
              ),
            ),
        ],
      );
      Finder retry() =>
          find.widgetWithText(StratumButton, 'Retry').hitTestable();
      // The busy Delete spins, so the frames are counted, not settled.
      Future<void> pressTab() async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      await tester.tap(barDelete());
      await tester.pump();
      for (var i = 0; i < 12 && !hasFocusIn(retry()); i++) {
        await pressTab();
      }
      expect(hasFocusIn(retry()), isTrue);

      ended.complete(true);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, isNot(isA<FocusScopeNode>()));
      // Focus stays on the item, not back on a control focused before.
      expect(hasFocusIn(barDelete()), isFalse);
      await pressTab();
      expect(hasFocusIn(retry()), isTrue);
    });
  });

  group('keep the item when a delete fails', () {
    for (final (name, fails)
        in <(String, FutureOr<bool> Function(MediaViewerItem))>[
          ('false', (_) => false),
          ('throwing', (_) => throw StateError('no rights')),
        ]) {
      testWidgets('a false or throwing onDelete keeps the item and shows the '
          'error Toast ($name)', (tester) async {
        outcome = fails;
        final viewer = await open(tester);
        await pressBarDelete(tester);
        await tester.tap(dialogButton('Delete'));
        await tester.pumpAndSettle();

        if (name == 'throwing') {
          expect(tester.takeException(), isStateError);
        }
        expect(deleted, [shown[1]]);
        expect(viewer.index, 1);
        expect(find.text('2 of 3'), findsOneWidget);
        expect(find.text(_failedText), findsOneWidget);
        expect(_errorIcon, findsOneWidget);
        await finish(tester);
      });
    }

    testWidgets('Retry on that Toast runs onDelete again', (tester) async {
      var attempts = 0;
      outcome = (_) => ++attempts > 1;
      final viewer = await open(tester);
      await pressBarDelete(tester);
      await tester.tap(dialogButton('Delete'));
      await tester.pumpAndSettle();
      expect(find.text(_failedText), findsOneWidget);

      await tester.tap(dialogButton('Retry'));
      await tester.pumpAndSettle();

      expect(find.text(_prompt), findsNothing);
      expect(deleted, [shown[1], shown[1]]);
      expect(viewer.index, 1);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('two'), findsNothing);
      await finish(tester);
    });
  });

  group('word the viewer in my language', () {
    testWidgets('the label and prompt params win on screen and in semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, label: 'Remove', promptLabel: 'Remove this photo?');

      expect(barDelete('Remove'), findsOneWidget);
      expect(barDelete(), findsNothing);
      await pressBarDelete(tester, 'Remove');

      expect(find.text('Remove this photo?'), findsOneWidget);
      expect(find.text(_prompt), findsNothing);
      expect(dialogButton('Remove'), findsOneWidget);
      expect(dialogButton('Delete'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ModalLayout),
          matching: find.bySemanticsLabel('Remove'),
        ),
        findsWidgets,
      );
      expect(find.bySemanticsLabel('Remove this photo?'), findsWidgets);
      handle.dispose();
    });
  });
}

const _titles = [
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
  'twenty',
];
