import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/linkified_text/link_run.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_parser.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows running text whose links are real links: each `[text](address)`,
/// bare `http://`, `https://`, or `www.` address, and email address in
/// [text] becomes an inline link, and every other character shows as
/// written.
///
/// Each link is its own Tab stop and screen reader link, drawn in the
/// surrounding [style] with the link color and an underline. A link that
/// does not fit the rest of a line moves whole to the next one; a link
/// wider than a line wraps its words inside its own box. The package never
/// opens an address: [onLinkPressed] does.
///
/// On a `MediaPlate`, the running text and the links take the plate's color.
///
/// ## Use when
///
/// - A sentence or paragraph comes from text you do not lay out yourself,
///   such as a consent line, a message, or a description with addresses
///   in it
///
/// ## Don't use when
///
/// - The text holds a single link that stands on its own line; use
///   [StratumLinkText] instead
/// - The text is markdown beyond links; no other syntax applies here
///
/// ## Accessibility
///
/// - Each link reads as a link labelled by its words; an https or http link
///   adds the built-in "opens in a new tab", or [externalLabel]
/// - Tab reaches each link in reading order; a disabled widget has no Tab
///   stop and every link reads disabled
/// - An inline link is exempt from the 24 px target size, as the WCAG 2.5.8
///   inline exception allows
/// - The underline and the outside icon keep a link recognizable without
///   color
class LinkifiedText extends StratumStatelessWidget {
  const new({
    super.key,
    required this.text,
    this.isExternal,
    this.externalLabel,
    this.style,
    super.disabled,
    super.themeMode,
    required this.onLinkPressed,
  }) : assert(text != '', 'LinkifiedText.text must not be empty.'),
       assert(
         externalLabel != '',
         'LinkifiedText.externalLabel must not be empty; pass null for the '
         'built-in label.',
       );

  /// The running text, with its link syntaxes. Must not be empty: a debug
  /// build asserts.
  final String text;

  /// Runs with a link's address when the user activates that link.
  ///
  /// The address is parsed from [text] as written, with any scheme, and a
  /// link's label is author-controlled: it may differ from its address.
  /// Allowlist the scheme (for example `http`, `https`, and `mailto`)
  /// before launching it; never launch an address unchecked.
  final ValueChanged<Uri> onLinkPressed;

  /// Whether a link leaves the product, so it shows the outside-link icon
  /// and reads the external label; null counts an `http` or `https` address
  /// as external. A given predicate replaces that rule whole.
  final bool Function(Uri uri)? isExternal;

  /// What a screen reader reads after the words of every external link;
  /// null stands for the built-in label. Never shows on screen. Must not
  /// be empty: a debug build asserts.
  final String? externalLabel;

  /// The surrounding text's style, which every link takes except for its
  /// color and underline; null draws the body style.
  final TextStyle? style;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    final mode = themeMode;
    // Names no color, so a media plate gives the running text its own.
    final body = mode == null
        ? StratumTextStyle.body
        : StratumTextStyle.body.themeMode(mode);
    final base = body.build(context).merge(style);
    final external = isExternal ?? _isWebUri;
    final linkStyle = StratumComponentDefaults.partsOf<StratumLinkTextStyle>(
      context,
      StratumLinkText,
    );
    return Text.rich(
      TextSpan(
        children: [
          for (final run in parseLinkRuns(text))
            switch (run) {
              LinkTextRun(:final text) => TextSpan(text: text),
              LinkAddressRun(:final label, :final uri) => _linkSpan(
                label: label,
                uri: uri,
                isExternal: external(uri),
                style: base,
                linkStyle: linkStyle,
              ),
            },
        ],
      ),
      style: base,
    );
  }

  /// A baseline-aligned placeholder holding one link.
  ///
  /// The paragraph scales a placeholder by the text scale when it paints, so
  /// the link reads no scale of its own.
  InlineSpan _linkSpan({
    required String label,
    required Uri uri,
    required bool isExternal,
    required TextStyle style,
    required StratumLinkTextStyle? linkStyle,
  }) => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: MediaQuery.withNoTextScaling(
      // The base wrapper dims nothing (see [dimsWhenDisabled]), so the
      // running text stays untouched; each link's own wrapper draws its
      // normal look faded in gray and reports the disabled node.
      child: StratumDisabled(
        disabled: disabled,
        grayscale: true,
        child: LinkSurface(
          text: label,
          onPressed: () => onLinkPressed(uri),
          isExternal: isExternal,
          externalLabel: externalLabel,
          inlineStyle: style,
          style: linkStyle,
          themeMode: themeMode,
        ),
      ),
    ),
  );

  static bool _isWebUri(Uri uri) =>
      uri.scheme == 'http' || uri.scheme == 'https';
}
