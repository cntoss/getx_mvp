import 'package:args/command_runner.dart';

import '../flutter_tool.dart';
import '../generators/feature.dart';
import '../output.dart';
import '../project.dart';

/// `getx_mvp make <thing>`
class MakeCommand extends Command<int> {
  MakeCommand(Output out) {
    addSubcommand(MakeFeatureCommand(out));
  }

  @override
  String get name => 'make';

  @override
  String get description => 'Generate code inside an existing project.';
}

/// `getx_mvp make feature <name>`
class MakeFeatureCommand extends Command<int> {
  MakeFeatureCommand(this.out) {
    argParser
      ..addOption('model',
          help:
              'Model name in snake_case. Defaults to the singular of the feature name.')
      ..addFlag('dry-run',
          negatable: false,
          help: 'Show what would be written without changing anything.');
  }

  final Output out;

  @override
  String get name => 'feature';

  @override
  String get description =>
      'Generate a working feature: list with pagination, detail and form '
      'screens, controller, repository (API and fake), tests, and routes.';

  @override
  String get invocation =>
      'getx_mvp make feature <feature_name> [--model <model_name>]';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.length != 1) {
      throw UsageException('Give exactly one feature name.', usage);
    }
    final feature = args.rest.single;
    final project = Project.find();
    final dryRun = args.flag('dry-run');
    final writer = FileWriter(project, out, dryRun: dryRun);

    out.step(
        '${dryRun ? 'Would generate' : 'Generating'} feature "$feature" in ${project.packageName}');
    final result = generateFeature(
      project: project,
      writer: writer,
      out: out,
      feature: feature,
      model: args.option('model'),
    );

    if (!dryRun) {
      final dartFiles =
          writer.changed.where((f) => f.endsWith('.dart')).toList();
      if (dartFiles.isNotEmpty) {
        await FlutterTool(out).run(
            'dart',
            [
              'format',
              ...dartFiles,
            ],
            workingDirectory: project.root.path);
      }
    }
    out.line();
    if (dryRun) {
      out.line('Dry run: nothing was written.');
    } else if (result.registered) {
      out.line(
          'Done. Open it with: Get.toNamed(AppRoutes.${result.routeName})');
    }
    return 0;
  }
}
