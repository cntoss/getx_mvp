import 'package:flutter/material.dart';
import 'package:getx_mvp_template/features/app/app_initializer.dart';
import 'package:getx_mvp_template/features/app/my_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInitializer.init();
  runApp(const MyApp());
}
