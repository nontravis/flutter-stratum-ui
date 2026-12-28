// A form of four steps on go_router that keeps its draft: each step has its own
// address, a reload opens it with the saved answers, and leaving asks only
// while an answer is not saved. Run it on any device or browser:
//
//   flutter run -d <device> -t lib/membership/membership_recipe.dart
//
// - membership_flow.dart: the answers, and when their draft is saved;
// - membership_draft.dart: the answers' checks and what the device keeps;
// - membership_pages.dart: the pages;
// - membership_server_stand_in.dart: replace it with your own server;
// - membership_demo.dart: the demo switch and the setup list; leave it out.
//
// In your copy, also drop what this file takes from the example app: the font
// licenses, LeaveCheckedRecipe, MembershipStandInScope with the server it takes,
// and the footers. In a router of your own, keep _RedirectSignal, which drops
// typed text from the page, and _reopen, which follows another tab.
import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart' show usePathUrlStrategy;
import 'package:go_router/go_router.dart' show GoRoute, GoRouter, GoRouterState;
import 'package:stratum_ui_example/font_licenses.dart';
import 'package:stratum_ui_example/membership/membership_demo.dart';
import 'package:stratum_ui_example/membership/membership_draft.dart';
import 'package:stratum_ui_example/membership/membership_flow.dart';
import 'package:stratum_ui_example/membership/membership_pages.dart';
import 'package:stratum_ui_example/membership/membership_server_stand_in.dart';
import 'package:stratum_ui_example/recipe_leave_check.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerGoogleFontLicenses();
  // Shows the addresses with no `#`. Your host must then answer every path
  // with index.html, or a reload on a step finds no page.
  usePathUrlStrategy();
  runApp(await loadMembershipRecipe());
}

/// The recipe, on a router and a flow built once, here: ones made inside the
/// app builder would restart on every rebuild.
Future<Widget> loadMembershipRecipe() async {
  final server = MembershipServerStandIn(now: DateTime.now);
  final flow = MembershipFlow(
    device: DeviceDraftStore(now: DateTime.now),
    server: server,
    now: DateTime.now,
  );
  return MembershipRecipeApp(
    router: buildMembershipRouter(flow),
    flow: flow,
    server: server,
    ownsRouter: true,
  );
}

/// A router of `/` and, under it, `/membership` with its four steps.
///
/// The guard and the one leave check sit on `/membership`: a move between
/// steps keeps that page, so it never asks, and every way out closes it.
GoRouter buildMembershipRouter(MembershipFlow flow) {
  const footer = MembershipDemoSwitch();
  return GoRouter(
    refreshListenable: _RedirectSignal(flow),
    redirect: (context, state) => _redirect(flow, state),
    // An address that names no page.
    onException: (context, state, router) => router.go('/'),
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _page(
          state,
          MembershipStartPage(
            flow: flow,
            footer: const ColumnLayout(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              gap: 20,
              children: [footer, MembershipSetupList()],
            ),
          ),
        ),
        routes: [
          GoRoute(
            path: 'membership',
            onExit: (context, state) => flow.unsavedChanges.confirmLeave(),
            pageBuilder: (context, state) => _page(
              state,
              UnsavedChangesGuard(
                controller: flow.unsavedChanges,
                child: MembershipResumePage(flow: flow, footer: footer),
              ),
            ),
            routes: [
              for (final step in MembershipStep.values)
                GoRoute(
                  path: step.name,
                  pageBuilder: (context, state) => _page(
                    state,
                    MembershipStepPage(step: step, flow: flow, footer: footer),
                  ),
                ),
            ],
          ),
        ],
      ),
    ],
  );
}

Page<void> _page(GoRouterState state, Widget child) =>
    MaterialPage<void>(key: state.pageKey, child: child);

String? _redirect(MembershipFlow flow, GoRouterState state) {
  final path = state.uri.path;
  final step = MembershipStep.values
      .where((step) => step.path == path)
      .firstOrNull;
  if (flow.isSending) {
    return step == MembershipStep.confirm ? null : MembershipStep.confirm.path;
  }
  if (path == '/') return null;
  if (flow.accountId == null || flow.isOver) return '/';
  // The page says that the answers are read, or could not be.
  if (!flow.isLoaded) return null;
  final first = flow.firstIncompleteStep;
  if (step == null) return flow.hasDraft ? null : first.path;
  return step.index > first.index ? first.path : null;
}

/// Tells the router when its redirect may change, not on each key the EndUser
/// types; and drops what they typed from the page once the flow dropped it.
class _RedirectSignal extends ChangeNotifier {
  _RedirectSignal(this._flow) {
    _flow.addListener(_follow);
  }

  final MembershipFlow _flow;

  String? _accountId;
  bool _isLoaded = false;
  bool _hasDraft = false;
  bool _isSending = false;
  bool _isOver = false;

  void _follow() {
    final isSignInOver = _accountId != null && _flow.accountId != _accountId;
    final isDraftGone = _hasDraft && !_flow.hasDraft;
    final hasEnded = !_isOver && _flow.isOver;
    if (isSignInOver || isDraftGone || hasEnded) {
      unawaited(_forgetTypedText());
    }
    if (_flow.accountId == _accountId &&
        _flow.isLoaded == _isLoaded &&
        _flow.hasDraft == _hasDraft &&
        _flow.isSending == _isSending &&
        _flow.isOver == _isOver) {
      return;
    }
    _accountId = _flow.accountId;
    _isLoaded = _flow.isLoaded;
    _hasDraft = _flow.hasDraft;
    _isSending = _flow.isSending;
    _isOver = _flow.isOver;
    notifyListeners();
  }

  /// On the web, a typed answer, the password too, outlives its field in a
  /// hidden form for the browser's autofill. Only a field without the focus is
  /// dropped, so the focus goes first.
  Future<void> _forgetTypedText() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await WidgetsBinding.instance.endOfFrame;
    TextInput.finishAutofillContext(shouldSave: false);
  }
}

/// The recipe: the splash, which reads the draft, then the Stratum app around
/// [router].
class MembershipRecipeApp extends StatefulWidget implements LeaveCheckedRecipe {
  const MembershipRecipeApp({
    super.key,
    required this.router,
    required this.flow,
    required this.server,
    this.ownsRouter = false,
  });

  /// Built by the caller, outside the Stratum app builder, on [flow].
  final GoRouter router;

  final MembershipFlow flow;

  /// The stand-in [flow] calls; every page shows the switch that turns it off.
  final MembershipServerStandIn server;

  /// Whether the app disposes [router] and [flow] when it leaves the tree; the
  /// recipe's own loader builds them, so it sets this.
  final bool ownsRouter;

  /// Stays while a send runs: its answer must reach the EndUser.
  @override
  Future<bool> confirmLeave() async =>
      !flow.isSending && await flow.unsavedChanges.confirmLeave();

  @override
  State<MembershipRecipeApp> createState() => _MembershipRecipeAppState();
}

class _MembershipRecipeAppState extends State<MembershipRecipeApp> {
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    // Another tab may have changed the account meanwhile.
    onResume: () => unawaited(_reopen()),
    // A phone may end a hidden app before the waiting save starts.
    onHide: () => unawaited(widget.flow.saveNow()),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    if (widget.ownsRouter) {
      widget.router.dispose();
      widget.flow.dispose();
    }
    super.dispose();
  }

  Future<void> _reopen() async {
    try {
      await widget.flow.open();
    } on Exception {
      // The device's storage failed: the page stays, and the next time the app
      // comes back into view tries again.
    }
  }

  @override
  Widget build(BuildContext context) {
    return StratumSplashScreen<void>(
      themeMode: ThemeMode.light,
      loadingLabel: MembershipReading.label,
      postload: (context, controller) => widget.flow.open(),
      builder: (context, state) => switch (state) {
        StratumSplashLoadingTheme() => const ColoredBox(
          color: Color(0xFFFFFFFF),
        ),
        StratumSplashLoadingApp() => const ColoredBox(
          color: Color(0xFFFFFFFF),
          child: MembershipReading(),
        ),
        StratumSplashFailed(:final retry) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'The recipe could not start.',
                textDirection: TextDirection.ltr,
              ),
              FilledButton(onPressed: retry, child: const Text('Try again')),
            ],
          ),
        ),
        StratumSplashDone(:final controller) => StratumApplication(
          controller: controller,
          themeMode: ThemeMode.light,
          appBuilder: (context, stratum) => MaterialApp.router(
            title: 'Stratum multi-step form recipe',
            routerConfig: widget.router,
            theme: stratum.theme,
            darkTheme: stratum.darkTheme,
            themeMode: stratum.themeMode,
            builder: (context, child) => stratum.builder(
              context,
              MembershipStandInScope(server: widget.server, child: child!),
            ),
          ),
        ),
      },
    );
  }
}
