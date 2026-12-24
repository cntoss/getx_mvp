import 'dart:io';

import 'package:getx_mvp/getx_mvp.dart';
import 'package:getx_mvp/src/template.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import 'support.dart';

void main() {
  late Captured captured;

  setUp(() => captured = Captured());

  Future<int> run(List<String> args) {
    return GetxMvpRunner(output: captured.output).run(args);
  }

  test('--version prints the version declared in pubspec.yaml', () async {
    expect(await run(['--version']), 0);

    final pubspec =
        loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
    expect(packageVersion, pubspec['version']);
    expect(captured.out.toString().trim(), 'getx_mvp $packageVersion');
  });

  test('an unknown command is a usage error', () async {
    expect(await run(['frobnicate']), 64);
    expect(captured.err.toString(), contains('frobnicate'));
  });

  test('create rejects an invalid project name before running anything',
      () async {
    expect(await run(['create', 'My-App']), 1);
    expect(captured.err.toString(), contains('lower_snake_case'));
    expect(captured.out.toString(), isNot(contains('flutter create')));
  });

  test('create needs exactly one name', () async {
    expect(await run(['create']), 64);
  });

  test('the bundle carries the app, its tests and the generator markers', () {
    final files = templateFiles();

    expect(
        files.keys,
        containsAll(<String>[
          'pubspec.yaml',
          'analysis_options.yaml',
          'lib/main.dart',
          'lib/features/notes/presentation/controllers/notes_controller.dart',
          'test/features/notes/notes_controller_test.dart',
        ]));
    expect(files.keys.where((k) => k.contains('.dart_tool')), isEmpty);
    expect(files.keys, isNot(contains('pubspec.lock')));
    expect(files['lib/core/routes/app_routes.dart'],
        contains('// getx_mvp:route-names'));
    expect(files['lib/core/routes/app_routes.dart'],
        contains('// getx_mvp:route-pages'));
    expect(files['lib/core/constants/app_endpoints.dart'],
        contains('// getx_mvp:endpoints'));
    expect(files['lib/features/app/app_initializer.dart'],
        contains('// getx_mvp:services'));
  });

  test('the bundle matches template/ on disk', () {
    final result = Process.runSync(Platform.resolvedExecutable, [
      'run',
      'tool/bundle.dart',
      '--check',
    ]);
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  });
}
