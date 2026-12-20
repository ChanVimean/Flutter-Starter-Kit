import 'dart:convert';
import 'dart:io';

const backup = '.starter-setup/last.json';
const gradle = 'android/app/build.gradle.kts';
const manifest = 'android/app/src/main/AndroidManifest.xml';
const plist = 'ios/Runner/Info.plist';
const project = 'ios/Runner.xcodeproj/project.pbxproj';
const pubspec = 'pubspec.yaml';
final before = <String, String>{};
final after = <String, String>{};

void ensure(bool ok, String reason) {
  if (!ok) throw StateError(reason);
}

String read(String path) {
  ensure(
    !path.startsWith('/') &&
        !path.contains('..') &&
        !path.contains(':') &&
        !path.contains(r'\'),
    'Invalid path',
  );
  var part = '';
  for (final segment in path.split('/')) {
    part = part.isEmpty ? segment : '$part/$segment';
    ensure(!Link(part).existsSync(), 'Refusing symbolic link $part');
  }
  return File(path).readAsStringSync();
}

void edit(String path, String Function(String) transform) {
  final old = read(path);
  final next = transform(old);
  if (next != old) {
    before[path] = old;
    after[path] = next;
  }
}

String field(
  String text,
  String pattern,
  String Function(String) value, {
  int count = 1,
}) {
  final re = RegExp(pattern, multiLine: true);
  ensure(
    re.allMatches(text).length == count,
    'Unexpected project layout for $pattern. No changes applied.',
  );
  return text.replaceAllMapped(re, (m) => '${m[1]}${value(m[2]!)}${m[3]}');
}

Map<String, String> settings() {
  final env = <String, String>{};
  for (final line in const LineSplitter().convert(read('.env'))) {
    if (line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
    final index = line.indexOf('=');
    ensure(index > 0, 'Use KEY=value in .env');
    final key = line.substring(0, index);
    ensure(
      key.trim() == key && !env.containsKey(key),
      'Invalid or duplicate key $key',
    );
    env[key] = line.substring(index + 1).trim();
  }
  final name = env['APP_NAME'] ?? '';
  ensure(
    name.isNotEmpty &&
        !RegExp(r'''[\x00-\x1f"#$\\]''').hasMatch(name) &&
        !name.startsWith('@') &&
        !name.startsWith('?') &&
        !name.startsWith("'"),
    'Set APP_NAME to a plain display name.',
  );
  final id = env['APP_ID'] ?? '';
  ensure(
    RegExp(r'^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)*$').hasMatch(id),
    'Set APP_ID to a suffix like eternal or a full ID like com.yourcompany.eternal.',
  );
  ensure(!id.endsWith('.runnertests'), 'Choose a non-test APP_ID.');
  for (final key in ['ENABLE_API', 'ENABLE_ONBOARDING']) {
    ensure(['true', 'false'].contains(env[key]), '$key must be true or false.');
  }
  final uri = Uri.tryParse(env['API_BASE_URL'] ?? '');
  ensure(
    uri != null &&
        ['http', 'https'].contains(uri.scheme) &&
        uri.host.isNotEmpty,
    'Check API_BASE_URL.',
  );
  for (final kind in ['CONNECT', 'RECEIVE', 'SEND']) {
    final key = 'API_${kind}_TIMEOUT';
    ensure(
      (int.tryParse(env[key] ?? '', radix: 10) ?? 0) > 0,
      '$key must be a positive integer.',
    );
  }
  return env;
}

void plan(Map<String, String> env) {
  final name = env['APP_NAME']!;
  final xml = const HtmlEscape(HtmlEscapeMode.element).convert(name);
  final id = env['APP_ID']!;
  String resolve(String old) =>
      id.contains('.') ? id : '${old.substring(0, old.lastIndexOf('.'))}.$id';
  edit(
    gradle,
    (s) => field(s, r'(^[ \t]*applicationId\s*=\s*")([\w.]+)(")', (old) {
      final next = resolve(old);
      ensure(
        next != 'com.example.flutter_starter_kit',
        'Choose a new Android ID.',
      );
      stdout.writeln('Android  $old -> $next');
      return next;
    }),
  );
  edit(
    manifest,
    (s) => field(
      s,
      r'(<application\b[^>]*?android:label=")([^"]*)(")',
      (_) => xml,
    ),
  );
  edit(plist, (s) {
    final updated = field(
      s,
      r'(<key>CFBundleDisplayName</key>\s*<string>)([^<]*)(</string>)',
      (_) => xml,
    );
    return field(
      updated,
      r'(<key>CFBundleName</key>\s*<string>)([^<]*)(</string>)',
      (_) => id.split('.').last,
    );
  });
  edit(project, (s) {
    final ids = <String>{};
    var tests = 0;
    final result = field(s, r'(PRODUCT_BUNDLE_IDENTIFIER\s*=\s*)([\w.-]+)(;)', (
      old,
    ) {
      final test = old.endsWith('.RunnerTests');
      if (test) {
        tests++;
      } else {
        ids.add(old);
      }
      return test ? old : resolve(old);
    }, count: 6);
    ensure(
      ids.length == 1 &&
          tests == 3 &&
          !s.contains('INFOPLIST_KEY_CFBundleDisplayName'),
      'Unexpected iOS targets or display name override.',
    );
    final next = resolve(ids.single);
    stdout.writeln('iOS      ${ids.single} -> $next');
    stdout.writeln('Name     $name');
    return field(
      result,
      r'(PRODUCT_BUNDLE_IDENTIFIER\s*=\s*)([\w.-]+)(\.RunnerTests;)',
      (_) => next,
      count: 3,
    );
  });
  final pkg = env['DART_PACKAGE'] ?? '';
  if (pkg.isEmpty) return;
  ensure(
    RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(pkg) &&
        !'dart flutter flutter_test dio go_router flutter_riverpod class import export if else for while return void true false null var final const enum switch case default throw try catch break continue do in is new extends with this super assert rethrow finally'
            .split(' ')
            .contains(pkg),
    'Check DART_PACKAGE. Use a unique name like eternal_ui.',
  );
  late String previous;
  edit(
    pubspec,
    (s) => field(s, r'(^name:[ \t]*)([a-z0-9_]+)(\s*$)', (old) {
      previous = old;
      return pkg;
    }),
  );
  if (previous == pkg) return;
  for (final dir in ['lib', 'test', 'integration_test', 'bin', 'tool']) {
    if (!Directory(dir).existsSync() || Link(dir).existsSync()) continue;
    for (final f in Directory(
      dir,
    ).listSync(recursive: true, followLinks: false).whereType<File>()) {
      if (f.path.endsWith('.dart')) {
        edit(
          f.path.replaceAll(Platform.pathSeparator, '/'),
          (s) => s.replaceAll('package:$previous/', 'package:$pkg/'),
        );
      }
    }
  }
}

// Restore only files written by this tool. Refuse to overwrite later edits.
void restore() {
  final data = jsonDecode(read(backup)) as Map<String, dynamic>;
  final old = Map<String, String>.from(data['before'] as Map<String, dynamic>);
  final applied = Map<String, String>.from(
    data['after'] as Map<String, dynamic>,
  );
  for (final path in old.keys) {
    ensure(
      [gradle, manifest, plist, project, pubspec].contains(path) ||
          RegExp(r'^(lib|test|integration_test|bin|tool)/.+\.dart$')
              .hasMatch(path),
      'Invalid backup path.',
    );
    final now = read(path);
    ensure(
      now == applied[path] || now == old[path],
      '$path changed after setup. Resolve edits before reset.',
    );
    before[path] = now;
    after[path] = old[path]!;
  }
}

void apply(bool reset) {
  final file = File(backup);
  ensure(
    !Link('.starter-setup').existsSync() && !Link(backup).existsSync(),
    'Invalid backup location.',
  );
  for (final path in before.keys) {
    ensure(read(path) == before[path], 'Concurrent change to $path.');
  }
  if (!reset) {
    file.parent.createSync(recursive: true);
    final ignore = File('.starter-setup/.gitignore');
    if (!ignore.existsSync()) {
      ignore.createSync(exclusive: true);
      ignore.writeAsStringSync('*\n');
    }
    final temp = File('$backup.tmp')..createSync(exclusive: true);
    temp.writeAsStringSync(
      jsonEncode({'before': before, 'after': after}),
      flush: true,
    );
    temp.renameSync(backup);
  }
  final touched = <String>[];
  try {
    for (final entry in after.entries) {
      touched.add(entry.key);
      File(entry.key).writeAsStringSync(entry.value, flush: true);
    }
  } catch (_) {
    for (final path in touched.reversed) {
      File(path).writeAsStringSync(before[path]!, flush: true);
    }
    rethrow;
  }
  if (reset) file.deleteSync();
}

void main(List<String> args) {
  try {
    final mode = args.isEmpty ? '' : args.first;
    ensure(
      args.length <= 1 &&
          ['', '--launch', '--check', '--dry-run', '--reset'].contains(mode),
      'Usage: dart bin/setup.dart [--dry-run|--check|--reset]',
    );
    ensure(
      File(pubspec).existsSync() && File(gradle).existsSync(),
      'Run from the starter kit root.',
    );
    final reset = mode == '--reset';
    if (reset) {
      ensure(File(backup).existsSync(), 'No setup snapshot available.');
      restore();
    } else {
      if (!File('.env').existsSync()) {
        ensure(
          mode.isEmpty || mode == '--launch',
          'Missing .env. Run dart bin/setup.dart first.',
        );
        if (mode == '--launch') exitCode = 1;
        final example = read('.env.example');
        File('.env').createSync(exclusive: true);
        File('.env').writeAsStringSync(example);
        stdout.writeln(
          'Created .env. Set APP_NAME and APP_ID, then rerun this command.',
        );
        return;
      }
      plan(settings());
    }
    for (final path in after.keys) {
      stdout.writeln('  $path');
    }
    if (mode == '--check' || mode == '--dry-run') {
      stdout.writeln(
        after.isEmpty ? 'In sync.' : 'Pending changes. Run dart bin/setup.dart',
      );
      if (mode == '--check' && after.isNotEmpty) exitCode = 1;
      return;
    }
    if (after.isNotEmpty) apply(reset);
    stdout.writeln(
      reset
          ? 'Restored last setup. Your .env is unchanged.'
          : after.isEmpty
          ? 'In sync.'
          : 'Applied. Undo with dart bin/setup.dart --reset',
    );
    if (after.containsKey(pubspec) ||
        !File('.dart_tool/package_config.json').existsSync()) {
      final result = Process.runSync('flutter', [
        'pub',
        'get',
      ], runInShell: Platform.isWindows);
      stdout.write(result.stdout);
      stderr.write(result.stderr);
      exitCode = result.exitCode;
      if (exitCode != 0) {
        stderr.writeln(
          'Files updated. Retry flutter pub get or restore with --reset if available.',
        );
      }
    }
  } on Object catch (error) {
    stderr.writeln('Setup: $error');
    exitCode = 1;
  }
}
