/// A recipe app that may refuse to close; the recipes list asks it first.
abstract interface class LeaveCheckedRecipe {
  /// Whether the recipe may close now; it may ask the EndUser.
  Future<bool> confirmLeave();
}
