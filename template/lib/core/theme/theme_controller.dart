import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/constants/storage_keys.dart';
import 'package:getx_mvp_template/core/preferences/app_shared_pref.dart';

/// Holds and persists the light/dark choice.
class ThemeController extends GetxController {
  ThemeController(this._prefs);

  final AppSharedPref _prefs;

  late final Rx<ThemeMode> mode = _read().obs;

  bool get isDark => mode.value == ThemeMode.dark;

  ThemeMode _read() {
    switch (_prefs.getStringValue(StorageKeys.themeMode)) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setDark({required bool enabled}) async {
    mode.value = enabled ? ThemeMode.dark : ThemeMode.light;
    Get.changeThemeMode(mode.value);
    await _prefs.setStringValue(StorageKeys.themeMode, mode.value.name);
  }
}
