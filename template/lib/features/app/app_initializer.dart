import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:getx_mvp_template/core/config/app_config.dart';
import 'package:getx_mvp_template/core/network/dio_api_client.dart';
import 'package:getx_mvp_template/core/network/interceptors/auth_interceptor.dart';
import 'package:getx_mvp_template/core/preferences/app_shared_pref.dart';
import 'package:getx_mvp_template/core/preferences/preferences.dart';
import 'package:getx_mvp_template/core/services/connectivity_service.dart';
import 'package:getx_mvp_template/core/theme/theme_controller.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';

/// Registers app-wide dependencies, in dependency order, before the first
/// frame.
class AppInitializer {
  const AppInitializer._();

  static Future<void> init() async {
    // 1. Storage
    final sharedPreferences = await SharedPreferences.getInstance();
    final appSharedPref = Get.put(
      AppSharedPref(sharedPreferences),
      permanent: true,
    );
    final preferences = Get.put(
      Preferences(const FlutterSecureStorage()),
      permanent: true,
    );

    // 2. Network
    final dio = DioApiClient.createDio(
      baseUrl: AppConfig.apiBaseUrl,
      interceptors: [
        AuthInterceptor(
          readToken: preferences.getAccessToken,
          onUnauthorized: _onUnauthorized,
        ),
        if (kDebugMode) PrettyDioLogger(requestBody: true),
      ],
    );
    Get.put(DioApiClient(dio), permanent: true);

    // 3. Services
    Get.put(ConnectivityService(), permanent: true);
    // getx_mvp:services

    // 4. Global controllers
    Get.put(ThemeController(appSharedPref), permanent: true);
    Get.put(GlobalController(preferences), permanent: true);
  }

  static void _onUnauthorized() {
    if (!Get.isRegistered<GlobalController>()) return;
    final global = Get.find<GlobalController>();
    if (global.isLoggedIn) global.logout();
  }
}
