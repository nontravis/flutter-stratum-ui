import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_status.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/display/steps.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';
import '../support/variant_cells.dart';

final _page = stories.StratumStepsComponent;

Future<void> _openGallery(WidgetTester tester) => openScenario<StratumSteps>(
  tester,
  '${_page.fullPath}/${StoryNames.example}',
  figmaExamplesScenarioName,
  catalog: [_page],
);

const _completed = StratumStepStatus.completed;
const _current = StratumStepStatus.current;
const _incomplete = StratumStepStatus.incomplete;

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await _openGallery(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      [
        'Bring an idea to life',
        'A food order on its way',
        'Put a work on sale',
        'Set up a new workspace',
        'A campaign with a wrong address',
        'Verify an account',
        'Track a parcel',
        'A payment that needs a look',
      ],
    );
    // The loading step spins without end, so the tree goes before the test.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each list draws the states Figma draws', (tester) async {
    await _openGallery(tester);

    final lists = tester
        .widgetList<StratumSteps>(find.byType(StratumSteps))
        .toList();
    expect(
      [
        for (final list in lists) [for (final step in list.steps) step.status],
      ],
      [
        [_current, _incomplete, _incomplete],
        [_completed, _completed, _current, _incomplete],
        [_completed, _current, _incomplete, _incomplete],
        [_completed, _completed, _current, _incomplete, _incomplete],
        [_completed, _completed, _current, _incomplete],
        [_completed, _current, _incomplete],
        [_completed, _current, _incomplete, _incomplete],
        [_completed, _current, _incomplete],
      ],
    );
    final steps = [for (final list in lists) ...list.steps];
    expect(steps.where((step) => step.loading), hasLength(1));
    expect(
      steps.where((step) => step.feedbackState == FeedbackState.negative),
      hasLength(1),
    );
    expect(
      steps.where((step) => step.feedbackState == FeedbackState.warning),
      hasLength(1),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each list draws its own marks and flags its own step', (
    tester,
  ) async {
    await _openGallery(tester);

    final lists = tester
        .widgetList<StratumSteps>(find.byType(StratumSteps))
        .toList();
    expect(
      [
        for (final list in lists)
          (
            list.style?.name,
            list.colored,
            [
              for (final step in list.steps)
                if (step.icon case final Icon icon) icon.icon,
            ].join(' '),
          ),
      ],
      [
        ('number', true, ''),
        (
          'icon',
          true,
          [
            PhosphorIconsFill.checkCircle,
            PhosphorIconsFill.checkCircle,
            PhosphorIconsRegular.truck,
            PhosphorIconsRegular.forkKnife,
          ].join(' '),
        ),
        (
          'icon',
          false,
          [
            PhosphorIconsRegular.checkCircle,
            PhosphorIconsRegular.hammer,
            PhosphorIconsRegular.sealCheck,
            PhosphorIconsRegular.coinVertical,
          ].join(' '),
        ),
        (
          'icon',
          false,
          [
            PhosphorIconsFill.users,
            PhosphorIconsFill.deviceMobile,
            PhosphorIconsRegular.googleChromeLogo,
            PhosphorIconsRegular.files,
            PhosphorIconsRegular.filePlus,
          ].join(' '),
        ),
        ('dot', true, ''),
        ('number', true, ''),
        ('dot', true, ''),
        (
          'icon',
          true,
          [
            PhosphorIconsFill.shoppingCart,
            PhosphorIconsRegular.creditCard,
            PhosphorIconsRegular.receipt,
          ].join(' '),
        ),
      ],
    );
    final steps = [for (final list in lists) ...list.steps];
    expect(
      [
        for (final step in steps)
          if (step.loading) '${step.title}: loading',
        for (final step in steps)
          if (step.feedbackState case final state?)
            '${step.title}: ${state.name}',
      ],
      ['Check your ID: loading', 'Recipients: negative', 'Payment: warning'],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Variants cell names its Figma variant and draws it', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells.map((cell) => cell.caption), [
      '🕶️ style=NUMBER, 📐 size=LARGE, 🔢 step=3 · 56561:14940',
      '🕶️ style=ICON, 📐 size=LARGE, 🔢 step=3 · 56561:14946',
      '🕶️ style=ICON, 📐 size=MEDIUM, 🔢 step=3 · 56561:14952',
      '🕶️ style=DOT, 📐 size=MEDIUM, 🔢 step=3 · 56561:14958',
      '🕶️ style=DOT, 📐 size=SMALL, 🔢 step=3 · 56561:14964',
      '🕶️ style=ICON, 📐 size=SMALL, 🔢 step=3 · 56561:14970',
      '🕶️ style=NUMBERS, 📐 size=LARGE, 🔢 step=3 · 56555:12601',
      '🕶️ style=ICONS, 📐 size=LARGE, 🔢 step=3 · 56561:12747',
      '🕶️ style=ICONS, 📐 size=MEDIUM, 🔢 step=3 · 56561:13474',
      '🕶️ style=DOTS, 📐 size=MEDIUM, 🔢 step=3 · 56561:13468',
      '🕶️ style=DOTS, 📐 size=SMALL, 🔢 step=3 · 56561:14156',
      '🕶️ style=ICONS, 📐 size=SMALL, 🔢 step=3 · 56561:14162',
    ]);

    for (final (index, cell) in cells.indexed) {
      final steps = inCell(cell, find.byType(StratumSteps));
      expect(
        tester.getSize(steps).width,
        index < 6 ? 540 : 280,
        reason: cell.caption,
      );
      expect(
        inCell(cell, find.text('Step title')),
        findsNWidgets(3),
        reason: cell.caption,
      );
      expect(
        inCell(cell, find.text('Step description')),
        findsNWidgets(3),
        reason: cell.caption,
      );
      final named = variantValues(cell);
      final drawn = tester.widget<StratumSteps>(steps);
      expect(
        drawn.size?.name.toUpperCase(),
        named['size'],
        reason: cell.caption,
      );
      // A vertical set names its styles in the plural.
      final plural = drawn.axis == Axis.vertical ? 'S' : '';
      expect(
        '${drawn.style?.name.toUpperCase()}$plural',
        named['style'],
        reason: cell.caption,
      );
      expect(
        tester.widget<StratumSteps>(steps).steps.map((step) => step.status),
        [_current, _incomplete, _incomplete],
        reason: cell.caption,
      );
      if (cell.caption.contains('style=ICON')) {
        expect(
          inCell(cell, find.byIcon(PhosphorIconsRegular.chatCircleText)),
          findsNWidgets(3),
          reason: cell.caption,
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
  });
}
