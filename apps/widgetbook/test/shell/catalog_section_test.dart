import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

void main() {
  test('the sections read Foundation to Overlay, the Figma categories '
      'under separator labels of one length', () {
    expect(CatalogSection.values.map((s) => s.label), [
      'Foundation',
      'Layout',
      'Utility',
      '─── Control ─────────────────',
      '─── Disclosure ──────────────',
      '─── Display ─────────────────',
      '─── Feedback ────────────────',
      '─── Form ────────────────────',
      '─── Navigation ──────────────',
      '─── Overlay ─────────────────',
    ]);
    final separatorLengths = CatalogSection.values
        .skip(CatalogSection.control.index)
        .map((s) => s.label.runes.length)
        .toSet();
    expect(separatorLengths, hasLength(1));
  });

  test('the Avatar folder sits under Display', () {
    expect(CatalogFolder.avatar.split('/').first, CatalogSection.display.label);
  });

  test('the Buttons folder sits under Control', () {
    expect(
      CatalogFolder.buttons.split('/').first,
      CatalogSection.control.label,
    );
  });

  test('the Icons & Logos folder sits under Display', () {
    expect(
      CatalogFolder.iconsAndLogos.split('/').first,
      CatalogSection.display.label,
    );
  });

  test('the Link folder sits under Control and the Accordion folder under '
      'Disclosure', () {
    expect(CatalogFolder.link.split('/').first, CatalogSection.control.label);
    for (final folder in [
      CatalogFolder.checkbox,
      CatalogFolder.radio,
      CatalogFolder.toggle,
      CatalogFolder.chat,
      CatalogFolder.comment,
    ]) {
      expect(folder.split('/').first, CatalogSection.control.label);
    }
    expect(
      CatalogFolder.accordion.split('/').first,
      CatalogSection.disclosure.label,
    );
  });
}
