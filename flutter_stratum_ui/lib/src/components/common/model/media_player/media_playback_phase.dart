/// How far a playback controller has come with its clip.
enum MediaPlaybackPhase {
  /// Nothing is loaded, and no engine is open.
  idle,

  /// The clip is loading.
  loading,

  /// The clip can play.
  ready,

  /// The load or the playback failed.
  failed,
}
