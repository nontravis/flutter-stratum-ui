import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';

/// How long a pushed route takes to open.
const _openDuration = Duration(milliseconds: 300);

/// One `announce` message sent on the accessibility channel.
typedef Announcement = ({String message, int? assertiveness});

/// A navigator with a first screen and a second screen the test pushes, a
/// slot on each for the widget under test, and a record of every
/// announcement sent.
///
/// The first frame counts as drawn, and the screen reader as one that takes
/// announcements, until a test says otherwise.
class AnnounceRig {
  new(this.tester) {
    final original = debugFirstFrameDrawn;
    debugFirstFrameDrawn = () => true;
    addTearDown(() => debugFirstFrameDrawn = original);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(supportsAnnounce: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final map = message! as Map;
        if (map['type'] == 'announce') {
          final data = map['data'] as Map;
          announced.add((
            message: data['message'] as String,
            assertiveness: data['assertiveness'] as int?,
          ));
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
  }

  final WidgetTester tester;
  final _navigator = GlobalKey<NavigatorState>();

  /// The widget on the first screen; null shows nothing.
  final firstScreen = ValueNotifier<Widget?>(null);

  /// The widget on the pushed screen; null shows nothing.
  final secondScreen = ValueNotifier<Widget?>(null);

  /// Every announcement sent since the rig was made.
  final announced = <Announcement>[];

  /// Shows the first screen.
  Future<void> start() async {
    await tester.pumpWidget(
      themedHost(
        Builder(
          builder: (context) => MediaQuery.fromView(
            view: View.of(context),
            child: Navigator(
              key: _navigator,
              onGenerateRoute: (settings) => _route(settings, firstScreen),
            ),
          ),
        ),
      ),
    );
    await tester.idle();
  }

  /// Pushes the second screen and, when [settle], lets it finish opening.
  Future<void> pushSecondScreen({bool settle = true}) async {
    _navigator.currentState!.push<void>(
      PageRouteBuilder<void>(
        transitionDuration: _openDuration,
        pageBuilder: (_, _, _) => _Screen(secondScreen),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    await tester.pump();
    if (settle) await tester.pumpAndSettle();
  }

  /// Puts [widget] on the second screen and builds the frame.
  Future<void> showOnSecondScreen(Widget widget) async {
    secondScreen.value = widget;
    await tester.pump();
    await tester.idle();
  }

  Route<void> _route(RouteSettings settings, ValueNotifier<Widget?> slot) =>
      PageRouteBuilder<void>(
        settings: settings,
        pageBuilder: (_, _, _) => _Screen(slot),
      );
}

class _Screen extends StatelessWidget {
  const new(this.slot);

  final ValueNotifier<Widget?> slot;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Widget?>(
    valueListenable: slot,
    builder: (_, widget, _) => widget ?? const SizedBox.shrink(),
  );
}
