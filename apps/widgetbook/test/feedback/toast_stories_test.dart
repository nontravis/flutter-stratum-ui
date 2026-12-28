import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_stack.dart'
    show ToastStackPreview;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/compact_toast.stories.dart'
    as compact_toast;
import 'package:stratum_ui_widgetbook/feedback/inline_toast.stories.dart'
    as inline_toast;
import 'package:stratum_ui_widgetbook/feedback/toast.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/toast_story_parts.dart'
    show
        toastExampleNotices,
        toastOneLineMessage,
        toastShowAgain,
        toastVariantNodeIds;
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/motion_readout.dart';
import '../support/open_story.dart';

final _page = '${CatalogFolder.toast}/Toast';
final _playground = '$_page/Playground';

final _catalog = <Component>[StratumToastHostComponent];

/// The longest close time of a notice, pumped past so no timer outlives the
/// test.
const _noticeCloseTime = Duration(seconds: 10);

/// The message of the Toast Variants' default card.
const _cardMessage =
    'In a perfect world, content stays brief. Yet, when more words, it '
    'unfolds like this.';

/// The width of a Figma toast variant, the width a Variants cell offers.
const _frameWidth = 320.0;

/// More than a pill ever draws beside its message.
const _pillChromeLimit = 140.0;

const _message = 'A sample message to see how text wraps in a narrow space';

/// Lets a notice the test just asked for land and animate in, well inside
/// its 4 s close time.
Future<void> _showNotice(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 1));
}

/// Taps the story's `Show toast` trigger and lets the notice animate in,
/// well inside its 4 s close time.
Future<void> _showToast(WidgetTester tester) async {
  await tester.tap(find.text('Show toast'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 1));
}

/// Pumps the frames a notice shown by a frame callback takes to land and
/// animate in: the host adds it one frame later, and it draws a frame after.
Future<void> _pumpNoticeIn(WidgetTester tester) async {
  for (var frame = 0; frame < 5; frame++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Closes the story so the open notice's close timer goes with it.
Future<void> _closeStory(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(_noticeCloseTime);
}

const _uploadScenario = 'File storage: upload, then its outcome';

/// Figma's value of each color, by the name in a node id key.
const _figmaColors = {
  'NORMAL': '⚫️ NORMAL',
  'INFO': '🔵 INFO',
  'NEGATIVE': '🔴 NEGATIVE',
  'WARNING': '🟡 WARNING',
  'POSITIVE': '🟢 POSITIVE',
};

/// What an Example scenario draws besides its notice, in Thai.
class _SceneTexts {
  const _SceneTexts({required this.screen, this.action});

  final String screen;
  final String? action;
}

const _sceneTexts = {
  'Food delivery: rider is arriving': _SceneTexts(
    screen: 'ไรเดอร์สมชาย',
    action: 'โทรหาไรเดอร์',
  ),
  'Banking: transfer failed, retry': _SceneTexts(
    screen: '฿1,250',
    action: 'ลองอีกครั้ง',
  ),
  'Chat: message sent while offline': _SceneTexts(screen: 'พี่แดง'),
  _uploadScenario: _SceneTexts(screen: 'รายงานประจำปี.pdf'),
};

void main() {
  test('the placement knob lists none, the six float corners, and the two '
      'solid bars', () {
    expect(
      [
        for (final p in ($Playground.args.placementArg as PresetArg).values)
          p.name,
      ],
      [
        'None',
        'float topStart',
        'float topCenter',
        'float topEnd',
        'float bottomStart',
        'float bottomCenter',
        'float bottomEnd',
        'solid top',
        'solid bottom',
      ],
    );
  });

  testWidgets('each Example scenario shows its notice over its own screen in '
      'Thai', (tester) async {
    for (final MapEntry(key: name, value: text)
        in toastExampleNotices.entries) {
      await openScenario<StratumToastHost>(
        tester,
        '$_page/Example',
        name.replaceFirst(': ', ' - '),
        toolbar: {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'th'},
        },
        catalog: _catalog,
      );
      // A busy notice draws frames without end, so the open itself already
      // ran 2 s of the upload scene's 3 s of work.
      if (name != _uploadScenario) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(find.text(text.th), findsOneWidget, reason: name);
      final drawn = _sceneTexts[name]!;
      expect(find.text(drawn.screen), findsOneWidget, reason: name);
      if (drawn.action case final action?) {
        expect(find.text(action), findsOneWidget, reason: name);
      }
      expect(tester.takeException(), isNull, reason: name);
      await _closeStory(tester);
    }
  });

  testWidgets('the buttons and the link report their callbacks, and the '
      'title and kind show', (tester) async {
    await openStory<StratumToastHost>(
      tester,
      _playground,
      knobs: {
        'title': 'Title',
        'kind': 'warning',
        'primaryButton': 'Primary',
        'secondaryButton': 'Secondary',
        'link': 'Internal',
      },
      catalog: _catalog,
    );
    await _showToast(tester);

    expect(find.text('Title'), findsOneWidget);
    for (final (label, report) in [
      ('View details', 'primaryButton called'),
      ('Not now', 'secondaryButton called'),
      ('Learn more', 'link called'),
    ]) {
      expect(find.text(report), findsNothing);
      await tester.tap(find.text(label));
      await tester.pump();
      expect(find.text(report), findsOneWidget, reason: label);
      await _showToast(tester);
    }
    await _closeStory(tester);
  });

  testWidgets('a style preset restyles the notice', (tester) async {
    BoxBorder? noticeBorder() => tester
        .widget<AnimatedStyledBox>(
          find
              .ancestor(
                of: find.text(_message),
                matching: find.byType(AnimatedStyledBox),
              )
              .first,
        )
        .style
        ?.border;

    await openStory<StratumToastHost>(tester, _playground, catalog: _catalog);
    await _showToast(tester);
    final plain = noticeBorder();
    await _closeStory(tester);

    await openStory<StratumToastHost>(
      tester,
      _playground,
      knobs: {'customStyle': 'Outlined'},
      catalog: _catalog,
    );
    await _showToast(tester);

    expect(plain, isNotNull);
    expect(noticeBorder(), isNot(plain));
    await _closeStory(tester);
  });

  testWidgets('the toast\'s own close button is built, '
      'never stood in', (tester) async {
    await openStory<StratumToastHost>(tester, _playground, catalog: _catalog);
    await _showToast(tester);

    expect(find.text(_message), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.x), findsOneWidget);
    expect(find.byType(StratumSlot), findsOneWidget);
    expect(find.text('❖ app'), findsOneWidget);
    await _closeStory(tester);
  });

  testWidgets('a notice follows dark mode and '
      'right-to-left', (tester) async {
    await openStory<StratumToastHost>(
      tester,
      _playground,
      toolbar: {
        'theme': {'name': 'default · Dark'},
        'right-to-left': {'enabled': 'true'},
      },
      catalog: _catalog,
    );
    await _showToast(tester);

    final notice = tester.element(find.text(_message));
    expect(Directionality.of(notice), TextDirection.rtl);
    expect(StratumThemeApplication.of(notice).themeMode, ThemeMode.dark);
    await _closeStory(tester);
  });

  testWidgets('a notice reads the dark '
      'data after the theme switches', (tester) async {
    await openStory<StratumToastHost>(tester, _playground, catalog: _catalog);
    await _showToast(tester);
    expect(
      StratumThemeApplication.of(tester.element(find.text(_message))).themeMode,
      ThemeMode.light,
    );

    WidgetbookState.of(tester.element(find.text('Show toast')))
        .updateQueryField(
          groupName: 'theme',
          fieldName: 'name',
          fieldValue: 'default · Dark',
        );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(
      StratumThemeApplication.of(tester.element(find.text(_message))).themeMode,
      ThemeMode.dark,
    );
    await _closeStory(tester);
  });

  testWidgets('the upload scene goes from busy to its outcome', (tester) async {
    await openScenario<StratumToastHost>(
      tester,
      '$_page/Example',
      _uploadScenario.replaceFirst(': ', ' - '),
      toolbar: {
        'viewport': {'name': 'mobile'},
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    expect(find.text('กำลังอัปโหลดไฟล์'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('อัปโหลดไฟล์เรียบร้อยแล้ว'), findsOneWidget);
    expect(find.byIcon(PhosphorIconsFill.checkCircle), findsOneWidget);
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
    expect(find.byType(StratumToastPlainLook), findsOneWidget);
    await _closeStory(tester);
  });

  testWidgets('showing the upload again, then leaving while it works, leaves '
      'no timer', (tester) async {
    await openScenario<StratumToastHost>(
      tester,
      '$_page/Example',
      _uploadScenario.replaceFirst(': ', ' - '),
      catalog: _catalog,
    );

    // Before the first run's work ends, so only a cancel stops its timer.
    await tester.tap(find.text('Show again'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    // Lets the closed notice go, short of the end of the first run's work.
    await tester.pump(const Duration(milliseconds: 600));
  });

  for (final (page, component) in [
    ('Toast', StratumToastHostComponent),
    ('Inline toast', inline_toast.StratumToastHostComponent),
    ('Compact toast', compact_toast.StratumToastHostComponent),
  ]) {
    testWidgets('the busy knob of the $page page shows a spinner in the '
        'notice', (tester) async {
      await openStory<StratumToastHost>(
        tester,
        '${CatalogFolder.toast}/$page/Playground',
        knobs: {'isBusy': 'true'},
        catalog: [component],
      );
      await _showToast(tester);

      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
      await _closeStory(tester);
    });
  }

  group('the Example notice', () {
    const scenario = 'Food delivery: rider is arriving';
    final notice = toastExampleNotices[scenario]!;

    Future<void> openFood(WidgetTester tester) async {
      await openScenario<StratumToastHost>(
        tester,
        '$_page/Example',
        scenario.replaceFirst(": ", " - "),
        toolbar: {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'th'},
        },
        catalog: _catalog,
      );
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('switches to the toolbar language the Developer picks', (
      tester,
    ) async {
      await openFood(tester);
      expect(find.text(notice.th), findsOneWidget);

      WidgetbookState.of(tester.element(find.text(notice.th))).updateQueryField(
        groupName: 'locale',
        fieldName: 'name',
        fieldValue: 'en',
      );
      await _pumpNoticeIn(tester);

      expect(find.text(notice.en), findsOneWidget);
      expect(find.text(notice.th), findsNothing);
      expect(tester.takeException(), isNull);
      await _closeStory(tester);
    });

    testWidgets('comes back on the Show again action after it closes '
        'itself', (tester) async {
      await openFood(tester);
      await tester.pump(_noticeCloseTime);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(notice.th), findsNothing);
      final semantics = tester.ensureSemantics();
      try {
        expect(
          tester.getSemantics(find.text(toastShowAgain.th)),
          isSemantics(isButton: true, label: toastShowAgain.th),
        );
      } finally {
        semantics.dispose();
      }

      await tester.tap(find.text(toastShowAgain.th));
      await _pumpNoticeIn(tester);

      expect(find.text(notice.th), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _closeStory(tester);
    });
  });

  testWidgets('the Toast Variants paint every kind at every accent as a '
      'card, each with its kind label, and none disappears', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await openStory<StratumToastPlainLook>(
        tester,
        '$_page/Variants',
        catalog: _catalog,
      );

      const labels = {
        FeedbackState.info: 'Info',
        FeedbackState.negative: 'Error',
        FeedbackState.warning: 'Warning',
        FeedbackState.positive: 'Success',
      };
      final looks = tester.widgetList<StratumToastPlainLook>(
        find.byType(StratumToastPlainLook),
      );
      expect(looks, hasLength(41));
      expect(looks.map((look) => look.notice.layout).toSet(), {
        StratumToastLayout.card,
      });
      expect({
        for (final look in looks)
          (look.notice.kind, look.notice.accent, look.notice.size),
      }, hasLength(30));
      for (final MapEntry(:key, :value) in labels.entries) {
        // Three accents at each of two sizes, then the stacked cell's three
        // info notices and the two positive cards of one line.
        final named = switch (key) {
          FeedbackState.info => 9,
          FeedbackState.positive => 8,
          _ => 6,
        };
        expect(
          find.bySemanticsLabel(value),
          findsNWidgets(named),
          reason: value,
        );
      }
      for (final accent in StratumFeedbackAccent.values) {
        expect(find.text('accent ${accent.name}'), findsOneWidget);
      }
      expect(find.text('Short descriptive message'), findsNWidgets(39));
      for (final accent in StratumFeedbackAccent.values) {
        expect(find.text('accent ${accent.name} medium'), findsOneWidget);
      }
      expect(find.text('stacked'), findsOneWidget);
      expect(find.text('stacked · no Figma variant'), findsOneWidget);
      expect(find.text('busy'), findsOneWidget);
      for (final accent in StratumFeedbackAccent.values) {
        for (final kind in ['normal', 'info']) {
          expect(
            find.text('${accent.name} $kind busy · no Figma variant'),
            findsOneWidget,
          );
        }
      }
      expect(looks.where((look) => look.notice.isBusy), hasLength(6));
      expect(find.byType(StratumSpinnerIndeterminate), findsNWidgets(6));
      expect(find.byType(ToastStackPreview), findsOneWidget);
      expect(
        // The medium cells, the busy cells, the three stacked notices, which
        // are medium, and the medium card of one line.
        looks.where((look) => look.notice.size == WidgetSize.medium),
        hasLength(25),
      );
      expect(find.text(_cardMessage), findsNWidgets(39));
      // Both buttons of every card carry the same label.
      expect(find.text('Button'), findsNWidgets(78));

      await tester.pump(_noticeCloseTime);

      expect(find.byType(StratumToastPlainLook), findsNWidgets(41));
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('the Toast Variants draw a one-line card in both sizes, its '
      'close button on the middle of the line', (tester) async {
    await openStory<StratumToastPlainLook>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    final cards = find.ancestor(
      of: find.text(toastOneLineMessage.en),
      matching: find.byType(StratumToastPlainLook),
    );
    expect(
      tester
          .widgetList<StratumToastPlainLook>(cards)
          .map((look) => look.notice.size),
      [WidgetSize.large, WidgetSize.medium],
    );
    for (var index = 0; index < 2; index++) {
      Finder on(Finder part) =>
          find.descendant(of: cards.at(index), matching: part);
      final line = tester.getCenter(on(find.text(toastOneLineMessage.en))).dy;
      expect(
        tester.getCenter(on(find.byIcon(PhosphorIconsRegular.x))).dy,
        closeTo(line, 0.01),
      );
    }
  });

  testWidgets('the Inline toast Variants show a message and one button on '
      'each row', (tester) async {
    await openStory<StratumToastPlainLook>(
      tester,
      '${CatalogFolder.toast}/Inline toast/Variants',
      catalog: [inline_toast.StratumToastHostComponent],
    );

    expect(find.text('Message'), findsNWidgets(39));
    expect(find.text('Button'), findsNWidgets(39));
    expect(find.byType(StratumSpinnerIndeterminate), findsNWidgets(6));
  });

  for (final (page, component, layout) in [
    ('Toast', StratumToastHostComponent, StratumToastLayout.card),
    (
      'Inline toast',
      inline_toast.StratumToastHostComponent,
      StratumToastLayout.inline,
    ),
  ]) {
    testWidgets('the $page Variants name each Figma variant and its node '
        'id', (tester) async {
      await openStory<StratumToastPlainLook>(
        tester,
        '${CatalogFolder.toast}/$page/Variants',
        catalog: [component],
      );

      final ids = toastVariantNodeIds[layout]!;
      expect(ids, hasLength(30));
      expect(ids.values.toSet(), hasLength(30));
      for (final MapEntry(:key, :value) in ids.entries) {
        final [color, accent, size] = key.split(' ');
        expect(
          find.text(
            '🌈 color=${_figmaColors[color]}, 💡 accent=$accent, '
            '📐 size=$size · $value',
          ),
          findsOneWidget,
          reason: key,
        );
      }
      expect(find.textContaining('· null'), findsNothing);
    });
  }

  testWidgets('the Compact toast Variants show every Figma variant at its own '
      'width', (tester) async {
    await openStory<StratumToastPlainLook>(
      tester,
      '${CatalogFolder.toast}/Compact toast/Variants',
      catalog: [compact_toast.StratumToastHostComponent],
    );

    final ids = toastVariantNodeIds[StratumToastLayout.compact]!;
    expect(ids, hasLength(20));
    expect(ids.values.toSet(), hasLength(20));
    for (final MapEntry(:key, :value) in ids.entries) {
      final [color, accent, size] = key.split(' ');
      expect(
        find.text(
          '🌈 color=${_figmaColors[color]}, 💡 accent=$accent, '
          '📐 size=$size · $value',
        ),
        findsOneWidget,
        reason: key,
      );
    }
    expect(find.textContaining('accent medium'), findsNothing);
    for (final kind in ['normal', 'info']) {
      for (final accent in ['light', 'strong']) {
        expect(
          find.text('$accent $kind busy · no Figma variant'),
          findsOneWidget,
        );
      }
    }
    expect(find.text('stacked · no Figma variant'), findsOneWidget);
    expect(find.byType(ToastStackPreview), findsOneWidget);
    // 20 variants, 4 busy cells, and the 3 stacked notices.
    expect(find.byType(StratumToastPlainLook), findsNWidgets(27));
    expect(find.text('Message'), findsNWidgets(27));
    expect(find.text('Button'), findsNothing);
    expect(find.byType(StratumSpinnerIndeterminate), findsNWidgets(4));

    for (final element in find.byType(StratumToastPlainLook).evaluate()) {
      expect(element.size!.width, lessThan(_frameWidth));
    }
  });

  testWidgets('each Compact toast scenario shows its notice over its own '
      'screen', (tester) async {
    Future<void> open(String name) => openScenario<StratumToastHost>(
      tester,
      '${CatalogFolder.toast}/Compact toast/Example',
      name.replaceFirst(': ', ' - '),
      toolbar: {
        'viewport': {'name': 'mobile'},
        'locale': {'name': 'th'},
      },
      catalog: [compact_toast.StratumToastHostComponent],
    );

    for (final (name, message, screen) in [
      ('Chat: link copied', 'คัดลอกลิงก์แล้ว', 'พี่แดง'),
      ('Gallery: picture copied', 'คัดลอกรูปแล้ว', 'อัลบั้มของฉัน'),
    ]) {
      await open(name);
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(message), findsOneWidget, reason: name);
      expect(find.text(screen), findsOneWidget, reason: name);
      if (name == 'Chat: link copied') {
        expect(find.text('shop.example/menu'), findsOneWidget);
      }
      expect(
        tester
            .widget<StratumToastPlainLook>(find.byType(StratumToastPlainLook))
            .notice
            .layout,
        StratumToastLayout.compact,
        reason: name,
      );
      expect(find.byIcon(PhosphorIconsRegular.x), findsNothing, reason: name);
      expect(tester.takeException(), isNull, reason: name);
      await _closeStory(tester);
    }

    await open('Files: copy, then its outcome');
    expect(find.text('กำลังคัดลอก'), findsOneWidget);
    expect(find.text('ไฟล์ของฉัน'), findsOneWidget);
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('คัดลอกแล้ว'), findsOneWidget);
    expect(find.byIcon(PhosphorIconsFill.checkCircle), findsOneWidget);
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
    expect(tester.takeException(), isNull);
    await _closeStory(tester);
  });

  testWidgets('the Compact toast Keyboard and focus scenario lists the swipe '
      'alternative of a busy notice', (tester) async {
    await openAccessibilityScenario<StratumToastHost>(
      tester,
      compact_toast.StratumToastHostComponent,
      StoryNames.keyboardAndFocus,
    );

    expect(
      find.text(
        'Swipe a busy notice away: press its close button, or Esc while '
        'focus is inside it',
      ),
      findsOneWidget,
    );
    await _closeStory(tester);
  });

  testWidgets('the Compact toast Playground and Reduced motion scenario show '
      'a few words by default', (tester) async {
    await openStory<StratumToastHost>(
      tester,
      '${CatalogFolder.toast}/Compact toast/Playground',
      catalog: [compact_toast.StratumToastHostComponent],
    );
    await _showToast(tester);
    // The preset's name is on the page too.
    final copied = find.descendant(
      of: find.byType(StratumToastPlainLook),
      matching: find.text('Copied'),
    );
    expect(copied, findsOneWidget);
    await _closeStory(tester);

    await openAccessibilityScenario<StratumToastHost>(
      tester,
      compact_toast.StratumToastHostComponent,
      StoryNames.reducedMotion,
    );
    await tester.tap(find.text('Show a notice'));
    await _pumpNoticeIn(tester);
    expect(copied, findsOneWidget);
    await _closeStory(tester);
  });

  testWidgets('the Compact toast High contrast states hug their text', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumToastPlainLook>(
      tester,
      compact_toast.StratumToastHostComponent,
      StoryNames.highContrast,
    );

    final looks = find.byType(StratumToastPlainLook);
    expect(looks, findsNWidgets(5));
    for (var index = 0; index < 5; index++) {
      final look = looks.at(index);
      final message = find.descendant(of: look, matching: find.byType(Text));
      // The icon, the gaps, the padding, and a busy pill's close button.
      expect(
        tester.getSize(look).width - tester.getSize(message).width,
        lessThan(_pillChromeLimit),
        reason: tester.widget<Text>(message).data,
      );
    }
    await _closeStory(tester);
  });

  testWidgets('the Variants close button reports close '
      'called', (tester) async {
    await openStory<StratumToastPlainLook>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );
    expect(find.text('close called'), findsNothing);

    await tester.ensureVisible(find.byIcon(PhosphorIconsRegular.x).first);
    await tester.tap(find.byIcon(PhosphorIconsRegular.x).first);
    await tester.pump();
    expect(find.text('close called'), findsOneWidget);
  });

  testWidgets('the Toast Keyboard and focus scenario numbers the trigger and '
      'lists the swipe alternative', (tester) async {
    await openAccessibilityScenario<StratumToastHost>(
      tester,
      StratumToastHostComponent,
      StoryNames.keyboardAndFocus,
    );

    expect(find.text('1'), findsOneWidget);
    expect(
      find.text(
        'Swipe a notice away: press its close button, or Esc while focus is '
        'inside it',
      ),
      findsOneWidget,
    );
    await _closeStory(tester);
  });

  testWidgets('the Toast Reduced motion scenario shows a notice that reads '
      'reduced motion, and prints the notice\'s own move and size', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumToastHost>(
      tester,
      StratumToastHostComponent,
      StoryNames.reducedMotion,
    );
    expect(find.text(_message), findsNothing);

    await tester.tap(find.text('Show a notice'));
    await _pumpNoticeIn(tester);

    expect(find.text(_message), findsOneWidget);
    expect(tester.element(find.text(_message)).reducesMotion, isTrue);
    expect(find.text('Trigger it to read the first frame'), findsNothing);
    expect(firstFrameMove(tester), greaterThan(0));
    expect(tester.takeException(), isNull);
    await _closeStory(tester);
  });

  testWidgets('the Toast Text scale scenario draws its notice at twice the '
      'text scale, wider than zero', (tester) async {
    await openAccessibilityScenario<StratumToastHost>(
      tester,
      StratumToastHostComponent,
      StoryNames.textScale,
    );

    await tester.tap(find.text('Show toast').last);
    await _showNotice(tester);

    final notice = tester.element(find.text(_message));
    expect(MediaQuery.textScalerOf(notice).scale(10), 20);
    expect(tester.getSize(find.text(_message)).width, greaterThan(0));
    await _closeStory(tester);
  });

  testWidgets('the Toast Right to left scenario draws its notice right to '
      'left', (tester) async {
    await openAccessibilityScenario<StratumToastHost>(
      tester,
      StratumToastHostComponent,
      StoryNames.rightToLeft,
    );

    await tester.tap(find.text('Show toast').last);
    await _showNotice(tester);

    final notice = tester.element(find.text(_message));
    expect(Directionality.of(notice), TextDirection.rtl);
    expect(MediaQuery.textScalerOf(notice).scale(10), 10);
    await _closeStory(tester);
  });

  testWidgets('the Toast High contrast scenario shows the four kinds and a '
      'busy notice, each with its cue', (tester) async {
    await openAccessibilityScenario<StratumToastPlainLook>(
      tester,
      StratumToastHostComponent,
      StoryNames.highContrast,
    );

    expect(find.byType(StratumToastPlainLook), findsNWidgets(5));
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    expect(find.text('Uploading the file'), findsOneWidget);
    for (final label in [
      'Info · A letter i in a circle',
      'Error · An exclamation mark in a circle',
      'Warning · An exclamation mark in a triangle',
      'Success · A check mark in a circle',
      'Busy · A spinner in place of the icon, and the loading label a screen '
          'reader reads',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await _closeStory(tester);
  });
}
