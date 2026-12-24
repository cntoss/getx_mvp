import 'package:args/command_runner.dart';

import 'commands/add_command.dart';
import 'commands/create_command.dart';
import 'commands/make_command.dart';
import 'output.dart';

/// Version printed by `getx_mvp --version`. Keep in step with pubspec.yaml.
const String packageVersion = '0.1.1';

/// Entry point of the CLI. [run] returns the process exit code.
class GetxMvpRunner extends CommandRunner<int> {
  GetxMvpRunner({Output? output})
      : out = output ?? Output(),
        super(
          'getx_mvp',
          'Generate a runnable GetX Flutter app, then grow it.',
        ) {
    argParser.addFlag('version', negatable: false, help: 'Print the version.');
    addCommand(CreateCommand(out));
    addCommand(MakeCommand(out));
    addCommand(AddCommand(out));
  }

  final Output out;

  @override
  Future<int> run(Iterable<String> args) async {
    try {
      final results = parse(args);
      if (results.flag('version')) {
        out.line('getx_mvp $packageVersion');
        return 0;
      }
      return await runCommand(results) ?? 0;
    } on UsageException catch (e) {
      out
        ..error(e.message)
        ..line()
        ..line(e.usage);
      return 64;
    } on CliException catch (e) {
      out.error(e.message);
      return e.exitCode;
    }
  }
}
