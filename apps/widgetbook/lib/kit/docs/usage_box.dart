import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/dart_code_view.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_contrast.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_pane.dart';
import 'package:stratum_ui_widgetbook/kit/docs/markdown_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/toolbar_locale.dart';
import 'package:stratum_ui_widgetbook/kit/sample_text.dart';
import 'package:stratum_ui_widgetbook/shell/stage_addon.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// The height of a stage that holds a screen-filling or Run example.
const usagePreviewFillHeight = 320.0;

/// How long the Copied confirmation stays after a copy.
const usageCopiedDuration = Duration(seconds: 2);

const _stageBand = EdgeInsets.all(12);
const _borderAlpha = 0.2;
const _borderWidth = 1.0;

/// The gap between an example's caption, preview and code.
const _partGap = 8.0;

/// One usage example: its caption, its preview (none for setup), then its
/// code with a copy action at the code's top-right.
class UsageBox extends StatelessWidget {
  const UsageBox(this.usage, {this.number, super.key});

  final CatalogUsage usage;

  /// The place of the example on its page, counted from 1, when the page has
  /// two or more examples; it names the example's buttons to a screen reader.
  /// Null on a page with one example, whose buttons carry the plain action name.
  final int? number;

  @override
  Widget build(BuildContext context) {
    final usage = this.usage;
    final caption = usage.caption;
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: _partGap,
      children: [
        if (caption != null) MarkdownText(caption),
        ?switch (usage) {
          ShowUsage() => UsagePreview(
            fixedHeight: usage.fill ? usagePreviewFillHeight : null,
            child: Builder(builder: usage.build),
          ),
          RunUsage() => UsagePreview(
            fixedHeight: usagePreviewFillHeight,
            child: _RunButton(usage, number: number),
          ),
          SetupUsage() => null,
        },
        _CodeBox(usage.code, number: number),
      ],
    );
  }
}

/// [child] under the toolbar's addons, centered at its own size on a
/// bordered stage, or on a stage [fixedHeight] tall.
class UsagePreview extends StatelessWidget {
  const UsagePreview({required this.child, this.fixedHeight, super.key});

  final Widget child;
  final double? fixedHeight;

  @override
  Widget build(BuildContext context) {
    final border = docsPaneLook(context).onSurface
        .withValues(alpha: _borderAlpha);
    final stage = _underAddons(
      context,
      Padding(
        padding: _stageBand,
        child: Center(child: child),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: border, width: _borderWidth),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_borderWidth),
        child: fixedHeight == null
            ? stage
            : SizedBox(height: fixedHeight, child: stage),
      ),
    );
  }

  /// [stage] under the toolbar's addons as `Story.buildWithConfig` wraps a
  /// story, but with no viewport addon and a stage and an app that leave the
  /// keyboard focus where it is.
  ///
  /// A navigator moves focus into its first route when it mounts, and a docs
  /// page mounts one for every example, so the focus would land in the last
  /// example whenever the page opens. The stage's navigator therefore starts
  /// on a route that asks for no focus, while a route an example pushes later
  /// still takes it, and the app has no navigator of its own.
  Widget _underAddons(BuildContext context, Widget stage) {
    final config = WidgetbookState.maybeOf(context)?.config;
    if (config == null) return stage;
    final addons = [
      for (final addon in config.addons ?? const <Addon<dynamic>>[])
        if (addon is! ViewportAddon && addon is! StageAddon) addon,
    ];
    Widget wrap(int index) => index == addons.length
        // Stands in for the region of the `StageAddon` left out above.
        ? HitOnlyRegion(
            child: Navigator(
              onDidRemovePage: (_) {},
              pages: [_StagePage(child: stage)],
            ),
          )
        : Builder(
            builder: (context) => addons[index].build(context, wrap(index + 1)),
          );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, _) => Material(child: wrap(0)),
    );
  }
}

/// The strongest alpha a text button's hovered, focused, or pressed overlay
/// paints over its surface.
const _stateOverlayAlpha = 0.1;

const _midLuminance = 0.5;

/// [color] on [surface], moved to read at 4.5:1 or more in every button state.
///
/// A state overlay tints the surface toward the label's own color, which
/// lowers the contrast; the label is therefore checked against the surface
/// tinted the furthest toward black or white that the overlay can reach.
Color _readableInEveryState(Color color, Color surface) {
  final extreme = surface.computeLuminance() > _midLuminance
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  return readableOn(
    color,
    Color.alphaBlend(extreme.withValues(alpha: _stateOverlayAlpha), surface),
  );
}

/// The first page of a preview's navigator: a page that shows [child] and
/// asks for no keyboard focus when it mounts.
class _StagePage extends Page<void> {
  const _StagePage({required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) {
    // Reads the page again on every build, so the stage tracks the toolbar as
    // a `MaterialPage` does.
    late final PageRouteBuilder<void> route;
    route = PageRouteBuilder<void>(
      settings: this,
      requestFocus: false,
      transitionDuration: Duration.zero,
      pageBuilder: (context, _, _) => (route.settings as _StagePage).child,
    );
    return route;
  }
}

class _RunButton extends StatelessWidget {
  const _RunButton(this.usage, {required this.number});

  final RunUsage usage;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final locale = toolbarLocale(context);
    final label = CatalogText.run.resolve(locale);
    final named = _namedFor(CatalogText.run, number, locale);
    final button = Builder(
      builder: (context) => TextButton(
        // The theme's primary can fall under 4.5:1 on the stage background,
        // so the label takes the nearest shade of it that reads in every state.
        style: TextButton.styleFrom(
          foregroundColor: _readableInEveryState(
            Theme.of(context).colorScheme.primary,
            context.theme.color.background.defaults.normal,
          ),
        ),
        onPressed: () => usage.run(context),
        child: Semantics(
          label: named,
          excludeSemantics: true,
          child: Text(label),
        ),
      ),
    );
    final host = usage.host;
    return host == null ? button : host(context, button);
  }
}

/// [action] followed by the example's [number], so a page's buttons read
/// apart; [action] alone when [number] is null.
String _namedFor(SampleText action, int? number, Locale locale) {
  final name = action.resolve(locale);
  return number == null
      ? name
      : '$name: ${CatalogText.example.resolve(locale)} $number';
}

class _CodeBox extends StatefulWidget {
  const _CodeBox(this.code, {required this.number});

  final String code;
  final int? number;

  @override
  State<_CodeBox> createState() => _CodeBoxState();
}

class _CodeBoxState extends State<_CodeBox> {
  SampleText? _feedback;
  Timer? _feedbackTimer;

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    super.dispose();
  }

  /// Copies the code, then shows `Copied`, or `Copy failed` when the clipboard
  /// refuses, beside the button for [usageCopiedDuration] and announces it; a
  /// later copy restarts the time and replaces the message.
  Future<void> _copy() async {
    var message = CatalogText.copied;
    try {
      await Clipboard.setData(ClipboardData(text: widget.code));
    } on PlatformException catch (error) {
      debugPrint('Copy of a usage example failed: $error');
      message = CatalogText.copyFailed;
    }
    if (!mounted) return;
    setState(() => _feedback = message);
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(usageCopiedDuration, () {
      if (mounted) setState(() => _feedback = null);
    });
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        message.resolve(toolbarLocale(context)),
        Directionality.of(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = toolbarLocale(context);
    final look = docsPaneLook(context);
    return DartCodeView(
      widget.code,
      header: RowLayout(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_feedback case final feedback?)
            Text(
              feedback.resolve(locale),
              style: TextStyle(color: look.onSurface),
            ),
          TextButton(
            // The pane's own look: `TextButton` reads `material_ui`'s theme,
            // which the docs pane never sets, and draws its fallback colors.
            style: TextButton.styleFrom(
              foregroundColor: _readableInEveryState(
                look.accent,
                look.codeSurface,
              ),
            ),
            onPressed: _copy,
            child: Semantics(
              label: _namedFor(CatalogText.copy, widget.number, locale),
              excludeSemantics: true,
              child: Text(CatalogText.copy.resolve(locale)),
            ),
          ),
        ],
      ),
    );
  }
}
