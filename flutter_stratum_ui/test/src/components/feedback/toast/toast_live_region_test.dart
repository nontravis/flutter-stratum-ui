import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

// How a screen reader hears a notice on Android, which deprecates the
// announcements every other platform gets.

const _solid = StratumToastPlacement.solid(StratumToastEdge.top);

/// The name of the page's own focus node, which holds focus from the start.
const _pageFocus = 'page';
const _android = TargetPlatformVariant({TargetPlatform.android});

Widget _app(void Function(BuildContext) show, {StratumToastBuilder? builder}) =>
    MaterialApp(
      builder: (context, child) => StratumThemeApplication(
        themes: StratumThemeSet(light: fakeTheme),
        themeMode: ThemeMode.light,
        child: StratumToastHost(builder: builder, child: child!),
      ),
      home: Scaffold(
        body: Focus(
          autofocus: true,
          debugLabel: _pageFocus,
          child: Center(
            child: Builder(
              builder: (c) =>
                  TextButton(onPressed: () => show(c), child: const Text('go')),
            ),
          ),
        ),
      ),
    );

/// Runs long enough for any motion of a notice to end.
Future<void> _runMotion(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The labels of every live region under [node], itself included.
List<String> _liveLabels(SemanticsNode node) {
  final data = node.getSemanticsData();
  final labels = [if (data.flagsCollection.isLiveRegion) data.label];
  node.visitChildren((child) {
    labels.addAll(_liveLabels(child));
    return true;
  });
  return labels;
}

/// How many nodes under [node], itself included, a screen reader reads as
/// [label].
int _nodesLabeled(SemanticsNode node, String label) {
  var count = node.getSemanticsData().label == label ? 1 : 0;
  node.visitChildren((child) {
    count += _nodesLabeled(child, label);
    return true;
  });
  return count;
}

SemanticsNode _root(WidgetTester tester) =>
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!;

/// Records the label of each live region as it enters the semantics tree.
List<String> _heardRecorder(WidgetTester tester) {
  final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;
  final heard = <String>[];
  var live = <String>[];
  void look() {
    final now = _liveLabels(_root(tester));
    heard.addAll(now.where((label) => !live.contains(label)));
    live = now;
  }

  owner.addListener(look);
  addTearDown(() => owner.removeListener(look));
  return heard;
}

/// Records every message a deprecated announcement sends.
List<Object?> _announceRecorder(WidgetTester tester) {
  final messenger = tester.binding.defaultBinaryMessenger;
  final sent = <Object?>[];
  messenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      if ((message! as Map)['type'] == 'announce') sent.add(message);
      return null;
    },
  );
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return sent;
}

void main() {
  final looks = <String, StratumToastBuilder?>{
    'the Figma look': null,
    "an app's own look": (_, notice) => Text(notice.message),
  };
  for (final placement in const [null, _solid]) {
    final where = placement == null ? 'float' : 'solid';

    for (final MapEntry(key: look, value: builder) in looks.entries) {
      testWidgets('screen reader: Android reads a notice and its update once '
          'each from a live region and keeps focus: $look, $where', (
        tester,
      ) async {
        late StratumToastController controller;
        await tester.pumpWidget(
          _app(
            (c) => controller = c.showToast(
              message: 'Uploading',
              title: 'Report',
              kind: FeedbackState.info,
              placement: placement,
              isBusy: true,
            ),
            builder: builder,
          ),
        );
        final heard = _heardRecorder(tester);
        final announced = _announceRecorder(tester);
        String? focused() => FocusManager.instance.primaryFocus?.debugLabel;
        expect(focused(), _pageFocus);

        await tester.tap(find.text('go'));
        await _runMotion(tester);
        expect(heard, ['Information, Report, Uploading']);
        expect(
          _nodesLabeled(_root(tester), 'Information, Report, Uploading'),
          0,
          reason: 'no second node to swipe to',
        );

        heard.clear();
        controller.update(message: 'Uploaded', kind: FeedbackState.positive);
        await _runMotion(tester);
        expect(heard, ['Success, Uploaded']);
        expect(_nodesLabeled(_root(tester), 'Success, Uploaded'), 0);
        expect(announced, isEmpty);
        expect(focused(), _pageFocus);
      }, variant: _android);
    }
  }

  testWidgets('screen reader: Android reads every notice of one frame, and '
      'nothing for an update of the look alone', (tester) async {
    late StratumToastController last;
    await tester.pumpWidget(
      _app((c) {
        c.showToast(message: 'one');
        last = c.showToast(message: 'two');
      }),
    );
    final heard = _heardRecorder(tester);

    await tester.tap(find.text('go'));
    await _runMotion(tester);
    expect(heard, unorderedEquals(['one', 'two']));

    heard.clear();
    last.update(message: 'two', accent: StratumFeedbackAccent.strong);
    await _runMotion(tester);
    expect(heard, isEmpty);
  }, variant: _android);

  testWidgets('screen reader: Android reads a notice shown over an open '
      'dialog', (tester) async {
    await tester.pumpWidget(
      _app((c) {
        showDialog<void>(
          context: c,
          builder: (dialog) => TextButton(
            onPressed: () => dialog.showToast(message: 'Saved'),
            child: const Text('save'),
          ),
        );
      }),
    );
    await tester.tap(find.text('go'));
    await _runMotion(tester);
    final heard = _heardRecorder(tester);

    await tester.tap(find.text('save'));
    await _runMotion(tester);

    expect(heard, ['Saved']);
  }, variant: _android);

  testWidgets('screen reader: Android reads a notice of a host inside a page '
      'while a dialog covers that page', (tester) async {
    late StratumToastController controller;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: StratumToastHost(child: child!),
        ),
        home: Scaffold(
          body: StratumToastHost(
            child: Center(
              child: Builder(
                builder: (c) => TextButton(
                  onPressed: () {
                    controller = c.showToast(
                      message: 'Uploading',
                      isBusy: true,
                    );
                    showDialog<void>(
                      context: c,
                      builder: (_) => const Text('dialog'),
                    );
                  },
                  child: const Text('go'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await _runMotion(tester);
    final heard = _heardRecorder(tester);

    controller.update(message: 'Uploaded');
    await _runMotion(tester);

    expect(heard, ['Uploaded']);
  }, variant: _android);
}
