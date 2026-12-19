import 'dart:ui' show Color;

import 'package:flutter_stratum_ui/src/components/common/brand_artwork/generated/stratum_wallet_marks.g.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_hover_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_mark_layer.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_wallet_brand.freezed.dart';

/// One crypto wallet: its name, its mark for each style, and the colors of
/// its filled button.
///
/// The record holds no label text: a button reads its built-in label and
/// fills it with [name].
@valueModel
abstract class StratumWalletBrand with _$StratumWalletBrand {
  /// Creates a wallet called [name], a proper noun shown untranslated.
  ///
  /// [filledBackground] and [filledForeground] are the filled style's colors.
  @Assert('name != ""', 'StratumWalletBrand.name must not be empty')
  const factory({
    /// The wallet's name, shown untranslated.
    required String name,

    /// The mark layers of the filled style; pass a list you never mutate.
    required List<StratumBrandMarkLayer> filledMark,

    /// The mark layers of the outline style; pass a list you never mutate.
    required List<StratumBrandMarkLayer> outlineMark,

    /// The mark layers of the shaded style; pass a list you never mutate.
    required List<StratumBrandMarkLayer> shadedMark,

    /// The fill of the filled style; null takes the theme's filled button
    /// fill.
    Color? filledBackground,

    /// The label color of the filled style; null takes the theme's filled
    /// button label color.
    Color? filledForeground,

    /// The theme tier the filled style lays over its fill while hovered or
    /// pressed; a record that leaves both filled colors null ignores it.
    @Default(StratumBrandHoverTone.plain) StratumBrandHoverTone filledHoverTone,
  }) = _StratumWalletBrand;

  const new _();

  /// MetaMask.
  static const metaMask = StratumWalletBrand(
    name: 'MetaMask',
    filledHoverTone: StratumBrandHoverTone.plain,
    filledMark: [
      StratumBrandMarkLayer(
        artwork: StratumWalletMarks.metamaskFilledPrimary,
        followsForeground: true,
      ),
    ],
    outlineMark: _metaMask,
    shadedMark: _metaMask,
    filledBackground: Color(0xFFFB8C00),
    filledForeground: Color(0xFFFFFFFF),
  );

  /// Coinbase Wallet.
  static const coinbaseWallet = StratumWalletBrand(
    name: 'Coinbase Wallet',
    filledHoverTone: StratumBrandHoverTone.plain,
    filledMark: [
      StratumBrandMarkLayer(
        artwork: StratumWalletMarks.coinbaseWalletFilled,
        followsForeground: false,
      ),
    ],
    outlineMark: _coinbaseWallet,
    shadedMark: _coinbaseWallet,
    filledBackground: Color(0xFF0052FF),
    filledForeground: Color(0xFFFFFFFF),
  );

  /// Ledger.
  static const ledger = StratumWalletBrand(
    name: 'Ledger',
    filledHoverTone: StratumBrandHoverTone.reverse,
    filledMark: [
      StratumBrandMarkLayer(
        artwork: StratumWalletMarks.ledgerFilled,
        followsForeground: false,
      ),
    ],
    outlineMark: _ledger,
    shadedMark: _ledger,
    filledBackground: Color(0xFF000000),
    filledForeground: Color(0xFFFFFFFF),
  );

  /// WalletConnect.
  static const walletConnect = StratumWalletBrand(
    name: 'WalletConnect',
    filledHoverTone: StratumBrandHoverTone.plain,
    filledMark: [
      StratumBrandMarkLayer(
        artwork: StratumWalletMarks.walletconnectFilled,
        followsForeground: false,
      ),
    ],
    outlineMark: _walletConnect,
    shadedMark: _walletConnect,
    filledBackground: Color(0xFF3396FF),
    filledForeground: Color(0xFFFFFFFF),
  );

  /// The layers of the mark [style] draws.
  List<StratumBrandMarkLayer> markOf(StratumBrandButtonStyle style) {
    return switch (style) {
      StratumBrandButtonStyle.filled => filledMark,
      StratumBrandButtonStyle.outline => outlineMark,
      StratumBrandButtonStyle.shaded => shadedMark,
    };
  }
}

const _metaMask = [
  StratumBrandMarkLayer(
    artwork: StratumWalletMarks.metamask,
    followsForeground: false,
  ),
];

const _coinbaseWallet = [
  StratumBrandMarkLayer(
    artwork: StratumWalletMarks.coinbaseWallet,
    followsForeground: false,
  ),
];

const _ledger = [
  StratumBrandMarkLayer(
    artwork: StratumWalletMarks.ledgerPrimary,
    followsForeground: true,
  ),
];

const _walletConnect = [
  StratumBrandMarkLayer(
    artwork: StratumWalletMarks.walletconnect,
    followsForeground: false,
  ),
];
