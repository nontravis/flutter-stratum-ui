import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:stratum_ui_widgetbook/kit/docs/dart_code_view.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_pane.dart';
import 'package:url_launcher/link.dart';

/// A fenced block, a code span (which may wrap lines but not cross a blank
/// line), a `[text](url)` link, or a dartdoc reference; only the last captures
/// its identifier.
final _dartdocReference = RegExp(
  r'```[\s\S]*?```'
  r'|`(?:[^`\n]|\n(?!\s*\n))*`'
  r'|\[[^\]]*\]\([^)]*\)'
  r'|\[([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)\](?!\()',
);

/// [source] with each dartdoc reference, a bracketed identifier or dotted
/// identifier (`[name]`, `[Name.member]`) not followed by `(` and outside a
/// code span, as inline code.
String markdownFromDartdoc(String source) =>
    source.replaceAllMapped(_dartdocReference, (match) {
      final reference = match.group(1);
      return reference == null ? match.group(0)! : '`$reference`';
    });

const _headingTags = ['h1', 'h2', 'h3'];

const _h1Scale = 1.5;
const _h2Scale = 1.3;
const _h3Scale = 1.15;
const _defaultFontSize = 14.0;
const _tableBorderAlpha = 0.3;
const _quoteBarWidth = 3.0;
const _codeBlockRadius = BorderRadius.all(Radius.circular(8));

/// [data] as markdown in the docs' text style and the docs pane's colors;
/// each link opens in a new browser tab and a fenced block shows highlighted.
class MarkdownText extends StatelessWidget {
  const MarkdownText(this.data, {super.key});

  final String data;

  @override
  Widget build(BuildContext context) {
    final body = DefaultTextStyle.of(context).style;
    final look = docsPaneLook(context);
    final linkStyle = body.copyWith(
      color: look.accent,
      decoration: TextDecoration.underline,
    );
    return MarkdownBody(
      data: data,
      styleSheet: _styleSheet(body, linkStyle, look),
      imageBuilder: (uri, title, alt) => Text(alt ?? '', style: body),
      builders: {
        'a': _LinkBuilder(linkStyle),
        'code': _InlineCodeBuilder(body, look),
        'pre': _FencedCodeBuilder(),
        for (final tag in _headingTags) tag: _HeadingBuilder(body, look),
      },
    );
  }
}

MarkdownStyleSheet _styleSheet(
  TextStyle body,
  TextStyle linkStyle,
  DocsPaneLook look,
) {
  final size = body.fontSize ?? _defaultFontSize;
  TextStyle heading(double scale) =>
      body.copyWith(fontSize: size * scale, fontWeight: FontWeight.bold);
  final bold = body.copyWith(fontWeight: FontWeight.bold);
  return MarkdownStyleSheet(
    p: body,
    strong: bold,
    em: body.copyWith(fontStyle: FontStyle.italic),
    a: linkStyle,
    h1: heading(_h1Scale),
    h2: heading(_h2Scale),
    h3: heading(_h3Scale),
    listBullet: body,
    tableHead: bold,
    tableBody: body,
    tableBorder: TableBorder.all(
      color: look.onSurface.withValues(alpha: _tableBorderAlpha),
    ),
    blockquote: body,
    blockquoteDecoration: BoxDecoration(
      color: look.codeSurface,
      border: BorderDirectional(
        start: BorderSide(color: look.accent, width: _quoteBarWidth),
      ),
    ),
    codeblockDecoration: BoxDecoration(
      color: look.codeSurface,
      borderRadius: _codeBlockRadius,
    ),
  );
}

const _openableSchemes = {'http', 'https'};

/// Whether [uri] is a web address; the markdown parser percent-encodes a
/// malformed host such as `[bad`, so an encoded host is not one.
bool _isOpenable(Uri uri) =>
    _openableSchemes.contains(uri.scheme) &&
    uri.host.isNotEmpty &&
    !uri.host.contains('%');

class _LinkBuilder extends MarkdownElementBuilder {
  _LinkBuilder(this._style);

  final TextStyle _style;

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) =>
      RichText(text: _linkSpan(element, _style));
}

/// A `[text](url)` link as a span in [style]; text with no web address shows
/// as plain text.
///
/// A widget span, so the parser merges the link into its paragraph and the
/// sentence flows around it instead of splitting into a wrap of widgets.
InlineSpan _linkSpan(md.Element element, TextStyle style) {
  final href = element.attributes['href'];
  final uri = href == null ? null : Uri.tryParse(href);
  if (uri == null || !_isOpenable(uri)) {
    return TextSpan(text: element.textContent, style: style);
  }
  return WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: Link(
      uri: uri,
      target: LinkTarget.blank,
      builder: (context, followLink) => GestureDetector(
        onTap: followLink,
        // The paragraph scales a widget span's child, so the link text must
        // not scale itself a second time.
        child: Text(
          element.textContent,
          style: style,
          textScaler: TextScaler.noScaling,
        ),
      ),
    ),
  );
}

const _codeRadius = BorderRadius.all(Radius.circular(4));
const _codePadding = EdgeInsets.symmetric(horizontal: 4, vertical: 1);

/// An inline code span on the pane's code surface, in a rich text so the
/// paragraph keeps flowing around it.
class _InlineCodeBuilder extends MarkdownElementBuilder {
  _InlineCodeBuilder(this._body, this._look);

  final TextStyle _body;
  final DocsPaneLook _look;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) => RichText(
    text: _codeSpan(element.textContent, parentStyle ?? _body, _look),
  );
}

/// [text] as an inline code span sized from [style], on the pane's code
/// surface.
InlineSpan _codeSpan(String text, TextStyle style, DocsPaneLook look) =>
    WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.codeSurface,
          borderRadius: _codeRadius,
        ),
        child: Padding(
          padding: _codePadding,
          // The paragraph scales a widget span's child, so the code text must
          // not scale itself a second time.
          child: Text(
            text,
            style: style.copyWith(
              fontFamily: 'monospace',
              color: look.onSurface,
            ),
            textScaler: TextScaler.noScaling,
          ),
        ),
      ),
    );

/// A heading that a screen reader announces as a header.
///
/// The parser builds a heading's inline children into its own rich text, which
/// a builder cannot wrap, so this builder draws the children itself: text,
/// code, links, bold and italic, the markup a heading can carry.
class _HeadingBuilder extends MarkdownElementBuilder {
  _HeadingBuilder(this._body, this._look);

  final TextStyle _body;
  final DocsPaneLook _look;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final style = preferredStyle ?? _body;
    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(style: style, children: _spans(element.children, style)),
      ),
    );
  }

  List<InlineSpan> _spans(List<md.Node>? nodes, TextStyle style) => [
    for (final node in nodes ?? const <md.Node>[])
      switch (node) {
        md.Element(tag: 'code') => _codeSpan(node.textContent, style, _look),
        md.Element(tag: 'a') => _linkSpan(
          node,
          style.copyWith(
            color: _look.accent,
            decoration: TextDecoration.underline,
          ),
        ),
        md.Element(tag: 'strong') => TextSpan(
          children: _spans(
            node.children,
            style.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        md.Element(tag: 'em') => TextSpan(
          children: _spans(
            node.children,
            style.copyWith(fontStyle: FontStyle.italic),
          ),
        ),
        md.Element() => TextSpan(children: _spans(node.children, style)),
        _ => TextSpan(text: node.textContent, style: style),
      },
  ];
}

/// A fenced block as highlighted code, the one look the docs share.
class _FencedCodeBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final text = element.textContent;
    return DartCodeView(
      text.endsWith('\n') ? text.substring(0, text.length - 1) : text,
    );
  }
}
