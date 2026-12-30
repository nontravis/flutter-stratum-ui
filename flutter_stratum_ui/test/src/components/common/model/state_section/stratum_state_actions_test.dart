import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_test/flutter_test.dart';

void _noop() {}

void main() {
  const retry = StratumFeedbackAction(label: 'Retry', onPressed: _noop);
  const back = StratumFeedbackAction(label: 'Go back', onPressed: _noop);

  test('an action set holds buttons with a position, or one widget', () {
    const buttons = StratumStateActions.buttons(
      primary: retry,
      tertiary: back,
      position: StratumBottomActionsPosition.end,
    );
    const slot = StratumStateActions.slot(SizedBox());

    expect(
      buttons,
      isA<StratumStateButtons>()
          .having((it) => it.primary, 'primary', retry)
          .having((it) => it.secondary, 'secondary', isNull)
          .having((it) => it.tertiary, 'tertiary', back)
          .having(
            (it) => it.position,
            'position',
            StratumBottomActionsPosition.end,
          ),
    );
    expect(
      slot,
      isA<StratumStateSlot>().having(
        (it) => it.child,
        'child',
        isA<SizedBox>(),
      ),
    );
  });

  test('leaves the position null when none is set', () {
    const buttons = StratumStateActions.buttons(primary: retry);

    expect(
      buttons,
      isA<StratumStateButtons>().having(
        (it) => it.position,
        'position',
        isNull,
      ),
    );
  });
}
