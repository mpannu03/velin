/// Corner radii. Desktop apps use tighter corners than Material's mobile
/// defaults (12–28px), which look bubbly next to native window chrome.
abstract final class AppRadius {
  /// A document page or cover.
  static const page = 3.0;
  static const sm = 4.0;
  static const md = 6.0;
  static const lg = 8.0;
  static const xl = 10.0;

  /// The content sheet's corner inside the window frame.
  static const sheet = 14.0;
}
