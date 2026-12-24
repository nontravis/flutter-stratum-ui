import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';

void _noop() {}

void main() {
  test('StratumToastNotice has value equality and copyWith', () {
    StratumToastNotice notice({String message = 'Hi'}) => StratumToastNotice(
      message: message,
      kind: FeedbackState.info,
      accent: StratumFeedbackAccent.light,
      layout: StratumToastLayout.card,
      size: WidgetSize.medium,
      placement: const StratumToastPlacement.solid(StratumToastEdge.bottom),
      insets: EdgeInsets.zero,
      pageSnack: null,
      customStyle: null,
      close: _noop,
      closeLabel: 'Close',
      kindLabel: 'Info',
    );
    final a = notice();
    final b = notice();
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    final c = a.copyWith(message: 'Bye');
    expect(c.message, 'Bye');
    expect(c.kind, a.kind);
  });

  test('two notices that differ only in isBusy are unequal', () {
    const notice = StratumToastNotice(
      message: 'Hi',
      kind: null,
      accent: StratumFeedbackAccent.light,
      layout: StratumToastLayout.card,
      size: WidgetSize.medium,
      placement: StratumToastPlacement.solid(StratumToastEdge.bottom),
      insets: EdgeInsets.zero,
      pageSnack: null,
      customStyle: null,
      close: _noop,
      closeLabel: 'Close',
      kindLabel: null,
    );

    expect(notice.isBusy, isFalse);
    expect(notice.copyWith(isBusy: true), isNot(notice));
  });

  group('an empty text asserts in debug builds', () {
    StratumToastNotice notice({
      required String message,
      required String closeLabel,
      required String kindLabel,
    }) => StratumToastNotice(
      message: message,
      kind: FeedbackState.info,
      accent: StratumFeedbackAccent.light,
      layout: StratumToastLayout.card,
      size: WidgetSize.medium,
      placement: const StratumToastPlacement.solid(StratumToastEdge.bottom),
      insets: EdgeInsets.zero,
      pageSnack: null,
      customStyle: null,
      close: _noop,
      closeLabel: closeLabel,
      kindLabel: kindLabel,
    );

    // Read at run time so no const evaluation folds the assert away.
    final empty = ''.trim();

    test('message', () {
      expect(
        () => notice(message: empty, closeLabel: 'Close', kindLabel: 'Info'),
        throwsAssertionNaming('message'),
      );
    });

    test('closeLabel', () {
      expect(
        () => notice(message: 'Hi', closeLabel: empty, kindLabel: 'Info'),
        throwsAssertionNaming('closeLabel'),
      );
    });

    test('kindLabel', () {
      expect(
        () => notice(message: 'Hi', closeLabel: 'Close', kindLabel: empty),
        throwsAssertionNaming('kindLabel'),
      );
    });
  });
}
