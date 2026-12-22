// Checks the architecture and design rules from PLAN.md section 4 that the
// analyzer can't express. Runs in CI: `dart run tool/check_rules.dart`.
//
// 1. Layers: which packages each package may import.
// 2. Pure packages: domain, game_engines and core never import Flutter.
// 3. Only packages/data imports Supabase; in the app only lib/bootstrap may import gn_data.
// 4. Design: colours, font sizes and font families are written only in packages/design_system.
// 5. Time: only the Clock in gn_core calls DateTime.now(), so tests can fix the time.
// 6. Size: a source file is at most 400 lines (generated files excluded).
import 'dart:io';

const maxLines = 400;

/// The gn_* packages each package may import. Anything else is a layer break.
const allowed = <String, Set<String>>{
  'packages/core': {},
  'packages/domain': {'gn_core'},
  'packages/game_engines': {'gn_core', 'gn_domain'},
  'packages/nearby': {'gn_core', 'gn_domain', 'gn_game_engines'},
  'packages/voice': {'gn_core', 'gn_domain'},
  'packages/data': {'gn_core', 'gn_domain'},
  'packages/design_system': {'gn_core'},
  'packages/game_render': {
    'gn_core',
    'gn_domain',
    'gn_game_engines',
    'gn_design_system',
  },
  'apps/game': {
    'gn_core',
    'gn_domain',
    'gn_game_engines',
    'gn_nearby',
    'gn_voice',
    'gn_data',
    'gn_design_system',
    'gn_game_render', //
  },
  'apps/widgetbook': {'gn_core', 'gn_design_system', 'gn_game_render'},
  // Only for tests, which may import it from anywhere.
  'packages/testing': {'gn_core', 'gn_design_system'},
};

const pureDart = {
  'packages/core',
  'packages/domain',
  'packages/game_engines',
  'packages/nearby',
  'packages/voice',
};

final _import = RegExp(
  r'''^\s*(?:import|export)\s+['"]package:([a-z_0-9]+)/''',
  multiLine: true,
);
final _design = <RegExp, String>{
  RegExp(r'\bColor\s*\(\s*0x'): 'a Color(0x...) literal',
  RegExp(r'\bColor\.from(?:ARGB|RGBO)\s*\('):
      'a Color.fromARGB/fromRGBO literal',
  RegExp(r'\bColors\.[a-z]'): 'a Material Colors.* constant',
  RegExp(r'\bfontSize\s*:\s*[0-9]'): 'a font size number',
  RegExp(r'''\bfontFamily\s*:\s*['"]'''): 'a font family name',
};

final _now = RegExp(r'\bDateTime\.now\s*\(');
const _clockFile = 'packages/core/lib/src/clock.dart';

void main(List<String> args) {
  final root = Directory(args.isEmpty ? '.' : args.first);
  final problems = check(root);
  for (final p in problems) {
    stderr.writeln(p);
  }
  if (problems.isNotEmpty) {
    stderr.writeln(
      '\n${problems.length} rule problem(s). See PLAN.md section 4.',
    );
    exit(1);
  }
  stdout.writeln('Architecture and design rules: all good.');
}

/// Returns one line per problem, as `path:line: message`.
List<String> check(Directory root) {
  final problems = <String>[];
  for (final MapEntry(key: pkg, value: ok) in allowed.entries) {
    final lib = Directory('${root.path}/$pkg/lib');
    if (!lib.existsSync()) continue;
    final self = _ownName(root, pkg);
    for (final f in lib.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final rel = f.path.substring(root.path.length + 1);
      if (rel.endsWith('.g.dart') ||
          rel.endsWith('.freezed.dart') ||
          rel.contains('/l10n/gen/')) {
        continue;
      }
      final src = f.readAsStringSync();
      final lines = src.split('\n');
      if (lines.isNotEmpty && lines.last.isEmpty) lines.removeLast();
      int lineOf(int offset) => src.substring(0, offset).split('\n').length;

      if (lines.length > maxLines) {
        problems.add(
          '$rel:1: ${lines.length} lines; split it (max $maxLines).',
        );
      }
      for (final m in _import.allMatches(src)) {
        final dep = m.group(1)!;
        final at = '$rel:${lineOf(m.start)}';
        if (dep.startsWith('gn_') && dep != self && !ok.contains(dep)) {
          problems.add(
            '$at: $pkg must not import $dep (layers point down only).',
          );
        }
        if ((dep == 'flutter' || dep == 'material_ui') &&
            pureDart.contains(pkg)) {
          problems.add('$at: $pkg is pure Dart and must not import $dep.');
        }
        if (dep.contains('supabase') && pkg != 'packages/data') {
          problems.add('$at: only packages/data may import $dep.');
        }
        if (dep == 'gn_data' &&
            pkg == 'apps/game' &&
            !rel.startsWith('apps/game/lib/bootstrap/')) {
          problems.add(
            '$at: screens and features reach the backend through use cases; only lib/bootstrap may import gn_data.',
          );
        }
      }
      if (rel != _clockFile) {
        for (final m in _now.allMatches(src)) {
          problems.add(
            '$rel:${lineOf(m.start)}: DateTime.now(); ask a Clock from gn_core instead.',
          );
        }
      }
      if (pkg != 'packages/design_system') {
        for (final MapEntry(key: rx, value: what) in _design.entries) {
          for (final m in rx.allMatches(src)) {
            problems.add(
              '$rel:${lineOf(m.start)}: $what; use a design_system token instead.',
            );
          }
        }
      }
    }
  }
  return problems;
}

/// The package's own name from its pubspec, so it may import itself.
String? _ownName(Directory root, String pkg) {
  final pubspec = File('${root.path}/$pkg/pubspec.yaml');
  if (!pubspec.existsSync()) return null;
  final m = RegExp(
    r'^name:\s*(\S+)',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync());
  return m?.group(1);
}
