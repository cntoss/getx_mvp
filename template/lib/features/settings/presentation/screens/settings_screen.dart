import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/theme/theme_controller.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';
import 'package:getx_mvp_template/features/settings/presentation/controllers/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    final global = Get.find<GlobalController>();
    final theme = Get.find<ThemeController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          Obx(() {
            final user = global.user.value;
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(user?.name ?? ''),
              subtitle: Text(user?.email ?? ''),
            );
          }),
          const Divider(),
          Obx(
            () => SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark mode'),
              value: theme.isDark,
              onChanged: (enabled) => theme.setDark(enabled: enabled),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log out'),
            onTap: controller.logout,
          ),
        ],
      ),
    );
  }
}
