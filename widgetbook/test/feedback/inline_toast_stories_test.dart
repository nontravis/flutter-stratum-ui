import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_stack.dart'
    show ToastSliver;
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/inline_toast.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/toast_story_parts.dart'
    show toastExampleNotices;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_pages.dart';
import '../support/open_story.dart';

final _page = '${CatalogFolder.toast}/Inline toast';
final _playground = '$_page/Playground';

final _catalog = <Component>[StratumToastHostComponent];

const _message = 'A sample message to see how text wraps in a narrow space';

/// Taps the story's `Show toast` trigger and lets the notice animate in,
/// well inside its 4 s close time.
Future<void> _showToast(WidgetTester tester) async {
  await tester.tap(find.text('Show toast'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 1));
}

/// Closes the story so the open notice's close timer goes with it.
Future<void> _closeStory(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(noticeCloseTime);
}

void main() {
  test('one knob per host param and showToast param, as the Toast page '
      'holds them', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      [
        'child',
        'builder',
        'closeButtonLabel',
        'kindLabels',
        'focusShortcuts',
        'focusShortcutHint',
        'message',
        'title',
        'kind',
        'accent',
        'layout',
        'size',
        'primaryAction',
        'secondaryAction',
        'link',
        'placement',
        'customStyle',
      ],
    );
  });

  test('the Inline toast page sits in the Toast folder and draws the inline '
      'layout by default', () {
    expect(StratumToastHostComponent.path, CatalogFolder.toast);
    expect(StratumToastHostComponent.name, 'Inline toast');
    expect($Playground.args.layoutArg.value, StratumToastLayout.inline);
  });

  testWidgets('the Playground notice puts its title on the message row, and '
      'the layout knob switches it to the card', (tester) async {
    Future<bool> titleOnMessageRow(Map<String, String> knobs) async {
      await openStory<StratumToastHost>(
        tester,
        _playground,
        knobs: {'title': 'Title', ...knobs},
        catalog: _catalog,
      );
      await _showToast(tester);
      final sameRow =
          tester.getTopLeft(find.text('Title')).dy ==
          tester.getTopLeft(find.text(_message)).dy;
      await _closeStory(tester);
      return sameRow;
    }

    expect(await titleOnMessageRow({}), isTrue);
    expect(await titleOnMessageRow({'layout': 'card'}), isFalse);
  });

  testWidgets('the Inline toast Variants paint every kind at every accent as '
      'one row, and none disappears', (tester) async {
    final semantics = tester.ensureSemantics();
    await openStory<StratumToastPlainLook>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    final looks = tester.widgetList<StratumToastPlainLook>(
      find.byType(StratumToastPlainLook),
    );
    expect(looks, hasLength(31));
    expect(looks.map((look) => look.notice.layout).toSet(), {
      StratumToastLayout.inline,
    });
    expect({
      for (final look in looks)
        (look.notice.kind, look.notice.accent, look.notice.size),
    }, hasLength(30));
    expect(find.text('normal'), findsNWidgets(3));
    for (final kind in FeedbackState.values) {
      expect(find.text(kind.name), findsNWidgets(3), reason: kind.name);
    }
    for (final accent in StratumFeedbackAccent.values) {
      expect(find.text('accent ${accent.name}'), findsOneWidget);
    }
    expect(find.text('Message'), findsNWidgets(31));
    expect(find.text('normal small'), findsNWidgets(3));
    expect(find.text('info small'), findsNWidgets(3));
    for (final accent in StratumFeedbackAccent.values) {
      expect(find.text('accent ${accent.name} small'), findsOneWidget);
    }
    expect(find.text('stacked'), findsNWidgets(2));
    expect(find.byType(ToastSliver), findsNWidgets(2));
    expect(
      looks.where((look) => look.notice.size == WidgetSize.small),
      hasLength(15),
    );
    expect(find.text('View details'), findsNWidgets(31));
    expect(find.text('Not now'), findsNothing);

    await tester.pump(noticeCloseTime);

    expect(find.byType(StratumToastPlainLook), findsNWidgets(31));
    semantics.dispose();
  });

  testWidgets('every Inline toast story opens without an error', (
    tester,
  ) async {
    for (final story in StratumToastHostComponent.stories) {
      final path = '$_page/${story.name}';
      if (story.name == 'Variants') {
        await openStory<StratumToastPlainLook>(tester, path, catalog: _catalog);
      } else {
        await openStory<StratumToastHost>(tester, path, catalog: _catalog);
      }
      expect(tester.takeException(), isNull, reason: story.name);
    }
    await _closeStory(tester);
  });

  test('the Inline toast Accessibility story holds the nine scenarios', () {
    final story = StratumToastHostComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Inline toast Example scenario shows its notice as one '
      'row over its own screen', (tester) async {
    for (final MapEntry(key: name, value: text)
        in toastExampleNotices.entries) {
      await openScenario<StratumToastHost>(
        tester,
        '$_page/Example',
        name.replaceFirst(": ", " - "),
        toolbar: {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'en'},
        },
        catalog: _catalog,
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(text.en), findsOneWidget, reason: name);
      expect(
        tester
            .widget<StratumToastPlainLook>(find.byType(StratumToastPlainLook))
            .notice
            .layout,
        StratumToastLayout.inline,
        reason: name,
      );
      expect(tester.takeException(), isNull, reason: name);
      await _closeStory(tester);
    }
  });

  testWidgets('the Inline toast Playground shows the message in the notice', (
    tester,
  ) async {
    await openStory<StratumToastHost>(tester, _playground, catalog: _catalog);
    await _showToast(tester);

    expect(find.text(_message), findsOneWidget);
    await _closeStory(tester);
  });
}
