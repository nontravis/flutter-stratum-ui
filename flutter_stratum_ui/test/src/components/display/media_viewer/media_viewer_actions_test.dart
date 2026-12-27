import 'dart:async';
import 'dart:io' show File;
import 'dart:typed_data' show Uint8List;

import 'package:cross_file_io/cross_file_io.dart';
import 'package:flutter/rendering.dart' show RenderParagraph, SemanticsNode;
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_action_runner.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _tablet = Size(800, 1000);
final GlobalKey _openerKey = GlobalKey();

final Finder _checkIcon = find.byIcon(PhosphorIconsFill.checkCircle);
final Finder _errorIcon = find.byIcon(PhosphorIconsFill.warningCircle);

/// The assertion message a debug build reports when no Toast host sits above
/// the viewer.
final Matcher _namesTheHost = isA<AssertionError>().having(
  (error) => error.message.toString(),
  'message',
  contains('StratumToastHost'),
);

/// The labels of every live region under [node], itself included.
List<String> _liveLabels(SemanticsNode node) {
  final data = node.getSemanticsData();
  final labels = [if (data.flagsCollection.isLiveRegion) data.label];
  node.visitChildren((child) {
    labels.addAll(_liveLabels(child));
    return true;
  });
  return labels;
}

/// Records the label of each live region as it enters the semantics tree.
List<String> _heardRecorder(WidgetTester tester) {
  final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;
  final heard = <String>[];
  var live = <String>[];
  void look() {
    final now = _liveLabels(owner.rootSemanticsNode!);
    heard.addAll(now.where((label) => !live.contains(label)));
    live = now;
  }

  owner.addListener(look);
  addTearDown(() => owner.removeListener(look));
  return heard;
}

void main() {
  late List<MediaViewerActionRun> runs;
  late MediaViewerFile file;

  /// Opens the viewer on [count] file-carrying images with [actions].
  Future<void> open(
    WidgetTester tester, {
    required List<MediaViewerAction> actions,
    int count = 2,
    bool hasHost = true,
    ThemeMode mode = ThemeMode.light,
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
    double textScale = 1,
    Size window = _tablet,
    String? savedLabel,
    String? copiedLabel,
    String? noAppLabel,
    String Function(String action)? actionFailedLabelBuilder,
    String Function(String action)? actionUnsupportedLabelBuilder,
    String? retryLabel,
    Locale? locale,
    StratumThemeSet? themes,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late ReadyPicture picture;
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('th')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: StratumThemeApplication(
            themes: themes ?? defaultThemeSet,
            themeMode: mode,
            highContrast: highContrast,
            child: hasHost ? StratumToastHost(child: child!) : child!,
          ),
        ),
        home: SizedBox(key: _openerKey),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: [
          for (var i = 0; i < count; i++)
            MediaViewerItem.image(picture, file: file),
        ],
        actions: actions,
        savedLabel: savedLabel,
        copiedLabel: copiedLabel,
        noAppLabel: noAppLabel,
        actionFailedLabelBuilder: actionFailedLabelBuilder,
        actionUnsupportedLabelBuilder: actionUnsupportedLabelBuilder,
        retryLabel: retryLabel,
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    CrossFileIO.registerWith();
    runs = [];
    file = MediaViewerFile.bytes(Uint8List.fromList([1, 2, 3]), name: 'a.png');
  });

  Finder iconButton(String label) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  /// Lets a toast's close timer run out, so no timer outlives the test.
  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 12));
    await tester.pumpAndSettle();
  }

  /// A ready action whose run waits on the returned completer.
  (_FakeReadyAction, Completer<MediaViewerActionOutcome>) pending({
    String label = 'Save',
    MediaViewerReadyRole role = MediaViewerReadyRole.download,
    String? success,
  }) {
    final completer = Completer<MediaViewerActionOutcome>();
    final action = _FakeReadyAction(
      label: label,
      fakeRole: role,
      success: success,
      onRun: (run) {
        runs.add(run);
        return completer.future;
      },
    );
    return (action, completer);
  }

  /// A ready action that ends at once with each of [outcomes] in turn, the
  /// last one repeating.
  _FakeReadyAction ending(
    List<MediaViewerActionOutcome> outcomes, {
    String label = 'Save',
    MediaViewerReadyRole role = MediaViewerReadyRole.download,
    String? success,
  }) => _FakeReadyAction(
    label: label,
    fakeRole: role,
    success: success,
    onRun: (run) async {
      runs.add(run);
      return outcomes[(runs.length - 1).clamp(0, outcomes.length - 1)];
    },
  );

  StratumToastPlainLook shownToast(WidgetTester tester) =>
      tester.widget(find.byType(StratumToastPlainLook));

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(iconButton(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('busy', () {
    testWidgets('screen reader: a running ready action shows a spinner and '
        'reads as busy', (tester) async {
      final semantics = tester.ensureSemantics();
      final (action, completer) = pending();
      await open(tester, actions: [MediaViewerAction.ready(action)]);
      final glyph = find.descendant(
        of: iconButton('Save'),
        matching: find.byIcon(PhosphorIconsRegular.downloadSimple),
      );
      expect(glyph, findsOneWidget);

      await press(tester, 'Save');

      expect(
        find.descendant(
          of: iconButton('Save'),
          matching: find.byType(StratumSpinnerIndeterminate),
        ),
        findsOneWidget,
      );
      expect(glyph, findsNothing);
      final label = tester
          .getSemantics(iconButton('Save'))
          .getSemanticsData()
          .label;
      expect(label, contains('Save'));
      expect(label, contains('Loading'));

      completer.complete(const MediaViewerActionOutcome.done());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(glyph, findsOneWidget);
      expect(
        find.descendant(
          of: iconButton('Save'),
          matching: find.byType(StratumSpinnerIndeterminate),
        ),
        findsNothing,
      );
      await finish(tester);
      semantics.dispose();
    });

    testWidgets('a second press while it runs does nothing', (tester) async {
      final (action, completer) = pending();
      await open(tester, actions: [MediaViewerAction.ready(action)]);

      await press(tester, 'Save');
      await press(tester, 'Save');

      expect(runs, hasLength(1));
      completer.complete(const MediaViewerActionOutcome.done());
      await finish(tester);
    });

    testWidgets('a ready action in More shows the spinner on its row lead', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final (action, completer) = pending();
      await open(
        tester,
        actions: [
          MediaViewerAction(
            icon: PhosphorIconsRegular.shareNetwork,
            label: 'One',
            onPressed: (_) {},
          ),
          MediaViewerAction(
            icon: PhosphorIconsRegular.shareNetwork,
            label: 'Two',
            onPressed: (_) {},
          ),
          MediaViewerAction.ready(action),
        ],
      );
      await tester.tap(iconButton('More'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(MenuList), matching: find.text('Save')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(runs, hasLength(1));

      await tester.tap(iconButton('More'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      final spinner = find.descendant(
        of: find.byType(MenuList),
        matching: find.byType(StratumSpinnerIndeterminate),
      );
      expect(spinner, findsOneWidget);
      expect(find.bySemanticsLabel('Save, Loading'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(MenuList),
          matching: find.byIcon(PhosphorIconsRegular.downloadSimple),
        ),
        findsNothing,
      );

      completer.complete(const MediaViewerActionOutcome.done());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await finish(tester);
      semantics.dispose();
    });

    testWidgets('paging away while an action runs keeps one run and the '
        'Toast still names the outcome', (tester) async {
      final (action, completer) = pending();
      await open(tester, actions: [MediaViewerAction.ready(action)]);
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));
      final widget = tester.widget<MediaViewer>(find.byType(MediaViewer));

      await press(tester, 'Save');
      state.showItem(1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await press(tester, 'Save');
      completer.complete(const MediaViewerActionOutcome.done());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(runs, hasLength(1));
      expect(runs.single.item, widget.items[0]);
      expect(find.text('Saved'), findsOneWidget);
      await finish(tester);
    });
  });

  group('accessibility gate of a busy action', () {
    /// Opens the viewer on Save, Pin, and a third action whose run never ends,
    /// starts Save and the third, and leaves More open on its busy row.
    Future<Completer<MediaViewerActionOutcome>> openBusy(
      WidgetTester tester, {
      ThemeMode mode = ThemeMode.light,
      StratumHighContrastMode highContrast = StratumHighContrastMode.off,
      double textScale = 1,
      Size window = _tablet,
    }) async {
      final (save, completer) = pending();
      final export = _FakeReadyAction(
        label: 'Export',
        onRun: (_) => completer.future,
      );
      await open(
        tester,
        mode: mode,
        highContrast: highContrast,
        textScale: textScale,
        window: window,
        actions: [
          MediaViewerAction.ready(save),
          MediaViewerAction(
            icon: PhosphorIconsRegular.shareNetwork,
            label: 'Pin',
            onPressed: (_) {},
          ),
          MediaViewerAction.ready(export),
        ],
      );
      Future<void> openMore() async {
        await tester.tap(iconButton('More'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      await press(tester, 'Save');
      await openMore();
      await tester.tap(
        find.descendant(
          of: find.byType(MenuList),
          matching: find.text('Export'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await openMore();
      expect(find.bySemanticsLabel('Export, Loading'), findsOneWidget);
      return completer;
    }

    Future<void> end(
      WidgetTester tester,
      Completer<MediaViewerActionOutcome> completer,
    ) async {
      completer.complete(const MediaViewerActionOutcome.cancelled());
      await finish(tester);
    }

    testWidgets('contrast in every theme: the busy More row and the busy '
        'button pass in every bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final contrast in [
          StratumHighContrastMode.off,
          StratumHighContrastMode.on,
        ]) {
          await tester.pumpWidget(const SizedBox());
          final completer = await openBusy(
            tester,
            mode: mode,
            highContrast: contrast,
          );
          await expectLater(
            tester,
            meetsGuideline(textContrastGuideline),
            reason: '$mode $contrast',
          );
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await end(tester, completer);
        }
      }
      handle.dispose();
    });

    for (final (name, window) in [
      ('the menu', _tablet),
      ('the sheet of a phone', const Size(360, 640)),
    ]) {
      testWidgets('text scale: the busy More row at twice the text size '
          'overflows nothing in $name', (tester) async {
        final handle = tester.ensureSemantics();
        final completer = await openBusy(tester, textScale: 2, window: window);

        expect(tester.takeException(), isNull);
        final row = find.descendant(
          of: find.byType(MenuList),
          matching: find.text('Export'),
        );
        expect(
          tester.renderObject<RenderParagraph>(row).didExceedMaxLines,
          isFalse,
        );
        await end(tester, completer);
        handle.dispose();
      });
    }

    testWidgets('color-only meaning: a busy action also shows a spinner under '
        'high contrast', (tester) async {
      final handle = tester.ensureSemantics();
      final completer = await openBusy(
        tester,
        highContrast: StratumHighContrastMode.on,
      );

      for (final owner in [iconButton('Save'), find.byType(MenuList)]) {
        expect(
          find.descendant(
            of: owner,
            matching: find.byType(StratumSpinnerIndeterminate),
          ),
          findsOneWidget,
        );
      }
      await end(tester, completer);
      handle.dispose();
    });
  });

  group('outcome Toast', () {
    StratumToastLayout layoutShown(WidgetTester tester) => tester
        .widget<StratumToastPlainLook>(find.byType(StratumToastPlainLook))
        .notice
        .layout;

    Finder inToast(Type type) => find.descendant(
      of: find.byType(StratumToastPlainLook),
      matching: find.byType(type),
    );

    for (final (name, role, success, message) in const [
      ('a copy', MediaViewerReadyRole.copy, null, 'Copied'),
      (
        'a copy with its own success text',
        MediaViewerReadyRole.copy,
        'Link copied',
        'Link copied',
      ),
      ('a download', MediaViewerReadyRole.download, null, 'Saved'),
      (
        'a share with its own success text',
        MediaViewerReadyRole.share,
        'Sent',
        'Sent',
      ),
    ]) {
      testWidgets('$name that succeeds shows a compact notice with no close '
          'button', (tester) async {
        final action = ending(
          [const MediaViewerActionOutcome.done()],
          label: 'Copy',
          role: role,
          success: success,
        );
        await open(tester, actions: [MediaViewerAction.ready(action)]);

        await press(tester, 'Copy');
        await tester.pump(const Duration(seconds: 1));

        expect(find.text(message), findsOneWidget);
        expect(layoutShown(tester), StratumToastLayout.compact);
        final pill = tester.getRect(find.byType(StratumToastPlainLook));
        expect(
          pill.width,
          lessThan(_tablet.width / 2),
          reason: 'the pill hugs its message',
        );
        expect(_checkIcon, findsOneWidget);
        expect(inToast(StratumModalCloseButton), findsNothing);
        await finish(tester);
      });
    }

    testWidgets('a success text too long for one line wraps whole inside the '
        'compact notice', (tester) async {
      const text = 'The picture was sent to every member of the family album';
      final action = ending(
        [const MediaViewerActionOutcome.done()],
        label: 'Copy',
        role: MediaViewerReadyRole.share,
        success: text,
      );
      await open(
        tester,
        actions: [MediaViewerAction.ready(action)],
        window: const Size(390, 844),
      );

      await press(tester, 'Copy');
      await tester.pump(const Duration(seconds: 1));

      expect(layoutShown(tester), StratumToastLayout.compact);
      final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
      expect(paragraph.size.height, greaterThan(paragraph.preferredLineHeight));
      expect(paragraph.didExceedMaxLines, isFalse);
      final pill = tester.getRect(find.byType(StratumToastPlainLook));
      expect(pill.expandToInclude(tester.getRect(find.text(text))), pill);
      expect(pill.left, greaterThanOrEqualTo(0));
      expect(pill.right, lessThanOrEqualTo(390));
      await finish(tester);
    });

    for (final (name, outcome, hasRetry) in const [
      ('a failure', MediaViewerActionOutcome.failed('denied'), true),
      (
        'an action that does not fit the file',
        MediaViewerActionOutcome.unsupported(),
        false,
      ),
      ('no app', MediaViewerActionOutcome.noApp(), false),
    ]) {
      testWidgets('$name shows the inline row with its close button', (
        tester,
      ) async {
        final action = ending(
          [outcome],
          label: 'Copy',
          role: MediaViewerReadyRole.copy,
        );
        await open(tester, actions: [MediaViewerAction.ready(action)]);

        await press(tester, 'Copy');
        await tester.pump(const Duration(seconds: 1));

        expect(layoutShown(tester), StratumToastLayout.inline);
        expect(inToast(StratumModalCloseButton), findsOneWidget);
        expect(
          inToast(StratumButton),
          hasRetry ? findsOneWidget : findsNothing,
        );
        await finish(tester);
      });
    }

    testWidgets('Retry of a failed copy that then succeeds shows the compact '
        'notice', (tester) async {
      final copy = ending(
        [
          const MediaViewerActionOutcome.failed('denied'),
          const MediaViewerActionOutcome.done(),
        ],
        label: 'Copy',
        role: MediaViewerReadyRole.copy,
      );
      await open(tester, actions: [MediaViewerAction.ready(copy)]);
      await press(tester, 'Copy');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(StratumButton, 'Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Copied'), findsOneWidget);
      expect(layoutShown(tester), StratumToastLayout.compact);
      await finish(tester);
    });

    testWidgets("a success shows the action's success Toast with a check "
        'icon', (tester) async {
      final copy = ending(
        [const MediaViewerActionOutcome.done()],
        label: 'Copy',
        role: MediaViewerReadyRole.copy,
      );
      final share = ending(
        [const MediaViewerActionOutcome.done()],
        label: 'Share',
        role: MediaViewerReadyRole.share,
        success: 'Sent',
      );
      await open(
        tester,
        actions: [
          MediaViewerAction.ready(copy),
          MediaViewerAction.ready(share),
        ],
      );

      await press(tester, 'Copy');
      expect(find.text('Copied'), findsOneWidget);
      expect(_checkIcon, findsOneWidget);
      await press(tester, 'Share');
      expect(find.text('Sent'), findsOneWidget);
      await finish(tester);
    });

    for (final (name, window, look, iconSize) in const [
      ('a phone', Size(390, 844), WidgetSize.medium, 20.0),
      ('a tablet', _tablet, WidgetSize.large, 24.0),
    ]) {
      testWidgets('under a theme whose default size is large the Toast takes '
          'the ${look.name} look on $name, on a success and on a failure', (
        tester,
      ) async {
        final copy = ending(
          [
            const MediaViewerActionOutcome.failed('denied'),
            const MediaViewerActionOutcome.done(),
          ],
          label: 'Copy',
          role: MediaViewerReadyRole.copy,
        );
        await open(
          tester,
          actions: [MediaViewerAction.ready(copy)],
          window: window,
          themes: StratumThemeSet(
            light: defaultThemeSet.light.copyWith(
              defaultWidgetSize: const StratumByWindowSize.all(
                WidgetSize.large,
              ),
            ),
          ),
        );

        await press(tester, 'Copy');
        expect(tester.widget<Icon>(_errorIcon).size, iconSize);
        expect(shownToast(tester).notice.accent, StratumFeedbackAccent.light);
        await finish(tester);
        await press(tester, 'Copy');

        expect(tester.widget<Icon>(_checkIcon).size, iconSize);
        expect(shownToast(tester).notice.layout, StratumToastLayout.compact);
        expect(shownToast(tester).notice.accent, StratumFeedbackAccent.light);
        await finish(tester);
      });
    }

    for (final (width, scale, locale, isUnder) in const [
      (390.0, 1.0, Locale('en'), false),
      (390.0, 1.0, Locale('th'), null),
      (320.0, 2.0, Locale('en'), true),
      (320.0, 2.0, Locale('th'), true),
      (390.0, 2.0, Locale('en'), true),
      (320.0, 1.0, Locale('en'), null),
      (320.0, 1.0, Locale('th'), null),
      (390.0, 2.0, Locale('th'), true),
    ]) {
      testWidgets('target size: at ${scale}x text on a $width px phone in '
          '${locale.languageCode} the error Toast overflows nothing and its '
          'buttons keep their size', (tester) async {
        final action = ending([
          MediaViewerActionOutcome.failed(StateError('denied')),
        ]);
        await open(
          tester,
          actions: [MediaViewerAction.ready(action)],
          window: Size(width, 844),
          textScale: scale,
          locale: locale,
        );
        await press(tester, 'Save');
        await tester.pump(const Duration(seconds: 1));

        expect(tester.takeException(), isNull);
        final toast = find.byType(StratumToastPlainLook);
        Finder on(Type type) =>
            find.descendant(of: toast, matching: find.byType(type));
        final card = tester.getRect(toast);
        final retry = tester.getRect(on(StratumButton));
        final close = tester.getRect(on(StratumModalCloseButton));
        final text = tester.getRect(
          find.descendant(
            of: toast,
            matching: find.text(shownToast(tester).notice.message),
          ),
        );
        for (final part in [retry, close, text]) {
          expect(card.expandToInclude(part), card);
        }
        expect(retry.overlaps(text), isFalse);
        expect(retry.overlaps(close), isFalse);
        if (isUnder != null) {
          expect(retry.top >= text.bottom, isUnder);
        }
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
        );
        await finish(tester);
      });
    }

    testWidgets('a failure shows the error Toast whose Retry runs it again', (
      tester,
    ) async {
      final action = ending([
        MediaViewerActionOutcome.failed(StateError('denied')),
        const MediaViewerActionOutcome.done(),
      ]);
      await open(tester, actions: [MediaViewerAction.ready(action)]);

      await press(tester, 'Save');

      expect(find.text('Save failed. Try again.'), findsOneWidget);
      expect(_errorIcon, findsOneWidget);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(StratumButton, 'Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(runs, hasLength(2));
      expect(runs[1].item, runs[0].item);
      expect(find.text('Saved'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('a failure after the viewer closed still shows the error '
        'Toast, and its Retry runs the action again', (tester) async {
      final completer = Completer<MediaViewerActionOutcome>();
      final action = _FakeReadyAction(
        label: 'Save',
        onRun: (run) {
          runs.add(run);
          return runs.length == 1
              ? completer.future
              : Future.syncValue(const MediaViewerActionOutcome.done());
        },
      );
      await open(tester, actions: [MediaViewerAction.ready(action)]);

      await press(tester, 'Save');
      Navigator.of(tester.element(find.byType(MediaViewer))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsNothing);
      completer.complete(MediaViewerActionOutcome.failed(StateError('x')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Save failed. Try again.'), findsOneWidget);
      await tester.tap(find.widgetWithText(StratumButton, 'Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(runs, hasLength(2));
      expect(find.text('Saved'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('an empty success text shows no Toast', (tester) async {
      final share = ending(
        [const MediaViewerActionOutcome.done()],
        label: 'Share',
        role: MediaViewerReadyRole.share,
        success: '',
      );
      final download = ending([const MediaViewerActionOutcome.done()]);
      await open(
        tester,
        actions: [
          MediaViewerAction.ready(share),
          MediaViewerAction.ready(download),
        ],
        savedLabel: '',
      );

      await press(tester, 'Share');
      await press(tester, 'Save');

      expect(runs, hasLength(2));
      expect(_checkIcon, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a ready action that throws ends as a failure', (tester) async {
      final action = _FakeReadyAction(
        label: 'Save',
        onRun: (run) async => throw StateError('boom'),
      );
      await open(tester, actions: [MediaViewerAction.ready(action)]);

      await press(tester, 'Save');

      expect(tester.takeException(), isStateError);
      expect(find.text('Save failed. Try again.'), findsOneWidget);
      expect(find.widgetWithText(StratumButton, 'Retry'), findsOneWidget);
      await finish(tester);
    });

    testWidgets(
      'a failed load an action lets through is reported once a press, '
      'by the viewer',
      (tester) async {
        final reported = <FlutterErrorDetails>[];
        final old = FlutterError.onError;
        FlutterError.onError = reported.add;
        addTearDown(() => FlutterError.onError = old);
        final error = StateError('offline');
        file = MediaViewerFile.load((_) async => throw error, name: 'a.png');
        final action = _FakeReadyAction(
          label: 'Save',
          onRun: (run) async {
            await run.file();
            return const MediaViewerActionOutcome.done();
          },
        );
        await open(tester, actions: [MediaViewerAction.ready(action)]);
        reported.clear();

        await press(tester, 'Save');
        final first = reported.length;
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.widgetWithText(StratumButton, 'Retry'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final both = reported.length;
        FlutterError.onError = old;

        expect((first, both), (1, 2));
        expect(reported.every((report) => report.silent), isTrue);
        expect(find.text('Save failed. Try again.'), findsOneWidget);
        await finish(tester);
      },
    );

    testWidgets('no app shows the error Toast with no Retry', (tester) async {
      final action = ending([const MediaViewerActionOutcome.noApp()]);
      await open(tester, actions: [MediaViewerAction.ready(action)]);

      await press(tester, 'Save');

      expect(find.text('No app opens this file'), findsOneWidget);
      expect(_errorIcon, findsOneWidget);
      expect(find.byType(StratumButton), findsNothing);
      await finish(tester);
    });

    testWidgets('a file that does not fit the action shows an error Toast '
        'with no Retry', (tester) async {
      final action = ending([const MediaViewerActionOutcome.unsupported()]);
      await open(tester, actions: [MediaViewerAction.ready(action)]);

      await press(tester, 'Save');

      expect(find.text("Save doesn't work with this file."), findsOneWidget);
      expect(_errorIcon, findsOneWidget);
      expect(find.byType(StratumButton), findsNothing);
      await finish(tester);
    });

    testWidgets('a success with no success text shows no Toast', (
      tester,
    ) async {
      final share = ending(
        [const MediaViewerActionOutcome.done()],
        label: 'Share',
        role: MediaViewerReadyRole.share,
      );
      final open2 = ending([
        const MediaViewerActionOutcome.cancelled(),
      ], label: 'Pick');
      await open(
        tester,
        actions: [
          MediaViewerAction.ready(share),
          MediaViewerAction.ready(open2),
        ],
      );

      await press(tester, 'Share');
      await press(tester, 'Pick');

      expect(runs, hasLength(2));
      expect(_checkIcon, findsNothing);
      expect(_errorIcon, findsNothing);
    });

    Future<void> openFailingThenDone(WidgetTester tester) async {
      final action = ending([
        MediaViewerActionOutcome.failed(StateError('denied')),
        const MediaViewerActionOutcome.done(),
      ]);
      await open(tester, actions: [MediaViewerAction.ready(action)]);
    }

    testWidgets('screen reader: the outcome of an action is announced on iOS', (
      tester,
    ) async {
      await openFailingThenDone(tester);
      tester.takeAnnouncements();

      await press(tester, 'Save');
      final failure = tester.takeAnnouncements().single.message;
      await press(tester, 'Save');
      final success = tester.takeAnnouncements().single.message;

      expect(failure, contains('Save failed. Try again.'));
      expect(success, contains('Saved'));
      await finish(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets(
      'screen reader: the outcome of an action is read from a live region on '
      'Android',
      (tester) async {
        await openFailingThenDone(tester);
        final heard = _heardRecorder(tester);
        tester.takeAnnouncements();

        await press(tester, 'Save');
        expect(heard.single, contains('Save failed. Try again.'));
        heard.clear();
        await press(tester, 'Save');
        expect(heard.single, contains('Saved'));

        expect(tester.takeAnnouncements(), isEmpty);
        await finish(tester);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );

    testWidgets("an action's own success text wins over the text of its role", (
      tester,
    ) async {
      final export = ending(
        [const MediaViewerActionOutcome.done()],
        label: 'Export',
        success: 'Exported',
      );
      await open(
        tester,
        actions: [MediaViewerAction.ready(export)],
        savedLabel: 'Gesichert',
      );

      await press(tester, 'Export');

      expect(find.text('Exported'), findsOneWidget);
      expect(find.text('Gesichert'), findsNothing);
      await finish(tester);
    });

    testWidgets('with no Toast host a debug build names the fix and the '
        'action still runs', (tester) async {
      final action = ending([const MediaViewerActionOutcome.done()]);
      await open(
        tester,
        actions: [MediaViewerAction.ready(action)],
        hasHost: false,
      );

      await press(tester, 'Save');

      expect(tester.takeException(), _namesTheHost);
      expect(runs, hasLength(1));
    });

    testWidgets('the saved and copied text params win on screen and in '
        'semantics', (tester) async {
      final semantics = tester.ensureSemantics();
      final download = ending([const MediaViewerActionOutcome.done()]);
      final copy = ending(
        [const MediaViewerActionOutcome.done()],
        label: 'Copy',
        role: MediaViewerReadyRole.copy,
      );
      await open(
        tester,
        actions: [
          MediaViewerAction.ready(download),
          MediaViewerAction.ready(copy),
        ],
        savedLabel: 'Gesichert',
        copiedLabel: 'Kopiert',
      );

      await press(tester, 'Save');
      await press(tester, 'Copy');

      for (final text in ['Gesichert', 'Kopiert']) {
        expect(find.text(text), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp(text)), findsWidgets);
      }
      expect(find.text('Saved'), findsNothing);
      expect(find.text('Copied'), findsNothing);
      await finish(tester);
      semantics.dispose();
    });

    testWidgets('the no-app, failure, unsupported, and Retry text params win '
        'on screen and in semantics', (tester) async {
      final semantics = tester.ensureSemantics();
      final noApp = ending(
        [const MediaViewerActionOutcome.noApp()],
        label: 'Open',
        role: MediaViewerReadyRole.openWith,
      );
      final fail = ending([const MediaViewerActionOutcome.failed('x')]);
      final unsupported = _FakeReadyAction(
        label: 'Copy',
        onRun: (_) async => const MediaViewerActionOutcome.unsupported(),
      );
      await open(
        tester,
        window: const Size(1200, 1000),
        actions: [
          MediaViewerAction.ready(noApp),
          MediaViewerAction.ready(fail),
          MediaViewerAction.ready(unsupported),
        ],
        actionUnsupportedLabelBuilder: (action) => '$action passt nicht',
        noAppLabel: 'Keine App',
        actionFailedLabelBuilder: (action) => '$action ging schief',
        retryLabel: 'Nochmal',
      );

      await press(tester, 'Open');
      await press(tester, 'Save');

      for (final text in ['Keine App', 'Save ging schief', 'Nochmal']) {
        expect(find.text(text), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp(text)), findsWidgets);
      }
      await tester.tap(iconButton('More'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(MenuList), matching: find.text('Copy')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Copy passt nicht'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Copy passt nicht')), findsWidgets);
      expect(find.text('No app opens this file'), findsNothing);
      expect(find.text('Retry'), findsNothing);
      await finish(tester);
      semantics.dispose();
    });
  });

  group('accessibility gate', () {
    /// Actions of which the third, a ready one, sits in More.
    List<MediaViewerAction> withMore(MediaViewerReadyAction action) => [
      for (final label in ['One', 'Two'])
        MediaViewerAction(
          icon: PhosphorIconsRegular.shareNetwork,
          label: label,
          onPressed: (_) {},
        ),
      MediaViewerAction.ready(action),
    ];

    testWidgets('contrast and labels: a busy action and a failed one pass', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final (action, completer) = pending();
      await open(tester, actions: [MediaViewerAction.ready(action)]);

      await press(tester, 'Save');
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      completer.complete(const MediaViewerActionOutcome.failed('x'));
      await tester.pumpAndSettle();
      expect(find.text('Save failed. Try again.'), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await finish(tester);
      semantics.dispose();
    });

    testWidgets('text scale: a busy More row and a failed action show no '
        'overflow at twice the text size', (tester) async {
      final (action, completer) = pending();
      await open(tester, actions: withMore(action), textScale: 2);
      await tester.tap(iconButton('More'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(MenuList), matching: find.text('Save')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(iconButton('More'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(
        find.descendant(
          of: find.byType(MenuList),
          matching: find.byType(StratumSpinnerIndeterminate),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      completer.complete(const MediaViewerActionOutcome.failed('x'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Save failed. Try again.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await finish(tester);
    });

    testWidgets('target size: a busy action keeps its size', (tester) async {
      final (action, completer) = pending();
      await open(tester, actions: [MediaViewerAction.ready(action)]);
      final idle = tester.getSize(iconButton('Save'));

      await press(tester, 'Save');

      expect(tester.getSize(iconButton('Save')), idle);
      expect(idle.shortestSide, greaterThanOrEqualTo(44));
      completer.complete(const MediaViewerActionOutcome.cancelled());
      await finish(tester);
    });

    testWidgets('color-only meaning: under high contrast a busy action shows '
        'a spinner, and a failed one an icon and a text', (tester) async {
      final (action, completer) = pending();
      await open(
        tester,
        actions: [MediaViewerAction.ready(action)],
        highContrast: StratumHighContrastMode.on,
      );

      await press(tester, 'Save');
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);

      completer.complete(const MediaViewerActionOutcome.failed('x'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_errorIcon, findsOneWidget);
      expect(find.text('Save failed. Try again.'), findsOneWidget);
      await finish(tester);
    });
  });

  group('the share anchor', () {
    testWidgets('a bar button passes its own rect to the run', (tester) async {
      final action = ending([const MediaViewerActionOutcome.done()]);
      await open(tester, actions: [MediaViewerAction.ready(action)]);

      await press(tester, 'Save');

      expect(runs.single.anchor, tester.getRect(iconButton('Save')));
      await finish(tester);
    });

    testWidgets('a More row passes the More button rect to the run', (
      tester,
    ) async {
      final action = ending([const MediaViewerActionOutcome.done()]);
      await open(
        tester,
        actions: [
          MediaViewerAction(
            icon: PhosphorIconsRegular.shareNetwork,
            label: 'One',
            onPressed: (_) {},
          ),
          MediaViewerAction(
            icon: PhosphorIconsRegular.shareNetwork,
            label: 'Two',
            onPressed: (_) {},
          ),
          MediaViewerAction.ready(action),
        ],
      );
      await tester.tap(iconButton('More'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(of: find.byType(MenuList), matching: find.text('Save')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(runs.single.anchor, tester.getRect(iconButton('More')));
      await finish(tester);
    });
  });

  group('the run file', () {
    testWidgets('reads the bytes, the loader result, or the path of the item', (
      tester,
    ) async {
      final action = ending([const MediaViewerActionOutcome.cancelled()]);
      final loaded = Uint8List.fromList([9, 8]);
      final onDisk = File('pubspec.yaml').readAsBytesSync();
      final files = [
        file,
        MediaViewerFile.load((_) async => loaded, name: 'b.png'),
        const MediaViewerFile.path('pubspec.yaml', name: 'c.png'),
      ];
      final expected = [
        Uint8List.fromList([1, 2, 3]),
        loaded,
        onDisk,
      ];
      for (var i = 0; i < files.length; i++) {
        file = files[i];
        await open(tester, actions: [MediaViewerAction.ready(action)]);
        await press(tester, 'Save');
        final bytes = await tester.runAsync(runs.last.file);
        expect(bytes, expected[i]);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('the action runner', () {
    late BuildContext context;
    final outcomes = <MediaViewerActionOutcome>[];

    Future<MediaViewerActionRun> runOf(WidgetTester tester) async {
      await tester.pumpWidget(SizedBox(key: _openerKey));
      context = tester.element(find.byKey(_openerKey));
      return MediaViewerActionRun(
        context: context,
        item: MediaViewerItem.file(file),
        file: () async => Uint8List(0),
        anchor: Rect.zero,
      );
    }

    setUp(outcomes.clear);

    testWidgets('runs an action once while it runs and tells its state', (
      tester,
    ) async {
      final run = await runOf(tester);
      final (action, completer) = pending();
      final target = MediaViewerActionRunner();
      var notified = 0;
      target.addListener(() => notified++);

      unawaited(target.press(action, run, onOutcome: outcomes.add));
      unawaited(target.press(action, run, onOutcome: outcomes.add));
      await tester.pump();

      expect(runs, hasLength(1));
      expect(target.isRunning(action), isTrue);
      completer.complete(const MediaViewerActionOutcome.done());
      await tester.pump();
      expect(target.isRunning(action), isFalse);
      expect(outcomes, [const MediaViewerActionOutcome.done()]);
      expect(notified, 2);
      target.dispose();
    });

    testWidgets('reports a failure, and the error, for an action that throws', (
      tester,
    ) async {
      final run = await runOf(tester);
      final error = StateError('boom');
      final action = _FakeReadyAction(onRun: (_) async => throw error);
      final target = MediaViewerActionRunner();

      await target.press(action, run, onOutcome: outcomes.add);

      expect(outcomes, [MediaViewerActionOutcome.failed(error)]);
      expect(tester.takeException(), error);
      target.dispose();
    });

    testWidgets('still reports the outcome of a run it was disposed during', (
      tester,
    ) async {
      final run = await runOf(tester);
      final (action, completer) = pending();
      final target = MediaViewerActionRunner();

      unawaited(target.press(action, run, onOutcome: outcomes.add));
      target.dispose();
      completer.complete(const MediaViewerActionOutcome.done());
      await tester.pump();

      expect(outcomes, [const MediaViewerActionOutcome.done()]);
    });
  });
}

class _FakeReadyAction extends MediaViewerReadyAction {
  new({
    super.label,
    this.fakeRole = MediaViewerReadyRole.download,
    this.success,
    required this.onRun,
  });

  final MediaViewerReadyRole fakeRole;
  final String? success;
  final Future<MediaViewerActionOutcome> Function(MediaViewerActionRun run)
  onRun;

  @override
  MediaViewerReadyRole get role => fakeRole;

  @override
  IconData get icon => PhosphorIconsRegular.downloadSimple;

  @override
  String builtInLabel(StratumLabels labels) => labels.mediaViewerDownload;

  @override
  String? successText(StratumLabels labels) => success;

  @override
  bool canRun(MediaViewerItem item) => true;

  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) => onRun(run);
}
