import 'package:flutter/material.dart';

final Color _lightScaffold = Colors.grey[200]!;
// final Color _lightScaffold = const Color.fromARGB(255, 173, 173, 173);

final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: Brightness.light,
    surface: _lightScaffold,
    onSurface: Colors.black,
  ),
  scaffoldBackgroundColor: _lightScaffold,
  appBarTheme: const AppBarTheme(
    elevation: 0,
    centerTitle: true,
  ),
);
