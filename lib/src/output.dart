import 'dart:io';

/// Where the CLI prints. Tests pass their own sinks.
class Output {
  Output({StringSink? out, StringSink? err})
      : _out = out ?? stdout,
        _err = err ?? stderr;

  final StringSink _out;
  final StringSink _err;

  void line([String message = '']) => _out.writeln(message);

  void step(String message) => _out.writeln('> $message');

  void file(String action, String path) {
    _out.writeln('  ${action.padRight(9)} $path');
  }

  void warn(String message) => _err.writeln('warning: $message');

  void error(String message) => _err.writeln('error: $message');
}

/// A failure the user can act on. Printed without a stack trace.
class CliException implements Exception {
  CliException(this.message, {this.exitCode = 1});

  final String message;
  final int exitCode;

  @override
  String toString() => message;
}
