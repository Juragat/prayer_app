class QuranAyah {
  final int ayah_number;
  final String arabic;
  final String english;
  final String mongolian;

  QuranAyah({
    required this.ayah_number,
    required this.arabic,
    required this.english,
    required this.mongolian,
  });
}

class QuranChapter {
  final int chapter_number;
  final String surah_name_ar;
  final String surah_name_en;
  final String surah_name_mn;
  final List<QuranAyah> verses;

  QuranChapter({
    required this.chapter_number,
    required this.surah_name_ar,
    required this.surah_name_en,
    required this.surah_name_mn,
    required this.verses,
  });
}