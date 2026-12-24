import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/config/app_config.dart';
import 'package:getx_mvp_template/core/routes/app_routes.dart';
import 'package:getx_mvp_template/core/theme/app_theme.dart';
import 'package:getx_mvp_template/core/theme/theme_controller.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/offline_banner.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: Get.find<ThemeController>().mode.value,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.fadeIn,
      builder: (context, child) {
        return OfflineBanner(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
