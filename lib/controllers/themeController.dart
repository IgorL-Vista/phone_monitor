import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  static ThemeController get to => Get.find();
  final box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    getThemeModeFromPreferences();
  }

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode themeMode) async {
    Get.changeThemeMode(themeMode);
    _themeMode = themeMode;
    update();
    await box.write('theme', themeMode.name);
  }

  Future<void> getThemeModeFromPreferences() {
    final String themeText = box.read('theme') ?? 'system';
    final themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == themeText,
      orElse: () => ThemeMode.system,
    );
    return setThemeMode(themeMode);
  }
}
