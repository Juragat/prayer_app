import 'package:flutter/material.dart';

class ThemeController {
  final ValueNotifier<ThemeMode> mode = ValueNotifier<ThemeMode>(ThemeMode.system);
  void setMode(ThemeMode newMode) => mode.value = newMode;
}

final ThemeController themeController = ThemeController();

