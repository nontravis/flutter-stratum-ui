import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

void main() {
  test('the sections read Foundation to Overlay', () {
    expect(CatalogSection.values.map((s) => s.label), [
      'Foundation',
      'Layout',
      'Utility',
      'Control',
      'Disclosure',
      'Display',
      'Feedback',
      'Form',
      'Navigation',
      'Overlay',
    ]);
  });

  test('the Icons & Logos folder sits under Display', () {
    expect(
      CatalogFolder.iconsAndLogos.split('/').first,
      CatalogSection.display.label,
    );
  });
}
