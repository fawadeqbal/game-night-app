/// Screen widths and heights where the layout changes (DESIGN_TOKENS.md §5).
abstract final class Breakpoints {
  static const double tiny = 340;
  static const double xSmall = 360;
  static const double small = 380;
  static const double compact = 400;
  static const double medium = 420;
  static const double tablet = 600;
  static const double wide = 900;

  static const double shortLandscape = 560;
  static const double short = 700;

  /// The game frame's height steps (css/frame.css).
  static const double frameTiny = 640;
  static const double frameShort = 760;
  static const double frameTall = 800;
}
