import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/address_text.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/address_text.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';
import '../support/variant_cells.dart';

final _page = stories.StratumAddressTextComponent;
final _catalog = [_page];

/// How opaque the copy button of [cell] is drawn.
double _buttonOpacity(WidgetTester tester, Finder cell) => tester
    .widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.descendant(
              of: cell,
              matching: find.byType(StratumIconButton),
            ),
            matching: find.byType(AnimatedOpacity),
          )
          // The nearest one is the button's own.
          .first,
    )
    .opacity;

void main() {
  testWidgets('the Variants story draws one captioned cell per Figma variant', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells, hasLength(16));
    expect({for (final cell in cells) cell.caption}, hasLength(16));
    expect(
      cells.first.caption,
      '📐 size=16, ⬒ layout=SHORT, 🚦 state=NORMAL · 40002796:62475',
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a hovered Variants cell shows its copy button with a mouse '
      'connected', (tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    final cells = await openFigmaCells(tester, _page);

    final rest = cells.firstWhere((cell) => cell.caption.contains('=NORMAL'));
    final hovered = cells.firstWhere(
      (cell) => cell.caption.contains('=HOVERED'),
    );
    expect(_buttonOpacity(tester, inCell(rest, find.byWidget(rest.child))), 0);
    expect(
      _buttonOpacity(tester, inCell(hovered, find.byWidget(hovered.child))),
      1,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Example gallery captions the Figma examples in Figma '
      'order', (tester) async {
    await openScenario<StratumAddressText>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: _catalog,
    );

    expect(
      [
        for (final example
            in tester
                .widget<ExampleGallery>(find.byType(ExampleGallery))
                .examples)
          example.caption,
      ],
      [
        'The same address with its button',
        'A wallet address in full',
        'A bank account to check in full',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the address with its button and the bank account are rows, the '
      'code at the end', (tester) async {
    await openScenario<StratumAddressText>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      // The Thai labels leave room for the code in the wide test font.
      toolbar: {
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );

    final codes = find.byType(StratumAddressText);
    for (final i in [0, 2]) {
      final row = tester.getRect(
        find.ancestor(of: codes.at(i), matching: find.byType(WrapLayout)),
      );
      final code = tester.getRect(codes.at(i));
      expect(
        tester
            .getSize(
              find.ancestor(of: codes.at(i), matching: find.byType(WrapLayout)),
            )
            .width,
        376,
        reason: 'example $i',
      );
      expect(code.right, closeTo(row.right, 0.01), reason: 'example $i');
      expect(code.left, greaterThan(row.left), reason: 'example $i');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows a refused copy in words, and '
      'a copy in words with its check', (tester) async {
    await openAccessibilityScenario<StratumAddressText>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    expect(find.text('Copy failed'), findsOneWidget);
    expect(find.text('Copied'), findsOneWidget);
    expect(find.byIcon(PhosphorIconsLight.check), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion trigger shows the button it already holds', (
    tester,
  ) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    // ignore: invalid_use_of_internal_member, the trigger draws the body.
    await openAccessibilityScenario<AddressTextBody>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );
    final button = find.byType(StratumIconButton);
    final before = tester.state(button);

    await tester.tap(find.bySemanticsLabel('Point at the code'));
    await tester.pump();

    expect(tester.state(button), same(before));
    // ignore: invalid_use_of_internal_member, the trigger draws the body.
    expect(_buttonOpacity(tester, find.byType(AddressTextBody)), 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground takes no knob value the component refuses', (
    tester,
  ) async {
    await openStory<StratumAddressText>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'startLength': '-3', 'endLength': '0'},
      catalog: _catalog,
    );

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
