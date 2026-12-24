import '../flutter_tool.dart';
import '../naming.dart';
import '../output.dart';
import '../project.dart';

bool _isProduction(String flavor) {
  return flavor == 'production' || flavor == 'prod' || flavor == 'live';
}

String _androidId(Project project, FileWriter writer) {
  for (final path in [
    'android/app/build.gradle.kts',
    'android/app/build.gradle'
  ]) {
    final match = RegExp(
      'applicationId\\s*=?\\s*"([^"]+)"',
    ).firstMatch(writer.read(path) ?? '');
    if (match != null) return match[1]!;
  }
  return '${project.config.org}.${project.packageName}';
}

String _iosId(Project project, FileWriter writer) {
  final pbx = writer.read('ios/Runner.xcodeproj/project.pbxproj') ?? '';
  for (final match in RegExp(
    'PRODUCT_BUNDLE_IDENTIFIER = "?([^";]+)"?;',
  ).allMatches(pbx)) {
    final id = match[1]!;
    if (!id.contains('RunnerTests')) return id;
  }
  return '${project.config.org}.${camelCase(project.packageName)}';
}

/// Sets up build flavors: the Dart side directly, the native side through
/// flutter_flavorizr.
Future<void> addFlavors({
  required Project project,
  required FileWriter writer,
  required Output out,
  required FlutterTool tool,
  required List<String> flavors,
  bool runNative = true,
  bool quiet = false,
}) async {
  final config = project.config;
  final appName = config.appName;
  final package = project.packageName;
  final fallback =
      flavors.firstWhere(_isProduction, orElse: () => flavors.last);

  String title(String f) =>
      _isProduction(f) ? appName : '$appName ${titleCase(f)}';
  String api(String f) {
    return _isProduction(f)
        ? 'https://api.example.com'
        : 'https://$f-api.example.com';
  }

  // Keep titles and URLs the developer already edited for flavors that stay.
  final kept = <String, (String, String)>{};
  for (final match in RegExp(
    r"(\w+)\(\s*title: '((?:[^'\\]|\\.)*)',\s*apiBaseUrl: '([^']*)',?\s*\)",
  ).allMatches(writer.read('lib/flavors.dart') ?? '')) {
    kept[match[1]!] = (match[2]!, match[3]!);
  }
  String entryPoint(String flavor) => '''
import 'package:$package/flavors.dart';
import 'package:$package/main.dart' as app;

Future<void> main() async {
  Flavor.current = Flavor.$flavor;
  await app.main();
}
''';
  for (final old in config.flavors.where((f) => !flavors.contains(f))) {
    final path = 'lib/main_$old.dart';
    if (writer.read(path) == entryPoint(old)) writer.delete(path);
  }

  final values = flavors.map((f) {
    final existing = kept[f];
    final quoted = existing?.$1 ?? title(f).replaceAll("'", r"\'");
    final url = existing?.$2 ?? api(f);
    return "  $f(title: '$quoted', apiBaseUrl: '$url')";
  }).join(',\n');
  writer.writeOwned('lib/flavors.dart', '''
/// Build flavors. Change the titles and API URLs here.
enum Flavor {
$values;

  const Flavor({required this.title, required this.apiBaseUrl});

  final String title;
  final String apiBaseUrl;

  /// The flavor this build runs as, set by its `lib/main_<flavor>.dart`
  /// entry point before the app starts.
  static Flavor current = Flavor.$fallback;
}
''');

  for (final flavor in flavors) {
    writer.write('lib/main_$flavor.dart', entryPoint(flavor));
  }

  const configFile = 'lib/core/config/app_config.dart';
  final nameOk = writer.replace(
    configFile,
    RegExp("static const String appName = '[^\\n]*';"),
    'static String get appName => Flavor.current.title;',
  );
  final urlOk = writer.replace(
    configFile,
    RegExp(
        r'static const String apiBaseUrl = String\.fromEnvironment\([^;]*\);'),
    '''static String get apiBaseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    return override.isEmpty ? Flavor.current.apiBaseUrl : override;
  }''',
  );
  if (nameOk && urlOk) {
    writer.addImports(configFile, ["import 'package:$package/flavors.dart';"]);
  } else {
    out.warn(
      'Could not update $configFile automatically. Make AppConfig.appName '
      'return Flavor.current.title and AppConfig.apiBaseUrl return '
      'Flavor.current.apiBaseUrl.',
    );
  }

  final hasAndroid = project.dirExists('android');
  final hasIos = project.dirExists('ios');
  final androidId = _androidId(project, writer);
  final iosId = _iosId(project, writer);
  final instructions = [
    'assets:download',
    'assets:extract',
    if (hasAndroid) ...[
      'android:androidManifest',
      'android:flavorizrGradle',
      'android:buildGradle',
      'android:dummyAssets',
    ],
    if (hasIos) ...[
      'ios:podfile',
      'ios:xcconfig',
      'ios:buildTargets',
      'ios:schema',
      'ios:dummyAssets',
      'ios:plist',
      'ios:launchScreen',
    ],
    'assets:clean',
  ];
  final buffer = StringBuffer()
    ..writeln('# Native flavor setup, applied by: dart run flutter_flavorizr')
    ..writeln('# The Dart side (lib/flavors.dart, lib/main_<flavor>.dart) is')
    ..writeln('# written by getx_mvp, so only the native steps are listed.')
    ..writeln('instructions:');
  for (final step in instructions) {
    buffer.writeln('  - $step');
  }
  buffer.writeln('flavors:');
  for (final flavor in flavors) {
    final suffix = _isProduction(flavor) ? '' : '.$flavor';
    buffer
      ..writeln('  $flavor:')
      ..writeln('    app:')
      ..writeln('      name: "${title(flavor).replaceAll('"', r'\"')}"');
    if (hasAndroid) {
      buffer
        ..writeln('    android:')
        ..writeln('      applicationId: "$androidId$suffix"');
    }
    if (hasIos) {
      buffer
        ..writeln('    ios:')
        ..writeln('      bundleId: "$iosId$suffix"');
    }
  }
  final previous = writer.read('flavorizr.yaml');
  final next = buffer.toString();
  if (previous != next) {
    out.file(previous == null ? 'create' : 'replace', 'flavorizr.yaml');
    if (!writer.dryRun) project.file('flavorizr.yaml').writeAsStringSync(next);
  }

  config.flavors = flavors;
  writer.saveConfig();

  if (writer.dryRun) return;
  if (!hasAndroid && !hasIos) {
    out.line('No android/ or ios/ folder, so there is no native setup to do.');
    return;
  }
  const manual =
      'flutter pub add dev:flutter_flavorizr && dart run flutter_flavorizr';
  if (!runNative) {
    if (!quiet) {
      out.line('Native setup skipped. To apply it later run:\n  $manual');
    }
    return;
  }
  final root = project.root.path;
  var code = await tool.run(
      'flutter',
      [
        'pub',
        'add',
        'dev:flutter_flavorizr',
      ],
      workingDirectory: root);
  if (code == 0) {
    code = await tool.run(
        'dart',
        [
          'run',
          'flutter_flavorizr',
          '-f',
        ],
        workingDirectory: root);
  }
  if (code != 0) {
    out.warn(
      'The native flavor setup did not finish. The Dart side is in place. '
      'Fix the problem above and run:\n  $manual',
    );
  }
}
