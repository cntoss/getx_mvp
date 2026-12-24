import 'package:args/command_runner.dart';

import '../flutter_tool.dart';
import '../generators/ai_files.dart';
import '../generators/deploy.dart';
import '../generators/firebase.dart';
import '../generators/flavors.dart';
import '../naming.dart';
import '../output.dart';
import '../project.dart';

/// `getx_mvp add <thing>`
class AddCommand extends Command<int> {
  AddCommand(Output out) {
    addSubcommand(_AddFlavors(out));
    for (final service in FirebaseService.values) {
      addSubcommand(_AddFirebase(out, service));
    }
    addSubcommand(_AddDeploy(out));
    addSubcommand(_AddAi(out));
  }

  @override
  String get name => 'add';

  @override
  String get description =>
      'Add flavors, a Firebase service, deployment files or AI guides to an '
      'existing project.';
}

abstract class _AddBase extends Command<int> {
  _AddBase(this.out) {
    argParser
      ..addFlag('dry-run',
          negatable: false,
          help: 'Show what would change without changing anything.')
      ..addFlag('force',
          negatable: false,
          help: 'Replace files that already exist with different content.');
  }

  final Output out;

  FileWriter writerFor(Project project) {
    return FileWriter(
      project,
      out,
      dryRun: argResults!.flag('dry-run'),
      force: argResults!.flag('force'),
    );
  }

  Future<void> format(Project project, FileWriter writer) async {
    if (writer.dryRun) {
      out.line('Dry run: nothing was written.');
      return;
    }
    final dartFiles = writer.changed.where((f) => f.endsWith('.dart')).toList();
    if (dartFiles.isEmpty) return;
    await FlutterTool(out).run(
        'dart',
        [
          'format',
          ...dartFiles,
        ],
        workingDirectory: project.root.path);
  }

  void refreshAiHint(Project project) {
    if (project.exists('AGENTS.md')) {
      out.line(
          'AGENTS.md is now out of date. Refresh it with: getx_mvp add ai --force');
    }
  }
}

class _AddFlavors extends _AddBase {
  _AddFlavors(super.out) {
    argParser.addFlag('native',
        defaultsTo: true,
        help: 'Run flutter_flavorizr to set up Android and iOS.');
  }

  @override
  String get name => 'flavors';

  @override
  String get description =>
      'Set up build flavors, for example: getx_mvp add flavors staging,production';

  @override
  String get invocation => 'getx_mvp add flavors <name,name,...>';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.length != 1) {
      throw UsageException(
          'Give the flavor names as one comma-separated value.', usage);
    }
    final List<String> flavors;
    try {
      flavors = parseFlavors(args.rest.single);
    } on FormatException catch (e) {
      throw CliException(e.message);
    }
    final project = Project.find();
    final writer = writerFor(project);
    await addFlavors(
      project: project,
      writer: writer,
      out: out,
      tool: FlutterTool(out),
      flavors: flavors,
      runNative: args.flag('native'),
    );
    await format(project, writer);
    if (!writer.dryRun) {
      out.line(
          'Run a flavor with: flutter run --flavor ${flavors.first} -t lib/main_${flavors.first}.dart');
      refreshAiHint(project);
    }
    return 0;
  }
}

class _AddFirebase extends _AddBase {
  _AddFirebase(super.out, this.service);

  final FirebaseService service;

  @override
  String get name => service.name;

  @override
  String get description => switch (service) {
        FirebaseService.messaging =>
          'Add push notifications (Firebase Cloud Messaging).',
        FirebaseService.crashlytics =>
          'Add crash reporting (Firebase Crashlytics).',
        FirebaseService.analytics => 'Add event tracking (Firebase Analytics).',
      };

  @override
  Future<int> run() async {
    final project = Project.find();
    final writer = writerFor(project);
    await addFirebaseService(
      project: project,
      writer: writer,
      out: out,
      tool: FlutterTool(out),
      service: service,
    );
    await format(project, writer);
    if (!writer.dryRun) {
      out.line(
        'The app still runs without a Firebase project. To connect one: '
        'flutterfire configure',
      );
      refreshAiHint(project);
    }
    return 0;
  }
}

class _AddDeploy extends _AddBase {
  _AddDeploy(super.out);

  @override
  String get name => 'deploy';

  @override
  String get description =>
      'Add deployment files: "fastlane" lanes or a manual build "script".';

  @override
  String get invocation => 'getx_mvp add deploy <fastlane|script>';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.length != 1) {
      throw UsageException('Say which kind: fastlane or script.', usage);
    }
    final project = Project.find();
    final writer = writerFor(project);
    addDeploy(
        project: project, writer: writer, out: out, kind: args.rest.single);
    if (writer.dryRun) {
      out.line('Dry run: nothing was written.');
    } else {
      refreshAiHint(project);
    }
    return 0;
  }
}

class _AddAi extends _AddBase {
  _AddAi(super.out);

  @override
  String get name => 'ai';

  @override
  String get description =>
      'Write AGENTS.md, CLAUDE.md, GEMINI.md and task playbooks for AI coding assistants.';

  @override
  Future<int> run() async {
    final project = Project.find();
    final writer = writerFor(project);
    generateAiFiles(project: project, writer: writer);
    if (writer.dryRun) out.line('Dry run: nothing was written.');
    return 0;
  }
}
