import 'package:flutter/material.dart';

// Match current home page dark background tone
const Color _darkScaffold = Color.fromARGB(255, 14, 18, 23);

final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: Brightness.dark,
    surface: _darkScaffold,
    onSurface: Colors.white
  ),
  scaffoldBackgroundColor: _darkScaffold,
  appBarTheme: const AppBarTheme(
    elevation: 0,
    centerTitle: true,
  ),
);
