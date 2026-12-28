// The demo parts of the membership form recipe: the switch that turns the
// server stand-in off, and the list of what a Developer adds. Leave this file
// out of your app.
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:stratum_ui_example/membership/membership_server_stand_in.dart';

/// Gives every page the stand-in, for [MembershipDemoSwitch].
class MembershipStandInScope extends InheritedWidget {
  const MembershipStandInScope({
    super.key,
    required this.server,
    required super.child,
  });

  final MembershipServerStandIn server;

  static MembershipServerStandIn of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<MembershipStandInScope>()!
      .server;

  @override
  bool updateShouldNotify(MembershipStandInScope oldWidget) =>
      server != oldWidget.server;
}

/// Turns the stand-in off, to show the form with no connection.
class MembershipDemoSwitch extends StatelessWidget {
  const MembershipDemoSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final server = MembershipStandInScope.of(context);
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: 12,
      children: [
        const StratumDivider(),
        ValueListenableBuilder(
          valueListenable: server.isOnline,
          builder: (context, isOnline, _) => StratumLeftToggle(
            value: isOnline,
            label: 'Demo server',
            helperText:
                'It stands in for a real server. Enter sample data only. '
                'Turn it off to try the form with no connection. It refuses '
                'the password "$refusedSamplePassword" and takes any other.',
            onChanged: (value) => server.isOnline.value = value ?? false,
          ),
        ),
      ],
    );
  }
}

const _leaveCheck =
    'onExit: (context, state) => flow.unsavedChanges.confirmLeave(),';

const _macOSLines = '''
class MainFlutterWindow: NSWindow, NSWindowDelegate {
  override func awakeFromNib() {
    // ... the standard lines ...
    self.delegate = self
    NotificationCenter.default.addObserver(
      forName: Notification.Name("StratumCloseQuestionAsked"), object: nil, queue: .main
    ) { [weak self] _ in self?.showForQuestion() }
  }

  // Shows a minimized or hidden window, so the question is seen.
  private func showForQuestion() {
    NSApp.unhide(nil)
    if isMiniaturized { deminiaturize(nil) }
    makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }

  // Asks Flutter before the window closes: a refused quit keeps the window.
  func windowShouldClose(_ sender: NSWindow) -> Bool {
    NSApp.terminate(nil)
    return false
  }
}''';

const _linuxLines = '''
static void my_application_shutdown(GApplication* application) {
  // WORKAROUND: Flutter still draws while exit() runs, which can crash the app
  // (flutter/flutter#132404); remove when that issue is fixed.
  GList* windows = gtk_window_list_toplevels();
  g_list_foreach(windows, reinterpret_cast<GFunc>(g_object_ref), nullptr);
  g_list_foreach(windows, reinterpret_cast<GFunc>(gtk_widget_destroy), nullptr);
  g_list_free_full(windows, g_object_unref);

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}''';

/// What a Developer adds to their own app after copying the recipe.
class MembershipSetupList extends StatelessWidget {
  const MembershipSetupList({super.key});

  @override
  Widget build(BuildContext context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: 12,
    children: [
      Semantics(
        header: true,
        child: Text(
          'For Developers: add to your app',
          style: StratumTextStyle.header.s18.semiBold.build(context),
        ),
      ),
      const _Item(
        '1. Your own server, in place of membership_server_stand_in.dart.',
      ),
      const _Item(
        '2. Your own sign-in, in place of the stub: call MembershipFlow.signIn '
        'after it, and keep the session token out of preferences. Call '
        'MembershipFlow.signOut wherever your session ends, an expired one '
        'included, or the next account sees these answers. The Sign out button '
        'must also end your own session: on the device first, online or not, '
        'then on the server. When another '
        "provider signs your EndUsers in, never ask for that provider's "
        'password: replace the last step with its own fresh sign-in.',
      ),
      const _Item(
        '3. Your privacy notice, shown before step 2: its answers go to your '
        'server as they are typed.',
      ),
      const _Item('4. The leave check, on the route around the steps:'),
      const _Code(_leaveCheck),
      const _Item(
        '5. The desktop runner lines. macOS, in '
        'macos/Runner/MainFlutterWindow.swift, so the red button asks too:',
      ),
      const _Code(_macOSLines),
      const _Item(
        'Linux, in linux/runner/my_application.cc, so the app closes cleanly:',
      ),
      const _Code(_linuxLines),
    ],
  );
}

class _Item extends StatelessWidget {
  const _Item(this.words);

  final String words;

  @override
  Widget build(BuildContext context) =>
      Text(words, style: StratumTextStyle.body.s14.build(context));
}

class _Code extends StatelessWidget {
  const _Code(this.code);

  final String code;

  @override
  Widget build(BuildContext context) =>
      SelectableText(code, style: StratumTextStyle.code.s12.build(context));
}
