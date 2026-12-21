/// Where the backend is. Values come from `--dart-define` at build time and
/// are never committed:
///
/// ```
/// flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
/// ```
final class BackendConfig {
  const BackendConfig({required this.url, required this.anonKey});

  factory BackendConfig.fromEnvironment() => const BackendConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    anonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  final String url;
  final String anonKey;

  bool get isComplete => url.isNotEmpty && anonKey.isNotEmpty;
}
