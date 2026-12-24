import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

import '../flutter_tool.dart';
import '../generators/ai_files.dart';
import '../generators/deploy.dart';
import '../generators/firebase.dart';
import '../generators/flavors.dart';
import '../naming.dart';
import '../output.dart';
import '../project.dart';
import '../template.dart';

/// `getx_mvp create <name>`
class CreateCommand extends Command<int> {
  CreateCommand(this.out) {
    argParser
      ..addOption('org',
          defaultsTo: 'com.example',
          help:
              'Organisation, used for the Android application id and iOS bundle id.')
      ..addOption('app-name',
          help:
              'Name shown to users. Defaults to the project name in Title Case.')
      ..addOption('output',
          abbr: 'o',
          help:
              'Folder to create the project folder in. Defaults to the current folder.')
      ..addOption('platforms',
          help: 'Passed to flutter create, for example android,ios.')
      ..addOption('flavors',
          help:
              'Comma-separated build flavors, for example staging,production.')
      ..addFlag('messaging',
          negatable: false, help: 'Add Firebase Cloud Messaging.')
      ..addFlag('crashlytics',
          negatable: false, help: 'Add Firebase Crashlytics.')
      ..addFlag('analytics', negatable: false, help: 'Add Firebase Analytics.')
      ..addOption('deploy',
          allowed: ['fastlane', 'script'], help: 'Add deployment files.')
      ..addFlag('ai',
          defaultsTo: true,
          help: 'Write AGENTS.md, CLAUDE.md, GEMINI.md and task playbooks.')
      ..addFlag('pub-get',
          defaultsTo: true, help: 'Run flutter pub get when done.');
  }

  final Output out;

  @override
  String get name => 'create';

  @override
  String get description =>
      'Create a new runnable Flutter app. With no options it has no flavors '
      'and no Firebase, and runs on fake data.';

  @override
  String get invocation => 'getx_mvp create <project_name> [options]';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.length != 1) {
      throw UsageException('Give exactly one project name.', usage);
    }
    final name = args.rest.single;
    final reason = invalidNameReason(name);
    if (reason != null) throw CliException(reason);
    if (name == templatePackage) {
      throw CliException('"$name" is reserved. Pick another name.');
    }

    final flavors = args.option('flavors') == null
        ? <String>[]
        : _parseFlavors(args.option('flavors')!);
    final org = args.option('org')!;
    final appName = args.option('app-name') ?? titleCase(name);
    final parent = Directory(args.option('output') ?? Directory.current.path);
    final target = Directory(p.join(parent.absolute.path, name));
    if (target.existsSync() && target.listSync().isNotEmpty) {
      throw CliException(
        '${target.path} already exists and is not empty. Nothing was changed.',
      );
    }
    parent.createSync(recursive: true);

    final tool = FlutterTool(out);
    final platforms = args.option('platforms');
    await tool.runOrThrow(
        'flutter',
        [
          'create',
          '--no-pub',
          '--org',
          org,
          '--project-name',
          name,
          if (platforms != null) ...['--platforms', platforms],
          target.path,
        ],
        workingDirectory: parent.absolute.path);

    final project = Project(
      target,
      name,
      ProjectConfig(appName: appName, org: org),
    );
    final writer = FileWriter(project, out, force: true);

    out.step('Writing the app');
    final createdPubspec = writer.read('pubspec.yaml') ?? '';
    final sdk = RegExp(r'^  sdk: (\S+)$', multiLine: true)
        .firstMatch(createdPubspec)
        ?.group(1);
    for (final stale in ['lib/main.dart', 'test/widget_test.dart']) {
      final file = project.file(stale);
      if (file.existsSync()) file.deleteSync();
    }
    final quotedName = appName.replaceAll("'", r"\'");
    for (final entry in templateFiles().entries) {
      var content = entry.value
          .replaceAll(templatePackage, name)
          .replaceAll(templateAppName, quotedName);
      if (entry.key == 'pubspec.yaml' && sdk != null) {
        content = content.replaceFirst(
          RegExp(r'^  sdk: \S+$', multiLine: true),
          '  sdk: $sdk',
        );
      }
      writer.write(entry.key, content);
    }
    _setDisplayName(writer, appName);
    writer.saveConfig();

    if (flavors.isNotEmpty) {
      out.step('Adding flavors: ${flavors.join(', ')}');
      // Native set-up needs packages, so it runs after pub get below.
      await addFlavors(
        project: project,
        writer: writer,
        out: out,
        tool: tool,
        flavors: flavors,
        runNative: false,
        quiet: true,
      );
    }
    final services = [
      if (args.flag('messaging')) FirebaseService.messaging,
      if (args.flag('crashlytics')) FirebaseService.crashlytics,
      if (args.flag('analytics')) FirebaseService.analytics,
    ];
    final pubGet = args.flag('pub-get');
    for (final service in services) {
      out.step('Adding ${service.name}');
      await addFirebaseService(
        project: project,
        writer: writer,
        out: out,
        tool: tool,
        service: service,
        pubAdd: pubGet,
      );
    }
    final deploy = args.option('deploy');
    if (deploy != null) {
      out.step('Adding deployment files ($deploy)');
      addDeploy(project: project, writer: writer, out: out, kind: deploy);
    }
    if (args.flag('ai')) {
      out.step('Writing AI assistant guides');
      generateAiFiles(project: project, writer: writer);
    }

    if (pubGet) {
      await tool.runOrThrow('flutter', ['pub', 'get'],
          workingDirectory: target.path);
      await tool.run('dart', ['format', 'lib', 'test'],
          workingDirectory: target.path);
      if (flavors.isNotEmpty) {
        await addFlavors(
          project: project,
          writer: writer,
          out: out,
          tool: tool,
          flavors: flavors,
        );
      }
    }

    final runCommand = flavors.isEmpty
        ? 'flutter run'
        : 'flutter run --flavor ${flavors.first} -t lib/main_${flavors.first}.dart';
    out
      ..line()
      ..line('Created $appName in ${target.path}')
      ..line()
      ..line('  cd ${p.relative(target.path)}')
      ..line(pubGet ? '  $runCommand' : '  flutter pub get && $runCommand')
      ..line()
      ..line('Log in with any email and any password of 6+ characters.')
      ..line('Add a feature:  getx_mvp make feature orders');
    if (services.isNotEmpty) {
      out.line('Connect Firebase:  flutterfire configure');
    }
    return 0;
  }

  List<String> _parseFlavors(String raw) {
    try {
      return parseFlavors(raw);
    } on FormatException catch (e) {
      throw CliException(e.message);
    }
  }

  void _setDisplayName(FileWriter writer, String appName) {
    final xml = appName
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');
    writer.replace(
      'android/app/src/main/AndroidManifest.xml',
      RegExp('android:label="[^"]*"'),
      'android:label="$xml"',
    );
    writer.replace(
      'ios/Runner/Info.plist',
      RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)'),
      '<key>CFBundleDisplayName</key>\n\t<string>$xml</string>',
    );
  }
}
