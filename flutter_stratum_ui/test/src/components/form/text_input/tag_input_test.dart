import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _parentWidth = 300.0;
const _label = 'Emails';
const _placeholder = 'Add emails';
const _heightTolerance = 0.5;

Widget _host(Widget child) =>
    themedHost(SizedBox(width: _parentWidth, child: child));

Widget _field({
  List<String> value = const [],
  StratumFieldStyle style = StratumFieldStyle.outline,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  String? placeholder,
  String? errorText,
  ValueChanged<List<String>>? onChanged,
}) => _host(
  StratumTagInput(
    label: _label,
    value: value,
    style: style,
    size: size,
    customWidth: customWidth,
    customHeight: customHeight,
    placeholder: placeholder,
    errorText: errorText,
    onChanged: onChanged ?? (_) {},
  ),
);

Finder get _subject => find.byType(StratumTagInput);

/// The box the field draws: the first container under it.
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

Finder get _tags => find.byType(StratumTag);

Finder get _input =>
    find.descendant(of: _subject, matching: find.byType(EditableText));

List<String> get _tagLabels => [
  for (final tag in _tags.evaluate()) (tag.widget as StratumTag).label,
];

void main() {
  group('StratumTagInput box', () {
    for (final style in StratumFieldStyle.values) {
      for (final (size, height) in [
        (WidgetSize.large, 48.0),
        (WidgetSize.medium, 40.0),
        (WidgetSize.small, 32.0),
      ]) {
        testWidgets("box draws each step's one-row height: ${style.name} "
            '${size.name} is $height px high', (tester) async {
          await tester.pumpWidget(_field(style: style, size: size));

          expect(
            tester.getSize(_box).height,
            closeTo(height, _heightTolerance),
          );
        });
      }
    }

    testWidgets('field fills its parent width unless a custom width is set', (
      tester,
    ) async {
      await tester.pumpWidget(_field(size: WidgetSize.medium));
      expect(
        tester.getSize(_box).width,
        closeTo(_parentWidth, _heightTolerance),
      );

      await tester.pumpWidget(
        _field(size: WidgetSize.medium, customWidth: 200),
      );
      expect(tester.getSize(_box).width, closeTo(200, _heightTolerance));
    });

    testWidgets('custom height sets the one-row box and picks the inner '
        'step', (tester) async {
      await tester.pumpWidget(
        _field(value: const ['anna'], size: WidgetSize.large, customHeight: 36),
      );

      expect(tester.getSize(_box).height, closeTo(36, _heightTolerance));
      expect(tester.getSize(_tags).height, 16);
    });

    testWidgets('custom height of 44 on a large field gives a medium tag', (
      tester,
    ) async {
      await tester.pumpWidget(
        _field(value: const ['anna'], size: WidgetSize.large, customHeight: 44),
      );

      expect(tester.getSize(_box).height, closeTo(44, _heightTolerance));
      expect(
        tester.getSize(_tags).height,
        StratumTagMetrics.of(WidgetSize.medium).height,
      );
    });

    testWidgets('custom height at the minimum draws a box of that height', (
      tester,
    ) async {
      await tester.pumpWidget(
        _field(value: const ['anna'], size: WidgetSize.large, customHeight: 24),
      );

      expect(tester.getSize(_box).height, closeTo(24, _heightTolerance));
    });

    test('custom height under the minimum asserts', () {
      expect(
        () => StratumTagInput(label: _label, customHeight: 23),
        throwsAssertionError,
      );
    });
  });

  group('StratumTagInput content', () {
    testWidgets('contrast and labels: the tags, their remove buttons, the '
        'item buttons, and the helper text pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          ColoredBox(
            color: fakeTheme.color.background.defaults.normal,
            child: Overlay.wrap(
              child: Center(
                child: SizedBox(
                  width: _parentWidth,
                  child: StratumTagInput(
                    label: _label,
                    value: const ['anna@example.com', 'bob@example.com'],
                    helperText: 'Press Enter after each address',
                    leftItem: StratumTextInputLeftItem.icon(
                      icon: Icons.search,
                      semanticLabel: 'Search',
                      onPressed: () {},
                    ),
                    rightItem: StratumTextInputRightItem.button(
                      label: 'Add',
                      onPressed: () {},
                    ),
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(StratumBadgeCloseButton), findsNWidgets(2));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('tags draw in list order then the input, a repeated value '
        'twice', (tester) async {
      await tester.pumpWidget(_field(value: const ['a', 'b', 'a']));

      expect(_tagLabels, ['a', 'b', 'a']);
      final lastTag = tester.getRect(_tags.last);
      expect(tester.getTopLeft(_input).dx, greaterThanOrEqualTo(lastTag.right));
      expect(
        tester.getRect(_tags.at(0)).right,
        lessThan(tester.getRect(_tags.at(1)).left),
      );
      expect(
        tester.getRect(_tags.at(1)).right,
        lessThan(tester.getRect(_tags.at(2)).left),
      );
    });

    for (final (size, step) in [
      (WidgetSize.large, WidgetSize.medium),
      (WidgetSize.medium, WidgetSize.medium),
      (WidgetSize.small, WidgetSize.small),
    ]) {
      testWidgets('large and medium draw medium shaded tags with a remove '
          'button, small draws small tags: ${size.name}', (tester) async {
        await tester.pumpWidget(_field(value: const ['a', 'b'], size: size));

        for (final element in _tags.evaluate()) {
          final tag = element.widget as StratumTag;
          expect(tag.size, step);
          expect(tag.variant, StratumTagVariant.shaded);
        }
        expect(
          find.descendant(
            of: _tags,
            matching: find.byType(StratumBadgeCloseButton),
          ),
          findsNWidgets(2),
        );
        expect(
          tester.getSize(_tags.first).height,
          step == WidgetSize.small ? 16 : 24,
        );
      });
    }

    testWidgets('a remove button hands the list without its tag to the app', (
      tester,
    ) async {
      final calls = <List<String>>[];
      await tester.pumpWidget(
        _field(value: const ['a', 'b', 'a'], onChanged: calls.add),
      );

      await tester.tap(
        find.descendant(
          of: _tags.at(2),
          matching: find.byType(StratumBadgeCloseButton),
        ),
      );
      await tester.pump();

      expect(calls, [
        ['a', 'b'],
      ]);
    });

    testWidgets('an error message gives the outline box its negative fill and '
        'border', (tester) async {
      await tester.pumpWidget(_field(errorText: 'Add at least one email'));

      final style = tester.widget<ContainerLayout>(_box).style!;
      expect(style.backgroundColor, fakeTheme.color.background.subtle.negative);
      expect(style.border!.top.color, fakeTheme.color.border.color.negative);
    });

    testWidgets('an empty value asserts with a message that names the field', (
      tester,
    ) async {
      await tester.pumpWidget(_field(value: const ['a', '']));

      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          contains('StratumTagInput value must not hold an empty string'),
        ),
      );
    });

    testWidgets('placeholder shows only with no tag and no typed text', (
      tester,
    ) async {
      await tester.pumpWidget(_field(placeholder: _placeholder));
      expect(find.text(_placeholder), findsOneWidget);

      await tester.enterText(_input, 'anna');
      await tester.pump();
      expect(find.text(_placeholder), findsNothing);

      await tester.enterText(_input, '');
      await tester.pump();
      expect(find.text(_placeholder), findsOneWidget);

      await tester.pumpWidget(
        _field(value: const ['anna'], placeholder: _placeholder),
      );
      expect(find.text(_placeholder), findsNothing);
    });
  });
}
