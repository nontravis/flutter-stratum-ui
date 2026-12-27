import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_row_tap_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Examples

/// The Figma examples of the tree view, in Figma order.
final List<GalleryExample> treeViewExamples = [
  _tree(
    "A project's files, one folder loading",
    nodesOf: _projectFiles,
    open: {'src', 'src/a11y', 'src/index'},
    height: 384,
    selected: 'utils',
    showGuideLines: true,
    showExpandButton: StratumTreeExpandButtonMode.always,
    rowTapAction: StratumTreeRowTapAction.toggle,
  ),
  _tree(
    'The outline of a page builder',
    nodesOf: _pageOutline,
    open: {
      'section-1',
      'section-1/column',
      'section-2',
      'section-3',
      'section-3/column',
    },
    height: 576,
    showGuideLines: true,
  ),
  _tree(
    'A music library with file sizes',
    nodesOf: _musicLibrary,
    open: {'music', 'music/itunes'},
    height: 592,
  ),
  _tree(
    'Mail folders with unread counts',
    nodesOf: _mailFolders,
    open: {'categories'},
    height: 336,
    selected: 'sent',
  ),
];

// MARK: - Live example

/// One live Tree view example of the gallery, drawn LARGE and 280 px wide.
class TreeFigmaExample extends StatefulWidget {
  const TreeFigmaExample({
    super.key,
    required this.nodesOf,
    required this.open,
    required this.height,
    this.selected,
    this.showGuideLines = false,
    this.showExpandButton = StratumTreeExpandButtonMode.onHover,
    this.rowTapAction = StratumTreeRowTapAction.select,
  });

  /// Builds the rows; `open` holds the ids of the open folders, so an icon
  /// can follow them.
  final List<StratumTreeNode> Function(BuildContext context, Set<String> open)
  nodesOf;

  /// The ids of the folders open at the start.
  final Set<String> open;

  /// The height of the box in px.
  final double height;

  /// The id of the row selected at the start.
  final String? selected;

  final bool showGuideLines;

  final StratumTreeExpandButtonMode showExpandButton;

  final StratumTreeRowTapAction rowTapAction;

  @override
  State<TreeFigmaExample> createState() => _TreeFigmaExampleState();
}

class _TreeFigmaExampleState extends State<TreeFigmaExample> {
  static const _width = 280.0;

  late Set<String> _open = widget.open;
  late String? _selected = widget.selected;

  @override
  Widget build(BuildContext context) {
    final nodes = widget.nodesOf(context, _open);
    return ContainerLayout(
      style: WidgetStyle(width: _width, height: widget.height),
      child: StratumTreeView(
        size: WidgetSize.large,
        nodes: nodes,
        expandedIds: _open,
        selectedId: _selected,
        showGuideLines: widget.showGuideLines,
        showExpandButton: widget.showExpandButton,
        rowTapAction: widget.rowTapAction,
        onSelected: (id) => setState(() => _selected = id),
        onExpandChanged: (id, expanded) {
          if (_awaitsChildren(nodes, id)) return;
          setState(
            () => _open = {
              for (final open in _open)
                if (open != id) open,
              if (expanded) id,
            },
          );
        },
      ),
    );
  }
}

/// Whether the node [id] is loading with no children to show yet.
bool _awaitsChildren(List<StratumTreeNode> nodes, String id) => nodes.any(
  (node) => node.id == id
      ? node.loading && node.children.isEmpty
      : _awaitsChildren(node.children, id),
);

GalleryExample _tree(
  String caption, {
  required List<StratumTreeNode> Function(
    BuildContext context,
    Set<String> open,
  )
  nodesOf,
  required Set<String> open,
  required double height,
  String? selected,
  bool showGuideLines = false,
  StratumTreeExpandButtonMode showExpandButton =
      StratumTreeExpandButtonMode.onHover,
  StratumTreeRowTapAction rowTapAction = StratumTreeRowTapAction.select,
}) => (
  caption: caption,
  build: (_) => TreeFigmaExample(
    nodesOf: nodesOf,
    open: open,
    height: height,
    selected: selected,
    showGuideLines: showGuideLines,
    showExpandButton: showExpandButton,
    rowTapAction: rowTapAction,
  ),
);

// MARK: - Texts

const _section = SampleText(th: 'ส่วน', en: 'Section');
const _column = SampleText(th: 'คอลัมน์', en: 'Column');
const _welcome = SampleText(th: 'ยินดีต้อนรับ', en: 'Welcome');
const _button = SampleText(th: 'ปุ่ม', en: 'Button');
const _drivePeople = SampleText(
  th: 'พาผู้คนไปยังสินค้าและบริการของคุณ',
  en: 'Drive people to your products and services',
);
const _showOff = SampleText(
  th: 'อวดลูกค้าที่พึงพอใจของคุณ',
  en: 'Show off your happy customers',
);
const _imageGallery = SampleText(th: 'แกลเลอรีรูปภาพ', en: 'Image gallery');
const _contactUs = SampleText(th: 'ติดต่อเรา', en: 'Contact us');
const _music = SampleText(th: 'เพลง', en: 'Music');
const _pictures = SampleText(th: 'รูปภาพ', en: 'Pictures');
const _inbox = SampleText(th: 'กล่องจดหมาย', en: 'Inbox');
const _sent = SampleText(th: 'ส่งแล้ว', en: 'Sent');
const _categories = SampleText(th: 'หมวดหมู่', en: 'Categories');
const _social = SampleText(th: 'โซเชียล', en: 'Social');
const _updates = SampleText(th: 'อัปเดต', en: 'Updates');
const _forums = SampleText(th: 'ฟอรัม', en: 'Forums');
const _promotions = SampleText(th: 'โปรโมชัน', en: 'Promotions');

// MARK: - Tree nodes

/// A node that shows the last part of its path [id] unless [label] is given.
StratumTreeNode _node(
  String id,
  IconData icon, {
  String? label,
  String? size,
  String? count,
  List<StratumTreeNode> children = const [],
}) => StratumTreeNode(
  id: id,
  label: label ?? id.split('/').last,
  icon: Icon(icon),
  bottomCaption: size,
  trailingCaption: count,
  children: children,
);

List<StratumTreeNode> _projectFiles(BuildContext context, Set<String> open) {
  StratumTreeNode folder(String id, List<StratumTreeNode> children) => _node(
    id,
    open.contains(id)
        ? PhosphorIconsLight.folderOpen
        : PhosphorIconsLight.folder,
    children: children,
  );
  return [
    folder('src', [
      folder('src/a11y', [
        _node('src/a11y/README.md', PhosphorIconsLight.fileText),
      ]),
      folder('src/index', [
        _node('src/index/index.html', PhosphorIconsLight.fileHtml),
      ]),
    ]),
    folder('interactions', [
      _node('interactions/focus.ts', PhosphorIconsLight.fileText),
    ]),
    folder('utils', const []).copyWith(expandable: true, loading: true),
    _node('styles.css', PhosphorIconsLight.fileCss),
  ];
}

List<StratumTreeNode> _pageOutline(BuildContext context, Set<String> open) {
  StratumTreeNode section(String id, List<StratumTreeNode> children) => _node(
    id,
    PhosphorIconsRegular.layout,
    label: _section.of(context),
    children: children,
  );
  StratumTreeNode column(String id, List<StratumTreeNode> children) => _node(
    id,
    PhosphorIconsRegular.squareHalf,
    label: _column.of(context),
    children: children,
  );
  StratumTreeNode text(String id, SampleText label) =>
      _node(id, PhosphorIconsRegular.textAlignLeft, label: label.of(context));
  StratumTreeNode button(String id) =>
      _node(id, PhosphorIconsRegular.cursorClick, label: _button.of(context));
  return [
    section('section-1', [
      column('section-1/column', [text('section-1/column/welcome', _welcome)]),
      button('section-1/button'),
    ]),
    section('section-2', [
      text('section-2/drive-people', _drivePeople),
      button('section-2/button'),
    ]),
    section('section-3', [
      column('section-3/column', [
        text('section-3/column/show-off', _showOff),
        _node(
          'section-3/column/image-gallery',
          PhosphorIconsRegular.imagesSquare,
          label: _imageGallery.of(context),
        ),
      ]),
    ]),
    section('section-4', [text('section-4/contact-us', _contactUs)]),
  ];
}

List<StratumTreeNode> _musicLibrary(BuildContext context, Set<String> open) {
  final folderIcon = Icon(
    PhosphorIconsFill.folder,
    color: context.theme.color.icon.color.brand,
  );
  StratumTreeNode folder(
    String id,
    String label,
    List<StratumTreeNode> children,
  ) => StratumTreeNode(
    id: id,
    label: label,
    icon: folderIcon,
    children: children,
  );
  StratumTreeNode audio(String id, {String? size}) =>
      _node(id, PhosphorIconsLight.fileAudio, size: size);
  return [
    folder('music', _music.of(context), [
      folder('music/garageband', 'GarageBand', [
        audio('music/garageband/Demo.band'),
      ]),
      folder('music/itunes', 'iTunes', [
        folder('music/itunes/album-artwork', 'Album Artwork', [
          _node(
            'music/itunes/album-artwork/Cover.jpg',
            PhosphorIconsLight.fileImage,
          ),
        ]),
        audio('music/itunes/iTunes Library', size: '3 MB'),
        audio('music/itunes/iTunes Library Extras', size: '202 KB'),
        audio('music/itunes/iTunes Library Genius', size: '3 MB'),
        folder('music/itunes/itunes-music', 'iTunes Music', [
          audio('music/itunes/itunes-music/Track 01.m4a'),
        ]),
        _node(
          'music/itunes/iTunes Music Library',
          PhosphorIconsLight.fileText,
          size: '2.5 MB',
        ),
        folder('music/itunes/mobile-applications', 'Mobile Applications', [
          _node(
            'music/itunes/mobile-applications/GarageBand.ipa',
            PhosphorIconsLight.file,
          ),
        ]),
      ]),
    ]),
    folder('pictures', _pictures.of(context), [
      _node('pictures/Holiday.jpg', PhosphorIconsLight.fileImage),
    ]),
  ];
}

List<StratumTreeNode> _mailFolders(BuildContext context, Set<String> open) => [
  _node(
    'inbox',
    PhosphorIconsLight.tray,
    label: _inbox.of(context),
    count: '3,592',
  ),
  _node('sent', PhosphorIconsLight.paperPlaneRight, label: _sent.of(context)),
  _node(
    'categories',
    PhosphorIconsLight.folders,
    label: _categories.of(context),
    children: [
      _node(
        'categories/social',
        PhosphorIconsLight.users,
        label: _social.of(context),
        count: '470',
      ),
      _node(
        'categories/updates',
        PhosphorIconsLight.info,
        label: _updates.of(context),
        count: '3,533',
      ),
      _node(
        'categories/forums',
        PhosphorIconsLight.chats,
        label: _forums.of(context),
      ),
      _node(
        'categories/promotions',
        PhosphorIconsLight.tag,
        label: _promotions.of(context),
        count: '5,151',
      ),
    ],
  ),
];
