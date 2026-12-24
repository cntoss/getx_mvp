import 'dart:io';

import 'package:getx_mvp/src/output.dart';
import 'package:getx_mvp/src/project.dart';
import 'package:getx_mvp/src/template.dart';
import 'package:path/path.dart' as p;

/// Captures CLI output for assertions.
class Captured {
  final StringBuffer out = StringBuffer();
  final StringBuffer err = StringBuffer();

  late final Output output = Output(out: out, err: err);
}

/// Writes the bundled template into a temp folder as a project named
/// [name], the way `create` lays it out, without running Flutter.
Project scaffold(Directory dir, {String name = 'demo_app'}) {
  for (final entry in templateFiles().entries) {
    final file = File(p.joinAll([dir.path, ...entry.key.split('/')]));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value.replaceAll(templatePackage, name));
  }
  return Project(dir, name, ProjectConfig(appName: 'Demo App'));
}

String readFile(Project project, String relative) {
  return project.file(relative).readAsStringSync();
}

List<String> dartFilesUnder(Project project, String relative) {
  final dir = Directory(p.joinAll([project.root.path, ...relative.split('/')]));
  if (!dir.existsSync()) return [];
  return dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map((f) => f.readAsStringSync())
      .toList();
}
