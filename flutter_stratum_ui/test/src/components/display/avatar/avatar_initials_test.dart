import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_initials.dart';
import 'package:flutter_test/flutter_test.dart';

/// One name, whether one letter is asked for, and the initials it gives.
typedef _Case = ({String why, String name, bool single, String initials});

const _cases = <_Case>[
  (
    why: 'two Latin words give the first letter of each',
    name: 'Jane Cooper',
    single: false,
    initials: 'JC',
  ),
  (
    why: 'three words give the first and the last word',
    name: 'Mary Jane Watson',
    single: false,
    initials: 'MW',
  ),
  (
    why: 'one word gives one letter',
    name: 'Cher',
    single: false,
    initials: 'C',
  ),
  (
    why: 'lower-case input is upper-cased',
    name: 'jane cooper',
    single: false,
    initials: 'JC',
  ),
  (
    why: 'a Thai leading vowel is skipped on each word',
    name: 'เพชร แสงทอง',
    single: false,
    initials: 'พส',
  ),
  (
    why: 'Thai vowel and tone marks are dropped',
    name: 'กิตติ์ สุขใจ',
    single: false,
    initials: 'กส',
  ),
  (
    why: 'a Thai tone mark over a base with a spacing vowel is dropped',
    name: 'น้ำใจ',
    single: false,
    initials: 'น',
  ),
  (
    why: 'single asks for one letter of a two-word name',
    name: 'Jane Cooper',
    single: true,
    initials: 'J',
  ),
  (
    why: 'an empty name builds no initials',
    name: '',
    single: false,
    initials: '',
  ),
  (
    why: 'a blank name builds no initials',
    name: '   ',
    single: false,
    initials: '',
  ),
  (
    why: 'extra whitespace around and between words is ignored',
    name: '  Jane   Cooper  ',
    single: false,
    initials: 'JC',
  ),
  (
    why: 'an emoji stays whole',
    name: '👩‍💻 Ada',
    single: false,
    initials: '👩‍💻A',
  ),
  (
    why: 'a decomposed accent stays on its letter',
    name: 'José Álvarez',
    single: false,
    initials: 'JÁ',
  ),
];

void main() {
  for (final c in _cases) {
    test(c.why, () {
      expect(avatarInitials(c.name, single: c.single), c.initials);
    });
  }
}
