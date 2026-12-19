import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/back_forward_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumBackForwardButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Back forward button',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

const _styles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

void main() {
  test('the style knob lists only the three styles the Figma set draws', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'style');

    expect(knob, isA<EnumArg<StratumButtonStyle>>());
    expect((knob as EnumArg<StratumButtonStyle>).values, _styles);
  });

  testWidgets('a tap on each Playground part reports its own callback', (
    tester,
  ) async {
    await openStory<StratumBackForwardButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    final pair = tester.getRect(find.byType(StratumBackForwardButton));
    await tester.tapAt(pair.centerLeft + const Offset(12, 0));
    await tester.pump();
    expect(find.text('onPreviousPressed called'), findsOneWidget);
    await tester.tapAt(pair.centerRight - const Offset(12, 0));
    await tester.pump();
    expect(find.text('onNextPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style in the normal, hovered, '
      'and pressed states, and with each end blocked', (tester) async {
    await openStory<StratumBackForwardButton>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final buttons = tester.widgetList<StratumBackForwardButton>(
      find.byType(StratumBackForwardButton),
    );
    expect(
      {
        for (final button in buttons)
          (
            button.style,
            button.state,
            button.onPreviousPressed == null,
            button.onNextPressed == null,
          ),
      },
      {
        for (final style in _styles) ...[
          for (final state in [
            FullWidgetState.normal,
            FullWidgetState.hovered,
            FullWidgetState.pressed,
          ])
            (style, state, false, false),
          (style, FullWidgetState.normal, true, false),
          (style, FullWidgetState.normal, false, true),
        ],
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumBackForwardButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      "Outline · The left and right carets and each part's name",
      'Next blocked · Half opacity and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumBackForwardButton>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Rest the pointer on the button'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Scheduling - paging a calendar by month',
    'Retail - stepping through a product carousel',
    'Publishing - paging through a report',
  ];

  testWidgets('the Example scenarios block each end of the pair among them', (
    tester,
  ) async {
    final blocked = <String>{};
    for (final name in exampleScenarios) {
      await openScenario<StratumBackForwardButton>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );
      final button = tester.widget<StratumBackForwardButton>(
        find.byType(StratumBackForwardButton),
      );
      if (button.onPreviousPressed == null) blocked.add('previous');
      if (button.onNextPressed == null) blocked.add('next');
    }
    expect(blocked, {'previous', 'next'});
    await tester.pumpWidget(const SizedBox());
  });
}
