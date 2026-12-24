import '../naming.dart';
import '../output.dart';
import '../project.dart';
import '../template.dart';

const _sample = 'notes';
const _package = '@@pkg@@';
final _token = RegExp('Notes|Note|notes|note');
final _letter = RegExp('[A-Za-z]');

/// Rewrites the sample feature's names to [feature] and [model], choosing
/// the case each position needs: PascalCase for types, snake_case in file
/// paths, camelCase for identifiers, Title Case at the start of UI strings.
String renameSample(String text,
    {required String feature, required String model}) {
  return text.replaceAllMapped(_token, (match) {
    final token = match[0]!;
    final prev = match.start > 0 ? text[match.start - 1] : '';
    final rest = text.substring(match.end);
    final next = rest.isEmpty ? '' : rest[0];
    final name = token.toLowerCase() == _sample ? feature : model;
    if (token.startsWith('N')) {
      final startsUiString = prev == "'" && !_letter.hasMatch(next);
      return startsUiString ? titleCase(name) : pascalCase(name);
    }
    final inPath =
        prev == '_' || prev == '/' || next == '_' || rest.startsWith('.dart');
    return inPath ? snakeCase(name) : camelCase(name);
  });
}

/// Result of [generateFeature], used for the closing message.
class FeatureResult {
  FeatureResult({required this.routeName, required this.registered});

  final String routeName;
  final bool registered;
}

/// Generates a working list/detail/form feature from the bundled sample and
/// registers its endpoint and routes.
FeatureResult generateFeature({
  required Project project,
  required FileWriter writer,
  required Output out,
  required String feature,
  String? model,
}) {
  final featureReason = invalidNameReason(feature);
  if (featureReason != null) throw CliException(featureReason);
  final modelSnake = snakeCase(model ?? singular(feature));
  final modelReason = invalidNameReason(modelSnake);
  if (modelReason != null) throw CliException('Model name: $modelReason');

  if (project.dirExists('lib/features/$feature')) {
    throw CliException(
      'lib/features/$feature already exists. Pick another name or remove '
      'the folder first.',
    );
  }

  final featureCamel = camelCase(feature);
  final modelCamel = camelCase(modelSnake);
  final featurePascal = pascalCase(feature);
  final modelPascal = pascalCase(modelSnake);
  final routeNames = [featureCamel, '${modelCamel}Detail', '${modelCamel}Form'];

  const routesFile = 'lib/core/routes/app_routes.dart';
  const endpointsFile = 'lib/core/constants/app_endpoints.dart';
  final routes = writer.read(routesFile) ?? '';
  final endpoints = writer.read(endpointsFile) ?? '';
  for (final name in routeNames) {
    if (routes.contains('static const String $name =')) {
      throw CliException(
        'AppRoutes.$name already exists, so "$feature" would clash with it. '
        'Pick another feature name.',
      );
    }
  }
  if (endpoints.contains('static const String $featureCamel =')) {
    throw CliException(
      'AppEndpoints.$featureCamel already exists, so "$feature" would clash '
      'with it. Pick another feature name.',
    );
  }

  final files = templateFiles();
  for (final entry in files.entries) {
    final path = entry.key;
    if (!path.startsWith('lib/features/$_sample/') &&
        !path.startsWith('test/features/$_sample/')) {
      continue;
    }
    final content = renameSample(
      entry.value.replaceAll(templatePackage, _package),
      feature: feature,
      model: modelSnake,
    ).replaceAll(_package, project.packageName);
    writer.write(
        renameSample(path, feature: feature, model: modelSnake), content);
  }

  final kebab = kebabCase(feature);
  final base = 'package:${project.packageName}/features/$feature/presentation';
  final endpointOk =
      writer.insertAtMarker(endpointsFile, 'getx_mvp:endpoints', [
    "static const String $featureCamel = '/$kebab';",
  ]);
  final namesOk = writer.insertAtMarker(routesFile, 'getx_mvp:route-names', [
    "static const String ${routeNames[0]} = '/$kebab';",
    "static const String ${routeNames[1]} = '/$kebab/detail';",
    "static const String ${routeNames[2]} = '/$kebab/form';",
  ]);
  final pagesOk = writer.insertAtMarker(routesFile, 'getx_mvp:route-pages', [
    'GetPage(name: AppRoutes.${routeNames[0]}, page: () => const ${featurePascal}Screen(), binding: ${featurePascal}Bindings()),',
    'GetPage(name: AppRoutes.${routeNames[1]}, page: () => const ${modelPascal}DetailScreen(), binding: ${featurePascal}Bindings()),',
    'GetPage(name: AppRoutes.${routeNames[2]}, page: () => const ${modelPascal}FormScreen(), binding: ${modelPascal}FormBindings()),',
  ]);
  if (namesOk && pagesOk) {
    writer.addImports(routesFile, [
      "import '$base/controllers/${modelSnake}_form_bindings.dart';",
      "import '$base/controllers/${feature}_bindings.dart';",
      "import '$base/screens/${modelSnake}_detail_screen.dart';",
      "import '$base/screens/${modelSnake}_form_screen.dart';",
      "import '$base/screens/${feature}_screen.dart';",
    ]);
  }

  final registered = endpointOk && namesOk && pagesOk;
  if (!registered) {
    out.warn(
      'Could not register the feature automatically because the getx_mvp '
      'markers are missing. Add by hand:\n'
      '  $endpointsFile: static const String $featureCamel = "/$kebab";\n'
      '  $routesFile: route names ${routeNames.join(', ')} and a GetPage for '
      '${featurePascal}Screen, ${modelPascal}DetailScreen and '
      '${modelPascal}FormScreen.',
    );
  }
  return FeatureResult(routeName: routeNames[0], registered: registered);
}
