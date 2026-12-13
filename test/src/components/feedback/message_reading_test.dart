import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';

const _title = 'Sync stopped';
const _description = 'The last sync did not finish.';
const _retry = 'Retry';
const _dismiss = 'Dismiss';
const _learnMore = 'Learn more';
const _passedKind = 'Heads up';

void _noop() {}

typedef _AlertBuild = Widget Function({
  FeedbackState? kind,
  String? title,
  String? kindLabel,
  bool withControls,
});

typedef _CalloutBuild = Widget Function({String? title, bool withControls});

final Map<String, _AlertBuild> _alerts = {
  'alert': _alertOf(StratumAlert.new),
  'inline alert': _alertOf(StratumInlineAlert.new),
};

final Map<String, _CalloutBuild> _callouts = {
  'callout': _calloutOf(StratumCallout.new),
  'inline callout': _calloutOf(StratumInlineCallout.new),
};

/// The words each kind speaks, per language.
const Map<String, Map<FeedbackState, String>> _kindWords = {
  'en': {
    FeedbackState.info: 'Information',
    FeedbackState.negative: 'Error',
    FeedbackState.warning: 'Warning',
    FeedbackState.positive: 'Success',
  },
  'th': {
    FeedbackState.info: 'ข้อมูล',
    FeedbackState.negative: 'ข้อผิดพลาด',
    FeedbackState.warning: 'คำเตือน',
    FeedbackState.positive: 'สำเร็จ',
  },
};

_AlertBuild _alertOf(
  Widget Function({
    String? title,
    required String description,
    FeedbackState? feedbackState,
    String? kindLabel,
    StratumFeedbackAction? primaryAction,
    StratumFeedbackAction? secondaryAction,
    StratumFeedbackLink? link,
    VoidCallback? onClose,
  })
  make,
) =>
    ({kind, title, kindLabel, withControls = false}) => make(
      title: title,
      description: _description,
      feedbackState: kind,
      kindLabel: kindLabel,
      primaryAction: withControls ? _action(_retry) : null,
      secondaryAction: withControls ? _action(_dismiss) : null,
      link: withControls ? _link : null,
      onClose: withControls ? _noop : null,
    );

_CalloutBuild _calloutOf(
  Widget Function({
    String? title,
    required String description,
    StratumFeedbackAction? primaryAction,
    StratumFeedbackAction? secondaryAction,
    StratumFeedbackLink? link,
    VoidCallback? onClose,
  })
  make,
) =>
    ({title, withControls = false}) => make(
      title: title,
      description: _description,
      primaryAction: withControls ? _action(_retry) : null,
      secondaryAction: withControls ? _action(_dismiss) : null,
      link: withControls ? _link : null,
      onClose: withControls ? _noop : null,
    );

const _link = StratumFeedbackLink(
  label: _learnMore,
  onPressed: _noop,
  isExternal: false,
);

/// The order the controls read in: a block row reads the primary button, the
/// secondary button, the link, then the close button; an inline row reads the
/// link, the secondary button, the primary button, then the close button.
List<Object> _controlOrder({required bool isInline}) => [
  if (isInline) ...[
    contains(_learnMore),
    contains(_dismiss),
    contains(_retry),
  ] else ...[
    contains(_retry),
    contains(_dismiss),
    contains(_learnMore),
  ],
  'Close',
];

StratumFeedbackAction _action(String label) =>
    StratumFeedbackAction(label: label, onPressed: _noop);

Widget _host(Widget child, {String language = 'en'}) => themedHost(
  Localizations(
    locale: Locale(language),
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  ),
);

/// The nodes under [node] that read something, in reading order; a node
/// with no label of its own only wraps the ones it holds.
List<SemanticsNode> _readingNodes(SemanticsNode node) {
  final nodes = <SemanticsNode>[];
  node.visitChildren((child) {
    if (child.label.isNotEmpty) {
      nodes.add(child);
    } else {
      nodes.addAll(_readingNodes(child));
    }
    return true;
  });
  return nodes;
}

/// The root of the semantics tree.
SemanticsNode _root(WidgetTester tester) =>
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!;

/// The root's only child: a widget that reads as one group leaves no other
/// node beside it.
SemanticsNode _soleGroup(WidgetTester tester) {
  final root = _root(tester);
  expect(root.childrenCount, 1);
  late final SemanticsNode group;
  root.visitChildren((child) {
    group = child;
    return false;
  });
  return group;
}

void main() {
  group('alerts', () {
    for (final MapEntry(key: name, value: build) in _alerts.entries) {
      for (final MapEntry(key: language, value: words) in _kindWords.entries) {
        for (final MapEntry(key: kind, value: word) in words.entries) {
          testWidgets('screen reader: the label opens with the kind word, '
              'then the title and description, icon excluded: '
              '$name $language ${kind.name}', (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              _host(
                build(kind: kind, title: _title),
                language: language,
              ),
            );

            final nodes = _readingNodes(_root(tester));
            expect(nodes.map((node) => node.label), [
              '$word, $_title, $_description',
            ]);
            handle.dispose();
          });
        }
      }

      testWidgets('screen reader: no title leaves the kind word and the '
          'description: $name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(build()));

        expect(
          _readingNodes(_root(tester)).single.label,
          'Information, $_description',
        );
        handle.dispose();
      });

      testWidgets('a passed kind label replaces the built-in one: $name', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            build(
              kind: FeedbackState.warning,
              title: _title,
              kindLabel: _passedKind,
            ),
          ),
        );

        expect(
          _readingNodes(_root(tester)).single.label,
          '$_passedKind, $_title, $_description',
        );
        handle.dispose();
      });

      testWidgets('screen reader: the merged label leaves each action, the '
          'link, and the close button its own focusable node: $name', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(build(title: _title, withControls: true)),
        );

        final nodes = _readingNodes(_root(tester));
        expect(nodes.first.label, 'Information, $_title, $_description');
        expect(
          nodes.skip(1).map((node) => node.label),
          _controlOrder(isInline: name.startsWith('inline')),
        );
        for (final node in nodes.skip(1)) {
          expect(
            node.getSemanticsData().flagsCollection.isFocused,
            isNot(Tristate.none),
          );
        }
        handle.dispose();
      });
    }
  });

  group('callouts', () {
    for (final MapEntry(key: name, value: build) in _callouts.entries) {
      testWidgets('screen reader: one group reading the title then the '
          'description, icon excluded: $name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(build(title: _title)));

        final nodes = _readingNodes(_soleGroup(tester));
        expect(nodes.map((node) => node.label), [_title, _description]);
        handle.dispose();
      });

      testWidgets('screen reader: the group leaves each action and the '
          'close button its own node: $name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(build(title: _title, withControls: true)),
        );

        final nodes = _readingNodes(_soleGroup(tester));
        expect(nodes.map((node) => node.label), [
          _title,
          _description,
          ..._controlOrder(isInline: name.startsWith('inline')),
        ]);
        handle.dispose();
      });
    }
  });
}
