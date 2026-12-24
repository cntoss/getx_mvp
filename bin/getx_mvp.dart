import 'dart:io';

import 'package:getx_mvp/getx_mvp.dart';

Future<void> main(List<String> args) async {
  exitCode = await GetxMvpRunner().run(args);
}
