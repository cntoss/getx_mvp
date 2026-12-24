import 'dart:convert';

import 'template_bundle.g.dart';

/// Package name and display name used inside the bundled template app.
const String templatePackage = 'getx_mvp_template';
const String templateAppName = 'GetX MVP Template';

/// The bundled template app: relative path to file content.
Map<String, String> templateFiles() {
  return {
    for (final entry in templateBundle.entries)
      entry.key: utf8.decode(base64Decode(entry.value)),
  };
}
