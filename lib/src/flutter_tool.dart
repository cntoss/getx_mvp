import 'dart:convert';
import 'dart:io';

import 'output.dart';

/// Runs the developer's own `flutter` and `dart`.
class FlutterTool {
  FlutterTool(this.out);

  final Output out;

  /// Runs [executable] and returns its exit code. Output is shown only when
  /// the command fails.
  Future<int> run(
    String executable,
    List<String> args, {
    required String workingDirectory,
  }) async {
    out.step('$executable ${args.join(' ')}');
    final ProcessResult result;
    try {
      result = await Process.run(
        executable,
        args,
        workingDirectory: workingDirectory,
        runInShell: Platform.isWindows,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
    } on ProcessException {
      throw CliException(
        '"$executable" was not found. Install Flutter and make sure it is on '
        'your PATH: https://docs.flutter.dev/get-started/install',
      );
    }
    if (result.exitCode != 0) {
      out.line(result.stdout.toString().trimRight());
      out.error(result.stderr.toString().trimRight());
    }
    return result.exitCode;
  }

  Future<void> runOrThrow(
    String executable,
    List<String> args, {
    required String workingDirectory,
  }) async {
    final code =
        await run(executable, args, workingDirectory: workingDirectory);
    if (code != 0) {
      throw CliException('$executable ${args.first} failed (exit $code).');
    }
  }
}
