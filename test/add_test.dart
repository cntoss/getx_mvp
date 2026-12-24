import 'dart:io';

import 'package:getx_mvp/src/flutter_tool.dart';
import 'package:getx_mvp/src/generators/ai_files.dart';
import 'package:getx_mvp/src/generators/deploy.dart';
import 'package:getx_mvp/src/generators/firebase.dart';
import 'package:getx_mvp/src/generators/flavors.dart';
import 'package:getx_mvp/src/output.dart';
import 'package:getx_mvp/src/project.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late Directory temp;
  late Project project;
  late Captured captured;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('getx_mvp_add_');
    project = scaffold(temp);
    captured = Captured();
  });

  tearDown(() => temp.deleteSync(recursive: true));

  FileWriter writer({bool dryRun = false, bool force = false}) {
    return FileWriter(project, captured.output, dryRun: dryRun, force: force);
  }

  Future<FileWriter> flavors(List<String> names) async {
    final w = writer();
    await addFlavors(
      project: project,
      writer: w,
      out: captured.output,
      tool: FlutterTool(captured.output),
      flavors: names,
      runNative: false,
    );
    return w;
  }

  Future<FileWriter> firebase(FirebaseService service) async {
    final w = writer();
    await addFirebaseService(
      project: project,
      writer: w,
      out: captured.output,
      tool: FlutterTool(captured.output),
      service: service,
      pubAdd: false,
    );
    return w;
  }

  group('flavors', () {
    test('writes the enum, an entry point per flavor and patches AppConfig',
        () async {
      await flavors(['dev', 'production']);

      final enumFile = readFile(project, 'lib/flavors.dart');
      expect(
          enumFile,
          contains(
              "dev(title: 'Demo App Dev', apiBaseUrl: 'https://dev-api.example.com')"));
      expect(
          enumFile,
          contains(
              "production(title: 'Demo App', apiBaseUrl: 'https://api.example.com')"));
      expect(enumFile, contains('static Flavor current = Flavor.production;'));
      expect(readFile(project, 'lib/main_dev.dart'),
          contains('Flavor.current = Flavor.dev;'));

      final config = readFile(project, 'lib/core/config/app_config.dart');
      expect(config, contains("import 'package:demo_app/flavors.dart';"));
      expect(config,
          contains('static String get appName => Flavor.current.title;'));
      expect(config, contains('Flavor.current.apiBaseUrl'));
      expect(config, isNot(contains('static const String apiBaseUrl')));

      expect(project.config.flavors, ['dev', 'production']);
      expect(readFile(project, 'getx_mvp.yaml'),
          contains('flavors: [dev, production]'));
    });

    test('running it again changes nothing', () async {
      await flavors(['dev', 'production']);
      final second = await flavors(['dev', 'production']);

      expect(second.changed, isEmpty);
    });

    test('changing the list keeps edited values and removes stale entry points',
        () async {
      await flavors(['dev', 'prod']);
      final enumFile = project.file('lib/flavors.dart');
      enumFile.writeAsStringSync(
        enumFile.readAsStringSync().replaceAll(
              'https://dev-api.example.com',
              'https://dev.acme.test',
            ),
      );

      await flavors(['dev', 'staging']);

      final updated = enumFile.readAsStringSync();
      expect(updated, contains('https://dev.acme.test'));
      expect(updated, contains('staging('));
      expect(updated, isNot(contains('prod(')));
      expect(project.exists('lib/main_prod.dart'), isFalse);
      expect(project.exists('lib/main_staging.dart'), isTrue);
    });
  });

  group('firebase services', () {
    test('each service is started once, in the initializer', () async {
      await firebase(FirebaseService.messaging);
      await firebase(FirebaseService.crashlytics);
      await firebase(FirebaseService.analytics);

      final initializer =
          readFile(project, 'lib/features/app/app_initializer.dart');
      expect(
          'await FirebaseBootstrap.init();'.allMatches(initializer).length, 1);
      expect(initializer, contains('PushNotificationService().init()'));
      expect(initializer, contains('await CrashlyticsService.init();'));
      expect(initializer, contains('// getx_mvp:services'));
      expect(initializer, isNot(contains('analytics_service.dart')));
      expect(
          project.exists('lib/core/services/analytics_service.dart'), isTrue);
      expect(
          project.config.services, ['messaging', 'crashlytics', 'analytics']);
    });

    test('running it again changes nothing', () async {
      await firebase(FirebaseService.crashlytics);
      final second = await firebase(FirebaseService.crashlytics);

      expect(second.changed, isEmpty);
    });

    test('a dry run writes nothing', () async {
      final w = writer(dryRun: true);
      await addFirebaseService(
        project: project,
        writer: w,
        out: captured.output,
        tool: FlutterTool(captured.output),
        service: FirebaseService.messaging,
      );

      expect(project.dirExists('lib/core/firebase'), isFalse);
      expect(project.exists('getx_mvp.yaml'), isFalse);
      expect(
        readFile(project, 'lib/features/app/app_initializer.dart'),
        isNot(contains('FirebaseBootstrap')),
      );
    });
  });

  group('deploy', () {
    test('fastlane lanes follow the flavors', () async {
      Directory('${temp.path}/android').createSync();
      Directory('${temp.path}/ios').createSync();
      await flavors(['dev', 'production']);

      addDeploy(
          project: project,
          writer: writer(),
          out: captured.output,
          kind: 'fastlane');

      final android = readFile(project, 'android/fastlane/Fastfile');
      expect(android, contains('lane :build_dev do'));
      expect(android, contains('lane :release_production do'));
      expect(android, contains('flutter_build("appbundle", "production")'));
      final ios = readFile(project, 'ios/fastlane/Fastfile');
      expect(ios, contains('lane :beta_production do'));
      expect(ios, contains('scheme: "dev"'));
      expect(project.exists('Gemfile'), isTrue);
    });

    test('without flavors there is one unsuffixed set of lanes', () {
      Directory('${temp.path}/android').createSync();

      addDeploy(
          project: project,
          writer: writer(),
          out: captured.output,
          kind: 'fastlane');

      final android = readFile(project, 'android/fastlane/Fastfile');
      expect(android, contains('lane :build do'));
      expect(android, contains('flutter_build("apk")'));
      expect(project.exists('ios/fastlane/Fastfile'), isFalse);
    });

    test('the build script validates the flavor argument', () async {
      await flavors(['dev', 'production']);

      addDeploy(
          project: project,
          writer: writer(),
          out: captured.output,
          kind: 'script');

      final script = readFile(project, 'scripts/build_app.sh');
      expect(script, startsWith('#!/usr/bin/env bash'));
      expect(script, contains('dev|production) ;;'));
      expect(script, contains(r'--flavor $FLAVOR -t lib/main_$FLAVOR.dart'));
    });

    test('rejects an unknown kind', () {
      expect(
        () => addDeploy(
            project: project,
            writer: writer(),
            out: captured.output,
            kind: 'docker'),
        throwsA(isA<CliException>()),
      );
    });
  });

  group('AI guides', () {
    test('describe the project as it is configured', () async {
      await flavors(['dev', 'production']);
      await firebase(FirebaseService.crashlytics);

      generateAiFiles(project: project, writer: writer());

      final agents = readFile(project, 'AGENTS.md');
      expect(agents, startsWith('# Demo App'));
      expect(agents, contains('flutter run --flavor dev -t lib/main_dev.dart'));
      expect(agents, contains('Firebase services enabled: crashlytics'));
      expect(agents, contains('package:demo_app/'));
      expect(readFile(project, 'CLAUDE.md').trim(), '@AGENTS.md');
      expect(readFile(project, 'GEMINI.md'), contains('AGENTS.md'));
      expect(
        readFile(project, '.claude/skills/add-feature/SKILL.md'),
        allOf(startsWith('---\nname: add-feature\n'),
            contains('docs/ai/add-feature.md')),
      );
    });

    test('never overwrites an edited guide unless forced', () {
      generateAiFiles(project: project, writer: writer());
      project.file('AGENTS.md').writeAsStringSync('my own notes');

      generateAiFiles(project: project, writer: writer());
      expect(readFile(project, 'AGENTS.md'), 'my own notes');

      generateAiFiles(project: project, writer: writer(force: true));
      expect(readFile(project, 'AGENTS.md'), startsWith('# Demo App'));
    });
  });
}
