/// Which backend a build talks to. Chosen at build time with
/// `--dart-define=FLAVOR=dev` or `prod` (usually through
/// `--dart-define-from-file=env/<flavor>.json`).
enum Flavor {
  /// Local Supabase started from the `ludo-game` migrations.
  dev,

  /// The live `game-night` project.
  prod;

  /// The flavor this build was made with. Defaults to [dev], so a build
  /// without defines can never reach production by accident.
  static Flavor get current =>
      parse(const String.fromEnvironment('FLAVOR', defaultValue: 'dev'));

  /// Reads a flavor name; anything unknown is [dev].
  static Flavor parse(String name) =>
      values.firstWhere((f) => f.name == name, orElse: () => dev);

  bool get isProd => this == prod;
}
