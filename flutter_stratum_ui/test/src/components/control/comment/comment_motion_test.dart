import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment_form.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comments_block.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const double _hostWidth = 560;
const Duration _slow = Duration(milliseconds: 400);

final StratumThemeData _theme = motionTheme(slow: _slow);

StratumCommentData _comment(String id, String author) => StratumCommentData(
  id: id,
  author: author,
  body: 'A comment by $author.',
  time: DateTime(2026, 2, 19, 7, 37),
);

/// A chat curve the theme accepts that runs below 0 and above 1.
const StratumCurve _overshoot = StratumCubicCurve(0.68, -0.6, 0.32, 1.6);

Widget _host(Widget child, {StratumThemeData? theme}) => themedHost(
  Overlay.wrap(
    child: SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: _hostWidth, child: child),
      ),
    ),
  ),
  theme: theme ?? _theme,
);

Widget _block(List<StratumCommentData> comments) =>
    _host(StratumCommentsBlock(comments: comments, form: const SizedBox()));

double _opacityOf(WidgetTester tester, String text) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
    )
    .opacity;

/// What the opacity is [elapsed] into a motion on the theme's chat curve.
double _onChatCurve(Duration elapsed) => _theme.animation.chat.transform(
  elapsed.inMicroseconds / _slow.inMicroseconds,
);

void main() {
  late List<StratumCommentData> thread;

  setUp(() => thread = [_comment('kristin', 'Kristin Watson')]);

  group('a new comment', () {
    testWidgets('fades in on the chat curve over the slow duration', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_block(thread));
      await tester.pumpWidget(_block([...thread, _comment('new', 'Ann Lee')]));
      await tester.pump();

      const quarter = Duration(milliseconds: 100);
      await tester.pump(quarter);
      expect(
        _opacityOf(tester, 'Ann Lee'),
        closeTo(_onChatCurve(quarter), 1e-6),
      );
      await tester.pump(quarter);
      final half = quarter * 2;
      expect(_opacityOf(tester, 'Ann Lee'), closeTo(_onChatCurve(half), 1e-6));
      expect(
        _opacityOf(tester, 'Ann Lee'),
        isNot(closeTo(Curves.easeInOutSine.transform(0.5), 0.05)),
        reason: 'a comment motion without a curve of its own is not the sine',
      );
      await tester.pump(_slow - half);
      expect(_opacityOf(tester, 'Ann Lee'), 1);
    });
  });

  group('an opening reply form', () {
    testWidgets('fades in on the chat curve over the slow duration', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumCommentForm(replyTo: 'Jane Cooper')),
      );

      const quarter = Duration(milliseconds: 100);
      await tester.pump(quarter);
      final form = find.byType(StratumCommentForm);
      double opacity() => tester
          .widgetList<Opacity>(
            find.descendant(of: form, matching: find.byType(Opacity)),
          )
          .map((fade) => fade.opacity)
          .reduce((a, b) => a < b ? a : b);
      expect(opacity(), closeTo(_onChatCurve(quarter), 1e-6));
      await tester.pump(quarter);
      expect(opacity(), closeTo(_onChatCurve(quarter * 2), 1e-6));
      expect(
        opacity(),
        isNot(closeTo(Curves.easeInOutSine.transform(0.5), 0.05)),
        reason: 'a comment motion without a curve of its own is not the sine',
      );
      await tester.pump(_slow);
      expect(opacity(), 1);
    });
  });
  group('a chat curve that leaves 0 to 1', () {
    final overshooting = motionTheme(slow: _slow, curves: {'chat': _overshoot});

    testWidgets('a new comment fades in without a build error', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget block(List<StratumCommentData> comments) => _host(
        StratumCommentsBlock(comments: comments, form: const SizedBox()),
        theme: overshooting,
      );
      await tester.pumpWidget(block(thread));
      await tester.pumpWidget(block([...thread, _comment('new', 'Ann Lee')]));
      await tester.pump();

      for (var step = 0; step < 8; step++) {
        await tester.pump(_slow ~/ 8);
        expect(tester.takeException(), isNull);
        expect(_opacityOf(tester, 'Ann Lee'), inInclusiveRange(0, 1));
      }
      expect(_opacityOf(tester, 'Ann Lee'), 1);
    });

    testWidgets('an opening reply form fades in without a build error', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumCommentForm(replyTo: 'Jane Cooper'),
          theme: overshooting,
        ),
      );

      for (var step = 0; step < 8; step++) {
        await tester.pump(_slow ~/ 8);
        expect(tester.takeException(), isNull);
      }
      final form = find.byType(StratumCommentForm);
      final fades = tester.widgetList<Opacity>(
        find.descendant(of: form, matching: find.byType(Opacity)),
      );
      expect(fades.map((fade) => fade.opacity), everyElement(1));
    });
  });
}
