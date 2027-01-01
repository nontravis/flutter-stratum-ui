import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/inline_toast.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumToastPlainLook>(tester, StratumToastHostComponent);

    expect(captionsOf(tester), [
      'Reminders cannot be shown',
      'A contract link was copied',
      'New recommendations',
      'A group was created',
      'A canvas loads',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a close button and an action each close their notice, which '
      'Show again brings back', (tester) async {
    await openGallery<StratumToastPlainLook>(tester, StratumToastHostComponent);
    final looks = find.byType(StratumToastPlainLook);
    final showAgain = find.widgetWithText(StratumButton, 'Show again');

    await press(tester, find.bySemanticsLabel('Close'));
    expect(looks, findsNWidgets(4));
    await press(tester, showAgain);
    expect(looks, findsNWidgets(5));

    await press(tester, find.widgetWithText(StratumButton, 'Undo'));
    expect(find.text('Undo called'), findsOneWidget);
    expect(looks, findsNWidgets(4));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Figma example draws the look Figma draws', (tester) async {
    await openGallery<StratumToastPlainLook>(tester, StratumToastHostComponent);

    expect(
      [
        for (final each in tester.widgetList<StratumToastPlainLook>(
          find.byType(StratumToastPlainLook),
        ))
          _toastLookOf(each.notice),
      ],
      [
        'negative strong inline large null null',
        'positive medium inline large null null',
        'null light inline large null null',
        'info strong inline large null ghost',
        'positive light inline large null null',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the loading spinner draws in the secondary icon color', (
    tester,
  ) async {
    await openGallery<StratumToastPlainLook>(tester, StratumToastHostComponent);

    final spinner = find.byType(StratumSpinnerIndeterminate);
    final arc = tester.widget<CircularProgressIndicator>(
      find.descendant(
        of: spinner,
        matching: find.byType(CircularProgressIndicator),
      ),
    );
    expect(
      arc.valueColor?.value,
      tester.element(spinner).theme.color.icon.defaults.secondary,
    );
    await tester.pumpWidget(const SizedBox());
  });
}

/// The look of [notice], its button styles last.
String _toastLookOf(StratumToastNotice notice) =>
    '${notice.kind?.name} ${notice.accent.name} ${notice.layout.name} '
    '${notice.size.name} ${notice.primaryButton?.style?.name} '
    '${notice.secondaryButton?.style?.name}';
