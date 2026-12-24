import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'output.dart';

/// Settings the CLI remembers about a project, stored in `getx_mvp.yaml`.
class ProjectConfig {
  ProjectConfig({
    required this.appName,
    this.org = 'com.example',
    List<String>? flavors,
    List<String>? services,
    this.deploy,
  })  : flavors = flavors ?? [],
        services = services ?? [];

  factory ProjectConfig.fromYaml(String source,
      {required String fallbackName}) {
    final doc = loadYaml(source);
    final map = doc is YamlMap ? doc : YamlMap();
    List<String> list(String key) {
      final value = map[key];
      return value is YamlList ? value.map((e) => e.toString()).toList() : [];
    }

    return ProjectConfig(
      appName: map['app_name']?.toString() ?? fallbackName,
      org: map['org']?.toString() ?? 'com.example',
      flavors: list('flavors'),
      services: list('services'),
      deploy: map['deploy']?.toString(),
    );
  }

  static const String fileName = 'getx_mvp.yaml';

  String appName;
  String org;
  List<String> flavors;
  List<String> services;
  String? deploy;

  String toYaml() {
    String list(List<String> values) {
      return values.isEmpty ? '[]' : '[${values.join(', ')}]';
    }

    final quoted = appName.replaceAll('"', r'\"');
    return [
      '# Written by getx_mvp. Records what has been added to this project.',
      'app_name: "$quoted"',
      'org: $org',
      'flavors: ${list(flavors)}',
      'services: ${list(services)}',
      if (deploy != null) 'deploy: $deploy',
      '',
    ].join('\n');
  }
}

/// A Flutter project on disk.
class Project {
  Project(this.root, this.packageName, this.config);

  /// Finds the project containing [from], walking up to its `pubspec.yaml`.
  factory Project.find([Directory? from]) {
    var dir = (from ?? Directory.current).absolute;
    while (true) {
      final pubspec = File(p.join(dir.path, 'pubspec.yaml'));
      if (pubspec.existsSync()) {
        final doc = loadYaml(pubspec.readAsStringSync());
        final name = doc is YamlMap ? doc['name']?.toString() : null;
        final deps = doc is YamlMap ? doc['dependencies'] : null;
        final isFlutter = deps is YamlMap && deps.containsKey('flutter');
        if (name != null && isFlutter) {
          final configFile = File(p.join(dir.path, ProjectConfig.fileName));
          final config = configFile.existsSync()
              ? ProjectConfig.fromYaml(
                  configFile.readAsStringSync(),
                  fallbackName: name,
                )
              : ProjectConfig(appName: name);
          return Project(dir, name, config);
        }
      }
      final parent = dir.parent;
      if (parent.path == dir.path) {
        throw CliException(
          'No Flutter project found here. Run this from inside a project '
          '(a folder with a pubspec.yaml that depends on flutter).',
        );
      }
      dir = parent;
    }
  }

  final Directory root;
  final String packageName;
  final ProjectConfig config;

  File file(String relative) =>
      File(p.joinAll([root.path, ...relative.split('/')]));

  bool exists(String relative) => file(relative).existsSync();

  bool dirExists(String relative) {
    return Directory(p.joinAll([root.path, ...relative.split('/')]))
        .existsSync();
  }
}

/// Writes and patches project files, reporting each change. Never replaces a
/// file whose content differs unless [force] is set.
class FileWriter {
  FileWriter(this.project, this.out, {this.dryRun = false, this.force = false});

  final Project project;
  final Output out;
  final bool dryRun;
  final bool force;

  /// Paths written or patched, relative to the project root.
  final List<String> changed = [];

  String? read(String relative) {
    final file = project.file(relative);
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  /// Returns false when the file exists with other content and was kept.
  bool write(String relative, String content) {
    final existing = read(relative);
    if (existing == content) {
      out.file('unchanged', relative);
      return true;
    }
    if (existing != null && !force) {
      out.file('kept', '$relative (already exists; use --force to replace)');
      return false;
    }
    out.file(existing == null ? 'create' : 'replace', relative);
    _save(relative, content);
    return true;
  }

  /// Writes a file the CLI owns outright, replacing whatever is there.
  void writeOwned(String relative, String content) {
    final existing = read(relative);
    if (existing == content) {
      out.file('unchanged', relative);
      return;
    }
    out.file(existing == null ? 'create' : 'replace', relative);
    _save(relative, content);
  }

  /// Deletes a file the CLI generated earlier.
  void delete(String relative) {
    final file = project.file(relative);
    if (!file.existsSync()) return;
    out.file('delete', relative);
    if (!dryRun) file.deleteSync();
  }

  /// Inserts [lines] above the line containing [marker], indented like it.
  /// Returns false when the file or marker is missing. Lines already present
  /// are not added again.
  bool insertAtMarker(String relative, String marker, List<String> lines) {
    final content = read(relative);
    if (content == null) return false;
    final all = content.split('\n');
    final index = all.indexWhere((l) => l.contains(marker));
    if (index == -1) return false;
    final indent = RegExp(r'^\s*').stringMatch(all[index]) ?? '';
    final present = all.map((l) => l.trim()).toSet();
    final fresh = [
      for (final line in lines)
        if (!present.contains(line.trim())) line.isEmpty ? '' : '$indent$line',
    ];
    if (lines.every((l) => present.contains(l.trim()))) {
      out.file('unchanged', relative);
      return true;
    }
    all.insertAll(index, fresh);
    out.file('patch', relative);
    _save(relative, all.join('\n'));
    return true;
  }

  /// Adds import lines after the last existing import.
  bool addImports(String relative, List<String> imports) {
    final content = read(relative);
    if (content == null) return false;
    final all = content.split('\n');
    final missing = imports.where((i) => !all.contains(i)).toList();
    if (missing.isEmpty) return true;
    final last = all.lastIndexWhere((l) => l.startsWith('import '));
    all.insertAll(last + 1, missing);
    out.file('patch', relative);
    _save(relative, all.join('\n'));
    return true;
  }

  /// Replaces the first match of [pattern]. Returns false when nothing matched.
  bool replace(String relative, Pattern pattern, String replacement) {
    final content = read(relative);
    if (content == null) return false;
    if (content.contains(replacement)) return true;
    if (pattern.allMatches(content).isEmpty) return false;
    out.file('patch', relative);
    _save(relative, content.replaceFirst(pattern, replacement));
    return true;
  }

  void saveConfig() {
    final content = project.config.toYaml();
    if (read(ProjectConfig.fileName) == content) return;
    out.file('write', ProjectConfig.fileName);
    _save(ProjectConfig.fileName, content);
  }

  void _save(String relative, String content) {
    if (!changed.contains(relative)) changed.add(relative);
    if (dryRun) return;
    final file = project.file(relative);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }
}
