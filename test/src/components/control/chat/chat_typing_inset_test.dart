import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_typing_indicator.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chat_conversation_host.dart';

final Finder _box = find.byType(StratumFieldFrame);
final Finder _typing = find.byType(StratumChatTypingIndicator);

/// The radius of the composer box, `radius.md`.
double _radius(WidgetTester tester) =>
    StratumTheme.of(tester.element(_box)).radius.md;

Future<void> _showTyping(WidgetTester tester, TextDirection direction) async {
  await tester.pumpWidget(
    conversationHost(
      conversationView([message(1)], typingUsers: [anna]),
      direction: direction,
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

/// The WCAG contrast ratio of [a] on [b].
double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

/// The colors the typing text and its first dot draw in theme [name], as the
/// eye sees them over that theme's page.
Future<({Color text, Color dot, Color page})> _paintedIn(
  WidgetTester tester,
  String name,
) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    namedThemeHost(conversationView([message(1)], typingUsers: [anna]), name),
  );
  await tester.pump(const Duration(seconds: 1));
  final theme = StratumTheme.of(tester.element(_typing));
  final page = theme.color.background.defaults.normal;
  final text = tester.widget<Text>(find.text('Anna is typing')).style!.color!;
  final dot = tester
      .widget<ContainerLayout>(
        find.descendant(
          of: find.byKey(const ValueKey('typing-dot-0')),
          matching: find.byType(ContainerLayout),
        ),
      )
      .style!
      .backgroundColor!;
  return (
    text: Color.alphaBlend(text, page),
    dot: Color.alphaBlend(dot, page),
    page: page,
  );
}

void main() {
  group('the typing line sits at the composer inset', () {
    testWidgets('its text and dots draw in the secondary tone', (tester) async {
      await _showTyping(tester, TextDirection.ltr);
      final secondary = StratumTheme.of(tester.element(_typing))
          .color
          .text
          .defaults
          .secondary;

      final text = tester.widget<Text>(find.text('Anna is typing'));
      expect(text.style?.color, secondary);
      final dot = tester.widget<ContainerLayout>(
        find.descendant(
          of: find.byKey(const ValueKey('typing-dot-0')),
          matching: find.byType(ContainerLayout),
        ),
      );
      expect(dot.style?.backgroundColor, secondary);
    });

    testWidgets('its start is the box radius in from the start edge of the '
        'box', (tester) async {
      await _showTyping(tester, TextDirection.ltr);

      expect(
        tester.getTopLeft(_typing).dx - tester.getTopLeft(_box).dx,
        _radius(tester),
      );
    });

    testWidgets('right to left measures the same inset from the right', (
      tester,
    ) async {
      await _showTyping(tester, TextDirection.rtl);

      expect(
        tester.getTopRight(_box).dx - tester.getTopRight(_typing).dx,
        _radius(tester),
      );
    });
  });

  group('the typing line reads against the page', () {
    for (final name in ['dark', 'highContrastLight', 'highContrastDark']) {
      testWidgets('its text and dots keep 4.5:1 on the page in the $name '
          'theme', (tester) async {
        final painted = await _paintedIn(tester, name);

        expect(
          _contrast(painted.text, painted.page),
          greaterThanOrEqualTo(4.5),
          reason: '$name text',
        );
        expect(
          _contrast(painted.dot, painted.page),
          greaterThanOrEqualTo(4.5),
          reason: '$name dots',
        );
      });
    }

    // The Figma look: the light theme draws the secondary text tone, and no
    // code makes it stronger; the ratio is what the theme draws today, under
    // the 4.5:1 of text contrast.
    testWidgets('its text and dots keep their recorded 4.0:1 in the light '
        'theme, under the 4.5:1 of text contrast', (tester) async {
      final painted = await _paintedIn(tester, 'light');

      final text = _contrast(painted.text, painted.page);
      expect(text, closeTo(3.98, 0.01));
      expect(text, lessThan(4.5));
      expect(_contrast(painted.dot, painted.page), closeTo(3.98, 0.01));
    });
  });
}
