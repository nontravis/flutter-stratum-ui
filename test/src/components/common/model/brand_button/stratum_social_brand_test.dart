import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/brand_artwork/generated/stratum_social_marks.g.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_app_store.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_hover_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_mark_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_social_brand.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/assertion_matchers.dart';

/// A record built from separately allocated lists, so equality cannot pass
/// on the identity of canonical `const` lists.
StratumSocialBrand _custom({
  String name = 'Acme',
  StratumBrandHoverTone tone = StratumBrandHoverTone.plain,
}) {
  return StratumSocialBrand(
    name: name,
    filledMark: List.of([
      const StratumBrandMarkLayer(
        artwork: StratumSocialMarks.line,
        followsForeground: false,
      ),
    ]),
    outlineMark: List.of([
      const StratumBrandMarkLayer(
        artwork: StratumSocialMarks.line,
        followsForeground: false,
      ),
    ]),
    shadedMark: List.of([
      const StratumBrandMarkLayer(
        artwork: StratumSocialMarks.line,
        followsForeground: false,
      ),
    ]),
    filledBackground: const Color(0xFF123456),
    filledForeground: const Color(0xFFFFFFFF),
    filledHoverTone: tone,
  );
}

void main() {
  group('the style enums', () {
    test('the brand button style lists filled, outline, shaded in order', () {
      expect(StratumBrandButtonStyle.values, [
        StratumBrandButtonStyle.filled,
        StratumBrandButtonStyle.outline,
        StratumBrandButtonStyle.shaded,
      ]);
    });

    test('the badge style lists brand, outline in order', () {
      expect(StratumAppStoreBadgeStyle.values, [
        StratumAppStoreBadgeStyle.brand,
        StratumAppStoreBadgeStyle.outline,
      ]);
    });

    test('the store lists its five badges in order', () {
      expect(StratumAppStore.values, [
        StratumAppStore.googlePlay,
        StratumAppStore.appStore,
        StratumAppStore.macAppStore,
        StratumAppStore.galaxyStore,
        StratumAppStore.appGallery,
      ]);
    });
  });

  group('StratumSocialBrand', () {
    test('markOf returns the layers of the style asked for', () {
      const brand = StratumSocialBrand.apple;

      expect(brand.markOf(StratumBrandButtonStyle.filled), brand.filledMark);
      expect(brand.markOf(StratumBrandButtonStyle.outline), brand.outlineMark);
      expect(brand.markOf(StratumBrandButtonStyle.shaded), brand.shadedMark);
      expect(
        brand.filledMark.single.artwork,
        StratumSocialMarks.appleFilledPrimary,
      );
      expect(brand.outlineMark.single.artwork, StratumSocialMarks.applePrimary);
    });

    test('a token-bound layer follows the foreground and a fixed one not', () {
      for (final brand in [
        StratumSocialBrand.apple,
        StratumSocialBrand.gitHub,
      ]) {
        for (final style in StratumBrandButtonStyle.values) {
          expect(
            brand.markOf(style).single.followsForeground,
            isTrue,
            reason: '${brand.name} $style',
          );
        }
      }
      expect(StratumSocialBrand.x.filledMark.single.followsForeground, isFalse);
      for (final style in [
        StratumBrandButtonStyle.outline,
        StratumBrandButtonStyle.shaded,
      ]) {
        expect(
          StratumSocialBrand.x.markOf(style).single.followsForeground,
          isTrue,
          reason: 'X $style',
        );
      }
      for (final brand in [
        StratumSocialBrand.google,
        StratumSocialBrand.facebook,
        StratumSocialBrand.microsoft,
        StratumSocialBrand.line,
      ]) {
        for (final style in StratumBrandButtonStyle.values) {
          expect(
            brand.markOf(style).single.followsForeground,
            isFalse,
            reason: '${brand.name} $style',
          );
        }
      }
    });

    test('outline and shaded share a mark, and filled differs where drawn', () {
      for (final brand in [
        StratumSocialBrand.google,
        StratumSocialBrand.x,
        StratumSocialBrand.facebook,
        StratumSocialBrand.apple,
        StratumSocialBrand.gitHub,
        StratumSocialBrand.microsoft,
        StratumSocialBrand.line,
      ]) {
        expect(brand.shadedMark, brand.outlineMark, reason: brand.name);
      }
      expect(
        StratumSocialBrand.x.filledMark.single.artwork,
        StratumSocialMarks.twitterFilled,
      );
      expect(
        StratumSocialBrand.google.filledMark,
        StratumSocialBrand.google.outlineMark,
      );
    });

    test('each built-in names its brand', () {
      expect(
        {
          StratumSocialBrand.google.name,
          StratumSocialBrand.x.name,
          StratumSocialBrand.facebook.name,
          StratumSocialBrand.apple.name,
          StratumSocialBrand.gitHub.name,
          StratumSocialBrand.microsoft.name,
          StratumSocialBrand.line.name,
        },
        {'Google', 'X', 'Facebook', 'Apple', 'GitHub', 'Microsoft', 'LINE'},
      );
    });

    test('each built-in holds the filled colors its Figma frame draws', () {
      const expected = <(StratumSocialBrand, int, int)>[
        (StratumSocialBrand.google, 0xFF131314, 0xFFFFFFFF),
        (StratumSocialBrand.x, 0xFF000000, 0xFFFFFFFF),
        (StratumSocialBrand.facebook, 0xFF1877F2, 0xFFFFFFFF),
        (StratumSocialBrand.microsoft, 0xFF0067B8, 0xFFFFFFFF),
        (StratumSocialBrand.line, 0xFF00C300, 0xFFFFFFFF),
      ];
      for (final (brand, background, foreground) in expected) {
        expect(
          brand.filledBackground,
          Color(background),
          reason: '${brand.name} background',
        );
        expect(
          brand.filledForeground,
          Color(foreground),
          reason: '${brand.name} foreground',
        );
      }
    });

    test('Apple and GitHub leave both filled colors null for the theme', () {
      for (final brand in [
        StratumSocialBrand.apple,
        StratumSocialBrand.gitHub,
      ]) {
        expect(brand.filledBackground, isNull, reason: brand.name);
        expect(brand.filledForeground, isNull, reason: brand.name);
      }
    });

    test('an app-built record may leave both filled colors null', () {
      const brand = StratumSocialBrand(
        name: 'Acme',
        filledMark: [],
        outlineMark: [],
        shadedMark: [],
      );

      expect(brand.filledBackground, isNull);
      expect(brand.filledForeground, isNull);
    });

    test('two records built from the same values are equal', () {
      expect(_custom(), _custom());
      expect(_custom().hashCode, _custom().hashCode);
      expect(_custom(), isNot(_custom(name: 'Other')));
    });

    test('each built-in carries the hover tone its filled frame binds', () {
      final tones = <(StratumSocialBrand, StratumBrandHoverTone)>[
        (StratumSocialBrand.google, StratumBrandHoverTone.reverse),
        (StratumSocialBrand.x, StratumBrandHoverTone.reverse),
        (StratumSocialBrand.facebook, StratumBrandHoverTone.plain),
        (StratumSocialBrand.apple, StratumBrandHoverTone.reverse),
        (StratumSocialBrand.gitHub, StratumBrandHoverTone.reverse),
        (StratumSocialBrand.microsoft, StratumBrandHoverTone.plain),
        (StratumSocialBrand.line, StratumBrandHoverTone.light),
      ];
      for (final (brand, tone) in tones) {
        expect(brand.filledHoverTone, tone, reason: brand.name);
      }
    });

    test('a record leaves its filled hover tone plain and the tone counts '
        'in equality', () {
      expect(_custom().filledHoverTone, StratumBrandHoverTone.plain);
      expect(_custom(), isNot(_custom(tone: StratumBrandHoverTone.light)));
    });

    test('an empty name asserts in debug, naming the record', () {
      expect(
        () => _custom(name: ''),
        throwsAssertionNaming('StratumSocialBrand.name'),
      );
    });
  });
}
