import 'package:get/get.dart';

/// Holds the selected bottom-navigation tab.
class HomeController extends GetxController {
  final RxInt tabIndex = 0.obs;

  void selectTab(int index) => tabIndex.value = index;
}
