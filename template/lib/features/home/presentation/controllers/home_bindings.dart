import 'package:get/get.dart';
import 'package:getx_mvp_template/features/home/presentation/controllers/home_controller.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/notes_bindings.dart';
import 'package:getx_mvp_template/features/settings/presentation/controllers/settings_bindings.dart';

/// Registers the home shell and the feature behind each tab.
class HomeBindings extends Bindings {
  @override
  void dependencies() {
    Get.put(HomeController());
    NotesBindings().dependencies();
    SettingsBindings().dependencies();
  }
}
