import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'pages/home_page.dart';
import 'pages/settings_page.dart';
import 'pages/explore_page.dart';
import 'pages/links_page.dart';
import 'pages/detail_page.dart';
import 'pages/dhikr_page.dart';
import 'models/models.dart';
import 'pages/quran/quran_home_page.dart';
import 'pages/quran/quran_surah_page.dart';
import 'models/quran.dart';
import 'dart:ui';
import 'theme/light_theme.dart';
import 'theme/dark_theme.dart';
import 'theme/theme_controller.dart';

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const MainTabScreen()),
    GoRoute(
      path: '/quran',
      builder: (context, state) => const QuranHomePage(),
    ),
    GoRoute(
      path: '/quran/surah',
      builder: (context, state) {
        final chapter = state.extra as QuranChapter;
        return QuranSurahPage(chapter: chapter);
      },
    ),
    GoRoute(
      path: '/links',
      builder: (context, state) {
        final category = state.extra as Category;
        return LinksPage(category: category);
      },
    ),
    GoRoute(
      path: '/details',
      builder: (context, state) {
        final topic = state.extra as Topic;
        return DetailPage(topic: topic);
      },
    ),
    GoRoute(
      path: '/dhikr',
      builder: (context, state) {
        return DhikrPage();
      },
    ),
  ],
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);
  await Hive.openBox('mybox');
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController.mode,
      builder: (context, themeMode, _) {
        return MaterialApp.router(
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeMode,
          routerConfig: router,
          builder: (context, child) {
            // Derive system UI overlay from current theme brightness
            // final brightness = Theme.of(context).brightness;
            final overlay = SystemUiOverlayStyle(
              statusBarColor: const Color.fromARGB(91, 0, 0, 0),
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.light,
            );
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlay,
              child: child!,
            );
          },
        );
      },
    );
  }
}

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _currentIndex = 0;
  final List<Widget?> _screens = [
    const MyHomePage(),
    null, // Lazy init: QiblaScreen for "Others"
    null, // Lazy init: QiblaScreen for "Xplore"
    const SettingsPage(),
  ];

  void _onTap(int index) {
    setState(() {
      _currentIndex = index;
      // Lazily instantiate pages that require permissions when first opened
      if (_screens[index] == null) {
        if (index == 1 || index == 2) {
          _screens[index] = const QiblaScreen();
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens.map((w) => w ?? const SizedBox.shrink()).toList(),
      ),
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            color: Colors.black.withOpacity(0.2),
            child: BottomNavigationBar(
              selectedItemColor: Colors.white,
              unselectedItemColor: Colors.white70,
              backgroundColor: const Color.fromARGB(0, 0, 0, 0),
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              currentIndex: _currentIndex,
              onTap: _onTap,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home, size: 22),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.book_outlined, size: 22),
                  label: 'Others',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.explore_outlined, size: 22),
                  label: 'Xplore',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.settings_outlined, size: 22),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
