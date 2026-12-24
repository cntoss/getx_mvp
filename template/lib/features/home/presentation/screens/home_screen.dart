import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/features/home/presentation/controllers/home_controller.dart';
import 'package:getx_mvp_template/features/notes/presentation/screens/notes_screen.dart';
import 'package:getx_mvp_template/features/settings/presentation/screens/settings_screen.dart';

/// App shell: one tab per top-level feature, state kept across switches.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.tabIndex.value,
          children: const [NotesScreen(), SettingsScreen()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.tabIndex.value,
          onDestinationSelected: controller.selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt),
              label: 'Notes',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
