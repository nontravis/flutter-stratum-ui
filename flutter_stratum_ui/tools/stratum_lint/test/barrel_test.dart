import 'package:stratum_lint/src/barrel.dart';
import 'package:test/test.dart';

void main() {
  test('a path is read once however often it is asked about', () {
    final cache = BarrelCache();
    var reads = 0;
    String read() {
      reads++;
      return "export 'a.dart';";
    }

    expect(cache.isBarrel('lib/a.dart', read), isTrue);
    expect(cache.isBarrel('lib/a.dart', read), isTrue);
    expect(reads, 1);
  });

  test('a file that declares nothing but exports is a barrel', () {
    final cache = BarrelCache();

    expect(cache.isBarrel('a', () => "library;\nexport 'a.dart';"), isTrue);
    expect(cache.isBarrel('b', () => "export 'a.dart';\nclass A {}"), isFalse);
    expect(cache.isBarrel('c', () => 'class A {}'), isFalse);
  });
}
