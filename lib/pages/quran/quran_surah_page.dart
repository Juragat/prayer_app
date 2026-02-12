import 'package:flutter/material.dart';
import 'package:the_app/models/quran.dart';

class QuranSurahPage extends StatelessWidget {
  final QuranChapter chapter;
  const QuranSurahPage({super.key, required this.chapter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(chapter.surah_name_mn),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: chapter.verses.length + 1, // +1 for the header
        separatorBuilder: (_, __) => Divider(
          color: cs.outline.withOpacity(0.3),
          height: 1,
          thickness: 1,
        ),
        itemBuilder: (context, index) {
          if (index == 0) {
            // Scrollable header
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                color: cs.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    chapter.surah_name_ar,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: cs.onPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${chapter.surah_name_mn} • ${chapter.surah_name_en}',
                    style: TextStyle(color: cs.onPrimary.withOpacity(0.85)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '﷽',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(color: cs.onPrimary, fontSize: 28),
                  ),
                ],
              ),
            );
          }

          // Show ayah content
          final QuranAyah ayah = chapter.verses[index - 1];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      '${chapter.chapter_number}:${ayah.ayah_number}',
                      style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  ayah.arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 20,
                    height: 1.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  ayah.english,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
                const SizedBox(height: 2),
                Text(
                  ayah.mongolian,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
