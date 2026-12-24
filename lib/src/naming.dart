/// Case conversion and validation for names typed on the command line.
library;

List<String> _words(String input) {
  return input
      .trim()
      .replaceAllMapped(
        RegExp('([a-z0-9])([A-Z])'),
        (m) => '${m[1]} ${m[2]}',
      )
      .split(RegExp('[^A-Za-z0-9]+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w.toLowerCase())
      .toList();
}

String _cap(String w) => w[0].toUpperCase() + w.substring(1);

String snakeCase(String input) => _words(input).join('_');

String kebabCase(String input) => _words(input).join('-');

String pascalCase(String input) => _words(input).map(_cap).join();

String camelCase(String input) {
  final pascal = pascalCase(input);
  return pascal.isEmpty
      ? pascal
      : pascal[0].toLowerCase() + pascal.substring(1);
}

String titleCase(String input) => _words(input).map(_cap).join(' ');

/// Best-effort singular of a snake_case plural: `orders` to `order`,
/// `categories` to `category`. Names that are not plural are returned as is.
String singular(String snake) {
  if (snake.endsWith('ies') && snake.length > 3) {
    return '${snake.substring(0, snake.length - 3)}y';
  }
  if (snake.endsWith('ses') ||
      snake.endsWith('xes') ||
      snake.endsWith('ches')) {
    return snake.substring(0, snake.length - 2);
  }
  if (snake.endsWith('s') && !snake.endsWith('ss') && snake.length > 1) {
    return snake.substring(0, snake.length - 1);
  }
  return snake;
}

const _reserved = {
  'abstract', 'as', 'assert', 'async', 'await', 'break', 'case', 'catch',
  'class', 'const', 'continue', 'default', 'do', 'dynamic', 'else', 'enum',
  'export', 'extends', 'external', 'factory', 'false', 'final', 'finally',
  'for', 'function', 'get', 'if', 'implements', 'import', 'in', 'is', 'late',
  'library', 'new', 'null', 'operator', 'part', 'return', 'set', 'static',
  'super', 'switch', 'this', 'throw', 'true', 'try', 'typedef', 'var',
  'void', 'while', 'with', 'yield', 'test', 'flutter', 'dart', //
};

final _identifier = RegExp(r'^[a-z][a-z0-9_]*$');

/// Returns why [name] cannot be a Dart package or feature name, or null.
String? invalidNameReason(String name) {
  if (name.isEmpty) return 'A name is required.';
  if (!_identifier.hasMatch(name)) {
    return '"$name" must be lower_snake_case: start with a letter and use '
        'only a-z, 0-9 and _.';
  }
  if (_reserved.contains(name)) return '"$name" is a reserved word.';
  return null;
}

/// Parses a comma-separated list of flavor names.
List<String> parseFlavors(String raw) {
  final flavors = raw
      .split(',')
      .map((f) => f.trim().toLowerCase())
      .where((f) => f.isNotEmpty)
      .toList();
  if (flavors.isEmpty) throw const FormatException('No flavor names given.');
  final name = RegExp(r'^[a-z][a-z0-9]*$');
  for (final flavor in flavors) {
    if (!name.hasMatch(flavor)) {
      throw FormatException(
        'Flavor "$flavor" must be lowercase letters and digits, starting '
        'with a letter.',
      );
    }
    if (_reserved.contains(flavor)) {
      throw FormatException('Flavor "$flavor" is a reserved word.');
    }
  }
  if (flavors.toSet().length != flavors.length) {
    throw const FormatException('Flavor names must be unique.');
  }
  return flavors;
}
