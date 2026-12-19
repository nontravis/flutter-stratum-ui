// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'linkified_text.stories.dart';

const _$usage = <CatalogUsage>[
  ShowUsage(
    code: 'LinkifiedText(\n  text: \'Read the [terms](https://example.com/terms) or write to help@example.com.\',\n  onLinkPressed: (uri) {\n    const allowed = {\'http\', \'https\', \'mailto\'};\n    if (!allowed.contains(uri.scheme)) return;\n    // Open the address with your own launcher; Stratum never opens one.\n  },\n)',
    caption: 'Opens only the schemes it expects: the address comes from the text as\nwritten and a link\'s label may differ from it.',
    build: _example,
  ),
];
