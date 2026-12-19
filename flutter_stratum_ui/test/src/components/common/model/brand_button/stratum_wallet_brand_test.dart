import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/brand_artwork/generated/stratum_wallet_marks.g.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_hover_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_mark_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_wallet_brand.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/assertion_matchers.dart';

/// A record built from separately allocated lists, so equality cannot pass
/// on the identity of canonical `const` lists.
StratumWalletBrand _custom({
  String name = 'Acme Wallet',
  StratumBrandHoverTone tone = StratumBrandHoverTone.plain,
}) {
  List<StratumBrandMarkLayer> mark() => List.of([
    const StratumBrandMarkLayer(
      artwork: StratumWalletMarks.ledgerPrimary,
      followsForeground: false,
    ),
  ]);
  return StratumWalletBrand(
    name: name,
    filledMark: mark(),
    outlineMark: mark(),
    shadedMark: mark(),
    filledBackground: const Color(0xFF123456),
    filledForeground: const Color(0xFFFFFFFF),
    filledHoverTone: tone,
  );
}

void main() {
  group('StratumWalletBrand', () {
    test('markOf returns the layers of the style asked for', () {
      const brand = StratumWalletBrand.metaMask;

      expect(brand.markOf(StratumBrandButtonStyle.filled), brand.filledMark);
      expect(brand.markOf(StratumBrandButtonStyle.outline), brand.outlineMark);
      expect(brand.markOf(StratumBrandButtonStyle.shaded), brand.shadedMark);
      expect(
        brand.filledMark.single.artwork,
        StratumWalletMarks.metamaskFilledPrimary,
      );
      expect(brand.outlineMark.single.artwork, StratumWalletMarks.metamask);
    });

    test('the MetaMask filled glyph and Ledger outline and shaded follow the '
        'foreground', () {
      expect(
        StratumWalletBrand.metaMask.filledMark.single.followsForeground,
        isTrue,
      );
      expect(
        StratumWalletBrand.metaMask.outlineMark.single.followsForeground,
        isFalse,
      );
      expect(
        StratumWalletBrand.ledger.filledMark.single.followsForeground,
        isFalse,
      );
      for (final style in [
        StratumBrandButtonStyle.outline,
        StratumBrandButtonStyle.shaded,
      ]) {
        expect(
          StratumWalletBrand.ledger.markOf(style).single.followsForeground,
          isTrue,
          reason: 'Ledger $style',
        );
      }
      for (final brand in [
        StratumWalletBrand.coinbaseWallet,
        StratumWalletBrand.walletConnect,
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

    test('outline and shaded share a mark, and filled draws its own', () {
      for (final brand in [
        StratumWalletBrand.metaMask,
        StratumWalletBrand.coinbaseWallet,
        StratumWalletBrand.ledger,
        StratumWalletBrand.walletConnect,
      ]) {
        expect(brand.shadedMark, brand.outlineMark, reason: brand.name);
        expect(brand.filledMark, isNot(brand.outlineMark), reason: brand.name);
      }
    });

    test('each built-in names its brand', () {
      expect(
        {
          StratumWalletBrand.metaMask.name,
          StratumWalletBrand.coinbaseWallet.name,
          StratumWalletBrand.ledger.name,
          StratumWalletBrand.walletConnect.name,
        },
        {'MetaMask', 'Coinbase Wallet', 'Ledger', 'WalletConnect'},
      );
    });

    test('each built-in holds the filled colors its Figma frame draws', () {
      const expected = <(StratumWalletBrand, int, int)>[
        (StratumWalletBrand.metaMask, 0xFFFB8C00, 0xFFFFFFFF),
        (StratumWalletBrand.coinbaseWallet, 0xFF0052FF, 0xFFFFFFFF),
        (StratumWalletBrand.ledger, 0xFF000000, 0xFFFFFFFF),
        (StratumWalletBrand.walletConnect, 0xFF3396FF, 0xFFFFFFFF),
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

    test('an app-built record may leave both filled colors null', () {
      const brand = StratumWalletBrand(
        name: 'Acme Wallet',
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
      final tones = <(StratumWalletBrand, StratumBrandHoverTone)>[
        (StratumWalletBrand.metaMask, StratumBrandHoverTone.plain),
        (StratumWalletBrand.coinbaseWallet, StratumBrandHoverTone.plain),
        (StratumWalletBrand.ledger, StratumBrandHoverTone.reverse),
        (StratumWalletBrand.walletConnect, StratumBrandHoverTone.plain),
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
        throwsAssertionNaming('StratumWalletBrand.name'),
      );
    });
  });
}
