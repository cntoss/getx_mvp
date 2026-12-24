import 'package:get/get.dart';
import 'package:getx_mvp_template/core/utils/dialog_helper.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';

class SettingsController extends GetxController {
  SettingsController(this._global);

  final GlobalController _global;

  Future<void> logout() async {
    final confirmed = await DialogHelper.showConfirmationDialog(
      title: 'Log out',
      description: 'Are you sure you want to log out?',
      confirmLabel: 'Log out',
      cancelLabel: 'Cancel',
    );
    if (confirmed) await _global.logout();
  }
}
