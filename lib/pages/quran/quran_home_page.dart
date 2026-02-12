import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:go_router/go_router.dart';
import 'package:the_app/models/quran.dart';

class QuranHomePage extends StatefulWidget {
  const QuranHomePage({super.key});

  @override
  State<QuranHomePage> createState() => _QuranHomePageState();
}

class _QuranHomePageState extends State<QuranHomePage> {
  late Future<List<QuranChapter>> _futureChapters;

  @override
  void initState() {
    super.initState();
    _futureChapters = _loadQuranFromAssets();
  }

  Future<List<QuranChapter>> _loadQuranFromAssets() async {
    // Load the JSON file from assets
    final jsonString = await rootBundle.loadString('assets/data/quran_combined_clean.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    // Parse into model objects
    return jsonList.map((chapter) {
      final verses = (chapter['verses'] as List)
          .map((v) => QuranAyah(
                ayah_number: v['ayah_number'],
                arabic: v['arabic'],
                english: v['english'],
                mongolian: v['english'], // placeholder until Mongolian translation available
              ))
          .toList();

      return QuranChapter(
        chapter_number: chapter['surah_number'],
        surah_name_ar: chapter['surah_name_ar'],
        surah_name_en: chapter['surah_name_en'],
        surah_name_mn: chapter['surah_name_en'], // placeholder
        verses: verses,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: cs.onSecondary,
        ),
        title: Text(
          'Quran',
          style: TextStyle(color: cs.onSecondary),
        ),
        backgroundColor: cs.primary,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(
            height: 0.5,
            decoration: BoxDecoration(
              color: cs.onSurface,
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<QuranChapter>>(
        future: _futureChapters,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error loading Quran data: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No Quran data found.'));
          }

          final chapters = snapshot.data!;

          return ListView.separated(
            itemCount: chapters.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final c = chapters[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  child: Text('${c.chapter_number}'),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.surah_name_mn,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        c.surah_name_ar,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                subtitle: Text(c.surah_name_en),
                trailing: Icon(Icons.chevron_right, color: cs.outline),
                onTap: () {
                  GoRouter.of(context).push('/quran/surah', extra: c);
                },
              );
            },
          );
        },
      ),
    );
  }
}
