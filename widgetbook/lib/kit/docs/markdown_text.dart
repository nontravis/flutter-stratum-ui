import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:markdown/markdown.dart' as md;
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

/// The inline-code background: a translucent gray, legible on light and dark.
const _codeBackground = Color(0x1F808080);

/// [source] with each dartdoc reference, a bracketed identifier or dotted
/// identifier (`[name]`, `[Name.member]`) not followed by `(` and outside a
/// code span, as inline code.
String markdownFromDartdoc(String source) =>
    source.replaceAllMapped(_dartdocReference, (match) {
      final reference = match.group(1);
      return reference == null ? match.group(0)! : '`$reference`';
    });

/// [data] as markdown in the docs' text style; each link opens in a new
/// browser tab.
class MarkdownText extends StatelessWidget {
  const MarkdownText(this.data, {super.key});

  final String data;

  @override
  Widget build(BuildContext context) {
    final body = DefaultTextStyle.of(context).style;
    final linkStyle = body.copyWith(decoration: TextDecoration.underline);
    return MarkdownBody(
      data: data,
      styleSheet: MarkdownStyleSheet(
        p: body,
        strong: body.copyWith(fontWeight: FontWeight.bold),
        em: body.copyWith(fontStyle: FontStyle.italic),
        code: body.copyWith(
          fontFamily: 'monospace',
          backgroundColor: _codeBackground,
        ),
        listBullet: body,
      ),
      imageBuilder: (uri, title, alt) => Text(alt ?? '', style: body),
      builders: {'a': _LinkBuilder(linkStyle)},
    );
  }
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
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final href = element.attributes['href'];
    final uri = href == null ? null : Uri.tryParse(href);
    if (uri == null || !_isOpenable(uri)) {
      return RichText(
        text: TextSpan(text: element.textContent, style: _style),
      );
    }
    // A rich text, so the parser merges the link into its paragraph and the
    // sentence flows around it instead of splitting into a wrap of widgets.
    return RichText(
      text: WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: Link(
          uri: uri,
          target: LinkTarget.blank,
          builder: (context, followLink) => GestureDetector(
            onTap: followLink,
            // The paragraph scales a widget span's child, so the link text
            // must not scale itself a second time.
            child: Text(
              element.textContent,
              style: _style,
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
      ),
    );
  }
}
