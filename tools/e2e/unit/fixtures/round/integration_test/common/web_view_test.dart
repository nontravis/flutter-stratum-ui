// Fixture for the entry unit tests: read as text, never compiled.
void main() {
  testWidgets('a page on the allowlist and the app trade '
      'messages both ways', (WidgetTester tester) async {
    expect(true, isTrue);
  });

  group('group B, native only', () {
    testWidgets('a native-only case', (WidgetTester tester) async {
      expect(1, equals(1));
    });
  });
}
