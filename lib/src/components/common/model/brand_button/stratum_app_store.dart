/// The store a download badge points to.
enum StratumAppStore {
  /// The Google Play badge.
  googlePlay,

  /// The Apple App Store badge.
  appStore,

  /// The Mac App Store badge.
  macAppStore,

  /// The Samsung Galaxy Store badge.
  galaxyStore,

  /// The Huawei AppGallery badge.
  appGallery,
}

/// The look of a store badge.
enum StratumAppStoreBadgeStyle {
  /// The store's own brand colors.
  brand,

  /// The theme's input fill with the badge drawn in the theme's icon color.
  outline,
}
