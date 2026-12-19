import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/docs_contrast.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_pane.dart';
import 'package:syntax_highlight/syntax_highlight.dart';

Future<void>? _grammarLoad;
bool _failureLogged = false;
final _themeLoads = <Brightness, Future<HighlighterTheme>>{};
final _loadedThemes = <Brightness, HighlighterTheme>{};

Future<void> _loadGrammar() => Highlighter.initialize(const ['dart']);

/// Loads the Dart grammar; tests replace it.
@visibleForTesting
Future<void> Function() highlighterGrammarLoader = _loadGrammar;

Future<HighlighterTheme> _loadFromAssets(Brightness brightness) async {
  try {
    await (_grammarLoad ??= highlighterGrammarLoader());
  } on Object {
    _grammarLoad = null;
    rethrow;
  }
  return HighlighterTheme.loadForBrightness(brightness);
}

/// Loads the Dart grammar and the theme of a brightness; tests replace it.
@visibleForTesting
Future<HighlighterTheme> Function(Brightness brightness)
highlighterThemeLoader = _loadFromAssets;

/// Forgets every loaded grammar and theme and restores the asset loader, so
/// a test starts as the first view of an app would.
@visibleForTesting
void resetDartCodeViewCache() {
  _grammarLoad = null;
  _failureLogged = false;
  _themeLoads.clear();
  _loadedThemes.clear();
  highlighterGrammarLoader = _loadGrammar;
  highlighterThemeLoader = _loadFromAssets;
}

/// Loads the [brightness] theme once; later views read [_loadedThemes] with
/// no wait, and a failed load is forgotten so the next view retries.
Future<HighlighterTheme> _loadTheme(Brightness brightness) =>
    _themeLoads[brightness] ??= _fetchTheme(brightness);

Future<HighlighterTheme> _fetchTheme(Brightness brightness) async {
  try {
    return _loadedThemes[brightness] = await highlighterThemeLoader(brightness);
  } on Object {
    _themeLoads.remove(brightness);
    rethrow;
  }
}

/// [span] with each text color moved to one that reads on [surface]; [memo]
/// holds the colors already moved.
///
/// The highlighter themes were drawn for the white and near-black editors of
/// their editor, and some of their colors fall under the docs' contrast floor
/// on the pane's code surface.
TextSpan _readableOn(Color surface, TextSpan span, Map<Color, Color> memo) {
  final color = span.style?.color;
  return TextSpan(
    text: span.text,
    style: color == null
        ? span.style
        : span.style!.copyWith(
            color: memo[color] ??= readableOn(color, surface),
          ),
    children: [
      for (final child in span.children ?? const <InlineSpan>[])
        _readableOn(surface, child as TextSpan, memo),
    ],
  );
}

/// [code] highlighted as Dart in the docs pane's light or dark theme.
///
/// Shows the same text unhighlighted until the grammar and theme first load,
/// so the block keeps its height.
class DartCodeView extends StatefulWidget {
  const DartCodeView(this.code, {this.header, super.key});

  final String code;

  /// A control shown at the top right of the code surface, above the first
  /// line; the surface grows to hold it at any text size.
  final Widget? header;

  @override
  State<DartCodeView> createState() => _DartCodeViewState();
}

class _DartCodeViewState extends State<DartCodeView> {
  static const _padding = EdgeInsets.all(12);
  static const _radius = BorderRadius.all(Radius.circular(8));

  Brightness? _requested;
  Highlighter? _highlighter;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = docsPaneLook(context).brightness;
    if (brightness == _requested) return;
    _requested = brightness;
    final loaded = _loadedThemes[brightness];
    if (loaded != null) {
      _highlighter = Highlighter(language: 'dart', theme: loaded);
      return;
    }
    _highlighter = null;
    _load(brightness);
  }

  Future<void> _load(Brightness brightness) async {
    final HighlighterTheme theme;
    try {
      theme = await _loadTheme(brightness);
    } on Object catch (error, stack) {
      // The code stays plain and the next view retries, so a load that keeps
      // failing is logged once, not once per code block.
      if (!_failureLogged) {
        _failureLogged = true;
        debugPrint('Code highlighting is off, its load failed: $error\n$stack');
      }
      return;
    }
    _failureLogged = false;
    if (!mounted || _requested != brightness) return;
    setState(() => _highlighter = Highlighter(language: 'dart', theme: theme));
  }

  @override
  Widget build(BuildContext context) {
    final look = docsPaneLook(context);
    final plain = TextStyle(fontFamily: 'monospace', color: look.onSurface);
    final highlighter = _highlighter;
    final span = highlighter == null
        ? TextSpan(text: widget.code, style: plain)
        : TextSpan(
            style: plain,
            children: [
              _readableOn(
                look.codeSurface,
                highlighter.highlight(widget.code),
                <Color, Color>{},
              ),
            ],
          );
    final header = widget.header;
    return DecoratedBox(
      decoration: BoxDecoration(color: look.codeSurface, borderRadius: _radius),
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            Align(alignment: Alignment.topRight, child: header),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: _padding,
            child: SelectableText.rich(span),
          ),
        ],
      ),
    );
  }
}
