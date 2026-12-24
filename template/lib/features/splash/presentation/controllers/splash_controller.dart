import 'package:get/get.dart';
import 'package:getx_mvp_template/core/routes/app_routes.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';

/// Decides where the app starts: home when a session exists, login otherwise.
class SplashController extends GetxController {
  SplashController(this._global);

  final GlobalController _global;

  @override
  void onReady() {
    super.onReady();
    _route();
  }

  Future<void> _route() async {
    final hasSession = await _global.restoreSession();
    await Get.offAllNamed<void>(hasSession ? AppRoutes.home : AppRoutes.login);
  }
}
