const _controlLabel = '─── Control ─────────────────';
const _disclosureLabel = '─── Disclosure ──────────────';
const _displayLabel = '─── Display ─────────────────';
const _feedbackLabel = '─── Feedback ────────────────';
const _formLabel = '─── Form ────────────────────';
const _foundationLabel = 'Foundation';
const _layoutLabel = 'Layout';
const _navigationLabel = '─── Navigation ──────────────';
const _overlayLabel = '─── Overlay ─────────────────';

/// The path of a catalog folder that lists its pages in a set order.
abstract final class CatalogFolder {
  /// The Control folder holding the Button, Split button, Vertical button, and
  /// Icon button pages, as the Figma file groups them on its Buttons page.
  static const buttons = '$_controlLabel/Buttons';

  /// The Control folder holding the Link text and Linkified text pages, as the
  /// Figma file groups them on its Link page.
  static const link = '$_controlLabel/Link';

  /// The Control folder holding the Video player, Inline audio player, and
  /// Floated audio player pages, as the Figma file groups them on its Media
  /// player page.
  static const mediaPlayer = '$_controlLabel/Media player';

  /// The Control folder holding the Menu item and Popup menu pages, as the
  /// Figma file groups them on its Menu page.
  static const menu = '$_controlLabel/Menu';

  /// The Control folder holding the Checkbox, Left checkbox, Right checkbox,
  /// Checkbox card, Checkbox group, and Checkbox tile pages, as the Figma file
  /// groups them on its Checkbox page.
  static const checkbox = '$_controlLabel/Checkbox';

  /// The Control folder holding the Radio, Left radio, Right radio, Radio
  /// card, Radio tile, and Radio group pages, as the Figma file groups them on
  /// its Radio page.
  static const radio = '$_controlLabel/Radio';

  /// The Control folder holding the Toggle, Left toggle, Right toggle, Card
  /// toggle, Toggle group, and Tile toggle pages, as the Figma file groups
  /// them on its Toggle page.
  static const toggle = '$_controlLabel/Toggle';

  /// The Control folder holding the Chat view, Chat message, Chat message
  /// input, Chat tools, Chat status, Chat divider, File attachment, and Media
  /// attachment pages.
  static const chat = '$_controlLabel/Chat';

  /// The Control folder holding the Comment, Comment form, and Comments block
  /// pages.
  static const comment = '$_controlLabel/Comment';

  /// The Disclosure folder holding the Accordion, Text accordion, and
  /// Accordion group pages, as the Figma file groups them on its Accordion
  /// page.
  static const accordion = '$_disclosureLabel/Accordion';

  /// The Display folder holding the Circle avatar and Squared avatar pages,
  /// as the Figma file groups them on its Avatar page.
  static const avatar = '$_displayLabel/Avatar';

  /// The Display folder holding the icon, country flag, and payment pages.
  static const iconsAndLogos = '$_displayLabel/Icons & Logos';

  /// The Display folder holding the File and File Icon pages, as the Figma
  /// file groups them on its File page.
  static const file = '$_displayLabel/File';

  /// The Display folder holding the line, bar, and pie chart pages and the
  /// legend, arrow diff, and bar item pages, as the Figma file groups them on
  /// its Chart & Graphs page.
  static const chartAndGraphs = '$_displayLabel/Chart & Graphs';

  /// The Display folder holding the Number text page, named for the Figma
  /// file's Text and Number page.
  static const textAndNumber = '$_displayLabel/Text and Number';

  /// The Control folder holding the Rating and Emoji rating pages, as the Figma
  /// file groups them on its Rating page.
  static const rating = '$_controlLabel/Rating';

  /// The Control folder holding the Horizontal slider, Vertical slider, Track
  /// horizontal, and Track vertical pages, as the Figma file groups them on its
  /// Slider, range page.
  static const sliderAndRange = '$_controlLabel/Slider, range';

  /// The Display folder holding the Badge, Counter, Tag, Status dot, and Status
  /// indicator pages, as the Figma file groups them on its Badges & Tags page.
  static const badgesAndTags = '$_displayLabel/Badges & Tags';

  /// The Display folder holding the Image and Video pages, as the Figma file
  /// groups them on its Image & Video Placeholder page.
  static const imageAndVideoPlaceholder =
      '$_displayLabel/Image & Video Placeholder';

  /// The Display folder holding the QR code and Barcode pages, as the Figma
  /// file groups them on its QR code & Barcode page.
  static const qrCodeAndBarcode = '$_displayLabel/QR code & Barcode';

  /// The Display folder holding the Shortcut group, Shortcut, Large shortcut
  /// group, and Large shortcut pages, as the Figma file groups them on its
  /// Shortcut page.
  static const shortcut = '$_displayLabel/Shortcut';

  /// The Foundation folder holding the layout primitive pages, such as
  /// ColumnLayout and RowLayout, that every component builds on.
  static const layoutPrimitives = '$_foundationLabel/Layout primitives';

  /// The Overlay folder holding the Popover container, Popover, and Base
  /// popover pages, as the Figma file groups them on its Popover page; Base
  /// popover comes from that page's Parts section and follows the drawn pages.
  static const popover = '$_overlayLabel/Popover';

  /// The Overlay folder holding the Rich tooltip, Simple tooltip, Rich tooltip
  /// container, Simple tooltip container, and Select tooltip pages, as the
  /// Figma file groups them on its Tooltip page.
  static const tooltip = '$_overlayLabel/Tooltip';

  /// The Display folder holding the Media viewer and Media preview pages, as
  /// the Figma file groups them on its Media viewer page.
  static const mediaViewer = '$_displayLabel/Media viewer';

  /// The Feedback folder holding the Alert and Inline alert pages, as the
  /// Figma file groups them on its Alert page.
  static const alert = '$_feedbackLabel/Alert';

  /// The Feedback folder holding the Callout and Inline callout pages, as the
  /// Figma file groups them on its Callout page.
  static const callout = '$_feedbackLabel/Callout';

  /// The Feedback folder holding the twelve Loading pages, as the Figma file
  /// groups them on its Loading page.
  static const loading = '$_feedbackLabel/Loading';

  /// The Feedback folder holding the State section and Empty state section
  /// pages, as the Figma file groups them on its State page.
  static const state = '$_feedbackLabel/State';

  /// The Feedback folder holding the Toast, Inline toast, and Compact toast
  /// pages, as the Figma file groups them on its Toast page.
  static const toast = '$_feedbackLabel/Toast';

  /// The Form folder holding the Dropdown, Tag dropdown, Text dropdown, and
  /// Icon dropdown pages, as the Figma file groups them on its Dropdown page.
  static const dropdown = '$_formLabel/Dropdown';

  /// The Form folder holding the Text input, Tag input, and Pin input pages,
  /// as the Figma file groups them on its Text input page.
  static const textInput = '$_formLabel/Text input';

  /// The Form folder holding the Drop zone page, and later the File drop zone
  /// and File uploader pages, as the Figma file groups them on its File
  /// uploader page.
  static const fileUploader = '$_formLabel/File uploader';

  /// The Navigation folder holding the top navigation pages, as the Figma file
  /// draws them on its Navigation: top & bottom page.
  static const topAndBottomNavigation =
      '$_navigationLabel/Top and bottom navigation';
}

/// One top-level section of the catalog tree, in the fixed display order
/// Foundation to Overlay.
///
/// The seven Figma-category sections carry a Figma-style separator label,
/// padded with dashes to one length so their trailing rules end near one edge.
enum CatalogSection {
  foundation(_foundationLabel),
  layout(_layoutLabel),
  utility('Utility'),
  control(_controlLabel),
  disclosure(_disclosureLabel),
  display(_displayLabel),
  feedback(_feedbackLabel),
  form(_formLabel),
  navigation(_navigationLabel),
  overlay(_overlayLabel);

  const CatalogSection(this.label);

  /// The section's tree-folder name, equal to the first path segment every
  /// page under it carries.
  final String label;

  /// The section whose [label] equals [segment], or null when the segment is
  /// no section label.
  static CatalogSection? fromLabel(String segment) {
    for (final section in values) {
      if (section.label == segment) return section;
    }
    return null;
  }
}
