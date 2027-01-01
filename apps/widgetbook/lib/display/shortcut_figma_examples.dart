import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Examples

/// The Figma examples of the large shortcut group, in Figma order.
final List<GalleryExample> largeShortcutGroupExamples = [
  (
    caption: 'Copy',
    build: (context) => _named(
      context,
      _copy,
      const StratumLargeShortcutGroup(
        keys: [StratumKey.command(), StratumKey.character('C')],
        showBackground: false,
      ),
    ),
  ),
  (
    caption: 'Paste without the style',
    build: (context) => _named(
      context,
      _pastePlain,
      const StratumLargeShortcutGroup(
        keys: [
          StratumKey.shift(),
          StratumKey.command(),
          StratumKey.character('V'),
        ],
        darkKeys: true,
      ),
    ),
  ),
];

/// The Figma examples of the shortcut group, in Figma order.
final List<GalleryExample> shortcutGroupExamples = [
  (
    caption: 'Save every file',
    build: (context) => _named(
      context,
      _saveAll,
      const StratumShortcutGroup(
        keys: [
          StratumKey.command(),
          StratumKey.option(),
          StratumKey.character('S'),
        ],
        size: WidgetSize.large,
      ),
    ),
  ),
  (
    caption: 'Save a copy on Windows',
    build: (context) => _named(
      context,
      _saveCopy,
      const StratumShortcutGroup(
        keys: [
          StratumKey.control(),
          StratumKey.shift(),
          StratumKey.character('S'),
        ],
        size: WidgetSize.large,
      ),
    ),
  ),
];

// MARK: - Texts

const _copy = SampleText(th: 'คัดลอก', en: 'Copy');
const _pastePlain = SampleText(
  th: 'วางโดยไม่เอารูปแบบ',
  en: 'Paste without the style',
);
const _saveAll = SampleText(th: 'บันทึกทุกไฟล์', en: 'Save every file');
const _saveCopy = SampleText(
  th: 'บันทึกสำเนาบน Windows',
  en: 'Save a copy on Windows',
);

// MARK: - Drawings

/// [keys] under [name], which a screen reader reads before the key names.
Widget _named(BuildContext context, SampleText name, Widget keys) => Semantics(
  container: true,
  explicitChildNodes: true,
  label: name.of(context),
  child: keys,
);
