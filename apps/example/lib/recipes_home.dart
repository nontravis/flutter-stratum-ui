// The example app's default entry: a page that lists every recipe and opens
// the one picked. Each recipe also runs alone from its own file:
//
//   flutter run -d <device> -t lib/<recipe>.dart
import 'dart:async' show unawaited;

import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show PhosphorIconsRegular;
import 'package:material_ui/material_ui.dart';
import 'package:stratum_ui_example/deep_link_recipe.dart';
import 'package:stratum_ui_example/focus_demo.dart';
import 'package:stratum_ui_example/interaction_demo.dart';
import 'package:stratum_ui_example/membership/membership_recipe.dart';
import 'package:stratum_ui_example/recipe_leave_check.dart';
import 'package:stratum_ui_example/remote_theme_demo.dart';
import 'package:stratum_ui_example/screen_reader_demo.dart';
import 'package:stratum_ui_example/shared_transitions/auto_route_recipe.dart';
import 'package:stratum_ui_example/shared_transitions/go_router_recipe.dart';
import 'package:stratum_ui_example/shared_transitions/navigator_recipe.dart';
import 'package:stratum_ui_example/transition_demo.dart';
import 'package:stratum_ui_example/typography_demo.dart';
import 'package:stratum_ui_example/web_view_demo.dart';

/// Builds a recipe's app, loading whatever it needs first.
typedef RecipeLoader = Future<Widget> Function();

/// One recipe page: its [name] on the list and the [load] that builds it.
class RecipeEntry {
  const RecipeEntry({required this.name, required this.load});

  final String name;
  final RecipeLoader load;
}

/// Every recipe page, in list order.
const List<RecipeEntry> recipeEntries = [
  RecipeEntry(name: 'Web view demo', load: loadWebViewDemo),
  RecipeEntry(name: 'Typography demo', load: loadTypographyDemo),
  RecipeEntry(name: 'Keyboard focus demo', load: loadFocusDemo),
  RecipeEntry(name: 'Hover and focus demo', load: loadInteractionDemo),
  RecipeEntry(name: 'Screen reader demo', load: loadScreenReaderDemo),
  RecipeEntry(name: 'Page transition demo', load: loadTransitionDemo),
  RecipeEntry(name: 'Remote theme recipe', load: loadRemoteThemeDemo),
  RecipeEntry(name: 'Deep link recipe', load: loadDeepLinkRecipe),
  RecipeEntry(name: 'Multi-step form recipe', load: loadMembershipRecipe),
  RecipeEntry(
    name: 'Shared transitions with Navigator',
    load: loadNavigatorSharedTransitions,
  ),
  RecipeEntry(
    name: 'Shared transitions with go_router',
    load: loadGoRouterSharedTransitions,
  ),
  RecipeEntry(
    name: 'Shared transitions with auto_route',
    load: loadAutoRouteSharedTransitions,
  ),
];

/// Lists [entries] and opens the picked recipe full screen, on its own
/// navigator, so the recipe keeps its own app and runs as it does alone.
class RecipesHomeApp extends StatefulWidget {
  const RecipesHomeApp({super.key, this.entries = recipeEntries});

  final List<RecipeEntry> entries;

  @override
  State<RecipesHomeApp> createState() => _RecipesHomeAppState();
}

class _RecipesHomeAppState extends State<RecipesHomeApp> {
  late final _router = _RecipesRouter(widget.entries);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  // A router, but no route information: an app with a `home` would take the
  // browser's back from the open recipe and put a second list over it.
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Stratum recipes',
    debugShowCheckedModeBanner: false,
    routerDelegate: _router,
  );
}

/// Shows the list as the one page; an opened recipe is pushed over it.
class _RecipesRouter extends RouterDelegate<Object>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Object> {
  _RecipesRouter(this._entries);

  final List<RecipeEntry> _entries;

  @override
  final navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    pages: [MaterialPage<void>(child: _RecipesPage(entries: _entries))],
    // The list is never removed.
    onDidRemovePage: (_) {},
  );

  /// Never called: the app reads no address.
  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}

class _RecipesPage extends StatefulWidget {
  const _RecipesPage({required this.entries});

  final List<RecipeEntry> entries;

  @override
  State<_RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<_RecipesPage> {
  /// The recipe still loading; it blocks a second pick.
  RecipeEntry? _opening;

  Future<void> _open(RecipeEntry entry) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _opening = entry);
    final Widget recipe;
    try {
      recipe = await entry.load();
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      if (!mounted) return;
      setState(() => _opening = null);
      messenger.showSnackBar(
        SnackBar(content: Text('Could not open ${entry.name}.')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _opening = null);
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => _RecipeRoute(name: entry.name, recipe: recipe),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stratum recipes')),
      body: ListView(
        children: [
          for (final entry in widget.entries)
            ListTile(
              title: Text(entry.name),
              enabled: _opening == null,
              trailing: _opening == entry
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: 'Loading',
                      ),
                    )
                  : null,
              onTap: () => _open(entry),
            ),
        ],
      ),
    );
  }
}

/// Height of the top bar, the platform's minimum tap target.
const _barHeight = kMinInteractiveDimension;

/// A recipe app full screen under a top bar that goes back to the list; the
/// Escape key does the same unless the recipe uses it first. Both, and the
/// system back, ask a [LeaveCheckedRecipe] before they close it.
class _RecipeRoute extends StatelessWidget {
  const _RecipeRoute({required this.name, required this.recipe});

  final String name;
  final Widget recipe;

  @override
  Widget build(BuildContext context) {
    Future<void> back() async {
      if (recipe case final LeaveCheckedRecipe checked) {
        if (!await checked.confirmLeave()) return;
        if (!context.mounted) return;
      }
      Navigator.of(context).pop();
    }

    final page = CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): back},
      child: Scaffold(
        body: SafeArea(
          // The recipe comes first in the children and sits below the bar
          // (the column runs up), so the bar paints after it: a nested app's
          // route blocks the semantics of whatever paints before it, which
          // would hide the bar from a screen reader.
          child: Column(
            verticalDirection: VerticalDirection.up,
            children: [
              Expanded(child: recipe),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _barHeight),
                child: Semantics(
                  sortKey: const OrdinalSortKey(0),
                  child: Row(
                    children: [
                      // The button takes three parts to the name's one, so
                      // at a large text scale the name gives way first and
                      // the label wraps instead of clipping.
                      Flexible(
                        flex: 3,
                        child: TextButton.icon(
                          onPressed: back,
                          icon: const Icon(PhosphorIconsRegular.arrowLeft),
                          label: const Text('Back to recipes'),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          name,
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return PopScope<void>(
      canPop: recipe is! LeaveCheckedRecipe,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(back());
      },
      child: page,
    );
  }
}
