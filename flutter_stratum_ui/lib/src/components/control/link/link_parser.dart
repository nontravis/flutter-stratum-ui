import 'package:flutter_stratum_ui/src/components/common/model/linkified_text/link_run.dart';
import 'package:markdown/markdown.dart' as md;

/// Splits [source] into text and link runs, merging adjacent text into one run.
///
/// Only `[text](address)` and bare `http://`, `https://`, `www.`, and email
/// addresses are links; every other character stays as written.
List<LinkRun> parseLinkRuns(String source) {
  final document = md.Document(
    withDefaultInlineSyntaxes: false,
    encodeHtml: false,
    inlineSyntaxes: [md.LinkSyntax(), md.AutolinkExtensionSyntax()],
  );
  final runs = <LinkRun>[];
  for (final node in document.parseInline(source)) {
    final run = _toRun(node);
    if (run == null) continue;
    final last = runs.isEmpty ? null : runs.last;
    if (run is LinkTextRun && last is LinkTextRun) {
      runs[runs.length - 1] = LinkRun.text(last.text + run.text);
    } else {
      runs.add(run);
    }
  }
  return runs;
}

LinkRun? _toRun(md.Node node) {
  if (node is md.Text) return LinkRun.text(node.text);
  if (node is! md.Element || node.tag != 'a') return null;
  final href = node.attributes['href'] ?? '';
  final label = node.textContent;
  final uri = href.isEmpty ? null : Uri.tryParse(href);
  if (uri == null) return LinkRun.text(_sourceOf(label, href));
  return LinkRun.link(label: label.isEmpty ? href : label, uri: uri);
}

/// Rebuilds the written form of a link whose address is empty or not a valid
/// [Uri].
String _sourceOf(String label, String href) {
  final isBareAddress =
      href.isNotEmpty &&
      (label == href || href == 'http://$label' || href == 'mailto:$label');
  return isBareAddress ? label : '[$label]($href)';
}
