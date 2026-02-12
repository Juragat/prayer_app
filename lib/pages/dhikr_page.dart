import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_ce/hive.dart';

class DhikrPage extends StatefulWidget {
  const DhikrPage({super.key});

  @override
  State<DhikrPage> createState() => DhikrPageState();
}

class DhikrPageState extends State<DhikrPage> {
  late Box dhikrBox;
  PageController pageController = PageController();
  bool isLoading = true;
  int currentIndex = 0;

  // Palette (legacy constants kept where referenced; prefer theme colors)
  static const Color primaryBlue = Color(0xFF4FC3F7);
  static const Color lightBlue = Color(0xFF81D4FA);
  static const Color darkBlue = Color(0xFF0288D1);
  static const Color accentPurple = Color(0xFF9C27B0);
  static const Color softGray = Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _initializeBox();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  void _initializeBox() async {
    try {
      dhikrBox = Hive.box('mybox');

      // Add defaults if no dhikr keys exist
      if (_getDhikrKeys().isEmpty) {
        await dhikrBox.put('dhikr1', 'SubhanAllah');
        await dhikrBox.put('dhikr1_count', 0);
        await dhikrBox.put('dhikr2', 'Alhamdulillah');
        await dhikrBox.put('dhikr2_count', 0);
        await dhikrBox.put('dhikr3', 'Allahu Akbar');
        await dhikrBox.put('dhikr3_count', 0);
        await dhikrBox.put('dhikr4', 'La ilaha illallah');
        await dhikrBox.put('dhikr4_count', 0);
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<String> _getDhikrKeys() {
    return dhikrBox.keys
        .where(
          (key) =>
              key.toString().startsWith('dhikr') &&
              !key.toString().contains('_count'),
        )
        .map((key) => key.toString())
        .toList()
      ..sort(); // Sort to maintain order (dhikr1, dhikr2, etc.)
  }

  String _getDhikrName(String key) {
    return dhikrBox.get(key, defaultValue: 'Unknown Dhikr');
  }

  int _getDhikrCount(String key) {
    return dhikrBox.get('${key}_count', defaultValue: 0);
  }

  void _incrementCounter(String key) {
    int currentCount = _getDhikrCount(key);
    dhikrBox.put('${key}_count', currentCount + 1);
    setState(() {});
  }

  void _resetCounter(String key) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Reset Counter',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Text('Reset the counter for ${_getDhikrName(key)} to 0?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  dhikrBox.put('${key}_count', 0);
                  setState(() {});
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Reset'),
              ),
            ],
          ),
    );
  }

  void _editDhikr(String key) {
    final controller = TextEditingController(text: _getDhikrName(key));
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Edit Dhikr',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Enter dhikr name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: lightBlue),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryBlue, width: 2),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  final newName = controller.text.trim();
                  if (newName.isNotEmpty) {
                    dhikrBox.put(key, newName);
                    setState(() {});
                  }
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _deleteDhikr(String key) {
    final dhikrKeys = _getDhikrKeys();
    if (dhikrKeys.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Cannot delete the last dhikr'),
          backgroundColor: accentPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Delete Dhikr',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Text(
              'Are you sure you want to delete ${_getDhikrName(key)}?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  dhikrBox.delete(key);
                  dhikrBox.delete('${key}_count');
                  setState(() {});
                  Navigator.pop(context);

                  // Adjust current page if needed
                  final remainingKeys = _getDhikrKeys();
                  if (currentIndex >= remainingKeys.length &&
                      remainingKeys.isNotEmpty) {
                    pageController.animateToPage(
                      remainingKeys.length - 1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[400],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }

  void _addDhikr() {
    final dhikrKeys = _getDhikrKeys();
    if (dhikrKeys.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Maximum 10 dhikrs allowed'),
          backgroundColor: accentPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final controller = TextEditingController();
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'Add Dhikr (${dhikrKeys.length}/10)',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Enter dhikr name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: lightBlue),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryBlue, width: 2),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = controller.text.trim();
                  if (name.isNotEmpty) {
                    // Find next available dhikr key
                    final existingKeys = _getDhikrKeys();
                    int nextNumber = 1;
                    while (existingKeys.contains('dhikr$nextNumber')) {
                      nextNumber++;
                    }

                    dhikrBox.put('dhikr$nextNumber', name);
                    dhikrBox.put('dhikr${nextNumber}_count', 0);
                    setState(() {});
                  }
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Add'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: cs.primary),
        ),
      );
    }

    final dhikrKeys = _getDhikrKeys();

    if (dhikrKeys.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Dhikrs'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: _addDhikr,
            ),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.spa, size: 72, color: cs.primary),
              const SizedBox(height: 16),
              const Text('No dhikr items found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('Tap + to add your first dhikr', style: TextStyle(color: theme.textTheme.bodySmall?.color?.withOpacity(0.7))),
            ],
          ),
        ),
      );
    }

    var screenWidth = MediaQuery.of(context).size.width;
    var responsiveWidth = screenWidth;
    if (screenWidth > 450) {
      responsiveWidth = responsiveWidth * 0.7;
    }
    if (screenWidth > 750) {
      responsiveWidth = responsiveWidth * 0.5;
    }
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            if (dhikrKeys.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    dhikrKeys.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: index == currentIndex ? 20 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: index == currentIndex
                            ? cs.primary
                            : theme.colorScheme.outline.withOpacity(0.4),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  _editDhikr(dhikrKeys[currentIndex]);
                  break;
                case 'delete':
                  _deleteDhikr(dhikrKeys[currentIndex]);
                  break;
                case 'add':
                  _addDhikr();
                  break;
              }
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: primaryBlue),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'add',
                    child: Row(
                      children: [
                        Icon(Icons.add, color: primaryBlue),
                        SizedBox(width: 8),
                        Text('Add New'),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: PageView.builder(
        controller: pageController,
        onPageChanged: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        itemCount: dhikrKeys.length,
        itemBuilder: (context, index) {
          final dhikrKey = dhikrKeys[index];
          final dhikrName = _getDhikrName(dhikrKey);
          final count = _getDhikrCount(dhikrKey);

          return SafeArea(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Upper half - Display area
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AutoSizeText(
                        dhikrName,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        maxFontSize: 28,
                        minFontSize: 10,
                        maxLines: 2,
                        stepGranularity: 1,
                        overflow: TextOverflow.visible,
                      ),

                      const SizedBox(height: 40),

                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: cs.primary, width: 3),
                        ),
                        child: Center(
                          child: AutoSizeText(
                            '$count',
                            style: TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.bold,
                              color: cs.primary,
                            ),
                            maxFontSize: 52,
                            minFontSize: 6,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),

                      // const SizedBox(height: 32),
                    ],
                  ),

                  // Lower half - Reset button + Counter button
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        SizedBox(
                          width: responsiveWidth,
                          child: OutlinedButton.icon(
                            onPressed: () => _resetCounter(dhikrKey),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Reset Counter'),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: responsiveWidth,
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: () => _incrementCounter(dhikrKey),
                            icon: const Icon(Icons.touch_app_rounded),
                            label: const Text('Tap to count'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
  }

  @override
  void dispose() {
    pageController.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }
}
