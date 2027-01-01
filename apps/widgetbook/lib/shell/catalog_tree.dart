import 'package:widgetbook/widgetbook.dart';

import 'catalog_section.dart';

/// The page order of each folder that is not sorted by name.
const _folderPageOrder = <String, List<String>>{
  CatalogFolder.buttons: [
    'Button',
    'Split button',
    'Vertical button',
    'Icon button',
    'Reorder handle',
    'Close button',
    'Close drawer button',
    'Modal close button',
    'Delete button',
    'Back button',
    'Back forward button',
    'Emoji button',
    'Filter button',
    'Sort button',
    'Theme toggle button',
    'Social button',
    'Connect wallet button',
    'App store button',
    'Bottom actions',
  ],
  CatalogFolder.accordion: ['Accordion', 'Text accordion', 'Accordion group'],
  CatalogFolder.avatar: ['Circle avatar', 'Squared avatar'],
  CatalogFolder.iconsAndLogos: ['Icons', 'Icon', 'Country flags', 'Payment'],
  CatalogFolder.link: ['Link text', 'Linkified text'],
  CatalogFolder.mediaPlayer: [
    'Video player',
    'Inline audio player',
    'Floated audio player',
  ],
  CatalogFolder.menu: ['Menu item', 'Popup menu'],
  CatalogFolder.checkbox: [
    'Checkbox',
    'Left checkbox',
    'Right checkbox',
    'Checkbox card',
    'Checkbox group',
    'Checkbox tile',
  ],
  CatalogFolder.radio: [
    'Radio',
    'Left radio',
    'Right radio',
    'Radio card',
    'Radio tile',
    'Radio group',
  ],
  CatalogFolder.toggle: [
    'Toggle',
    'Left toggle',
    'Right toggle',
    'Card toggle',
    'Toggle group',
    'Tile toggle',
  ],
  CatalogFolder.alert: ['Alert', 'Inline alert'],
  CatalogFolder.callout: ['Callout', 'Inline callout'],
  CatalogFolder.state: ['State section', 'Empty state section'],
  CatalogFolder.toast: ['Toast', 'Inline toast', 'Compact toast'],
  CatalogFolder.dropdown: [
    'Dropdown',
    'Tag dropdown',
    'Text dropdown',
    'Icon dropdown',
  ],
  CatalogFolder.textInput: ['Text input', 'Tag input', 'Pin input'],
  CatalogFolder.topAndBottomNavigation: [
    'Top navigation',
    'Title top navigation',
    'Search top navigation',
    'Top navigation actions',
  ],
  CatalogFolder.fileUploader: ['Drop zone'],
  CatalogFolder.file: ['File', 'File Icon'],
  CatalogFolder.mediaViewer: ['Media viewer', 'Media preview'],
  CatalogFolder.rating: ['Rating', 'Emoji rating'],
  CatalogFolder.sliderAndRange: [
    'Horizontal slider',
    'Vertical slider',
    'Track horizontal',
    'Track vertical',
  ],
  CatalogFolder.badgesAndTags: [
    'Badge',
    'Counter',
    'Tag',
    'Status dot',
    'Status indicator',
  ],
  CatalogFolder.textAndNumber: ['Number text', 'Address text'],
  CatalogFolder.imageAndVideoPlaceholder: ['Image', 'Video'],
  CatalogFolder.qrCodeAndBarcode: ['QR code', 'Barcode'],
  CatalogFolder.shortcut: [
    'Shortcut group',
    'Shortcut',
    'Large shortcut group',
    'Large shortcut',
  ],
  CatalogFolder.popover: ['Popover container', 'Popover', 'Base popover'],
  CatalogFolder.tooltip: [
    'Rich tooltip',
    'Simple tooltip',
    'Rich tooltip container',
    'Simple tooltip container',
    'Select tooltip',
  ],
  CatalogFolder.chartAndGraphs: [
    'Line chart',
    'Bar chart',
    'Pie chart',
    'Share bar',
    'Chart legend',
    'Chart arrow diff',
    'Chart bar item',
    'Sparkline',
    'Trend text',
  ],
};

/// Sorts [components] into the fixed section order, then by path, then by the
/// folder's listed page order or else by name, so the tree lists every page
/// under its one section.
///
/// Throws an [ArgumentError] naming a component whose path's first segment is
/// no section label, so a page cannot sit outside the ten sections; one whose
/// path and name repeat another's; one with two stories of one name; or one in
/// a folder with a listed page order that does not list its name.
/// Widgetbook's tree keeps the first node of a name and drops the second
/// without an error.
List<Component> orderBySection(List<Component> components) {
  // Validate every component up front: `sort` never compares a one-element
  // list, so a bad path would slip through a comparator-only check.
  final seen = <String>{};
  for (final component in components) {
    _sectionIndex(component);
    final order = _folderPageOrder[component.path];
    if (order != null && !order.contains(component.name)) {
      throw ArgumentError(
        'Page "${component.name}" is not listed in the page order of folder '
        '"${component.path}".',
      );
    }
    if (!seen.add(component.fullPath)) {
      throw ArgumentError(
        'Two pages share "${component.fullPath}": the tree keeps only the '
        'first.',
      );
    }
    final storyNames = <String>{};
    for (final story in component.stories) {
      if (!storyNames.add(story.name)) {
        throw ArgumentError(
          'Page "${component.name}" has two stories named "${story.name}": '
          'the tree keeps only the first.',
        );
      }
    }
  }
  return [...components]..sort((a, b) {
    final bySection = _sectionIndex(a).compareTo(_sectionIndex(b));
    if (bySection != 0) return bySection;
    return _byPathThenPage(a, b);
  });
}

int _byPathThenPage(Component a, Component b) {
  final byPath = a.path.compareTo(b.path);
  if (byPath != 0) return byPath;
  final order = _folderPageOrder[a.path];
  if (order == null) return a.name.compareTo(b.name);
  return order.indexOf(a.name).compareTo(order.indexOf(b.name));
}

int _sectionIndex(Component component) {
  final firstSegment = component.path.split('/').first;
  final index = CatalogSection.fromLabel(firstSegment)?.index;
  if (index == null) {
    throw ArgumentError(
      'Component "${component.name}" sits outside the ten sections: '
      '"$firstSegment" is no section label.',
    );
  }
  return index;
}
