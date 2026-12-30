import 'package:flutter/services.dart';

class QuranService {
  static Map<String, String> _arabic = {};
  static Map<String, String> _translationEn = {};
  static Map<String, String> _translationUr = {};
  static Map<String, String> _translationHi = {};

  static bool _loaded = false;

  // 🔹 1. Ayahs per page constant
  static const int ayahsPerPage = 15;

  static Future<void> loadQuranFiles() async {
    if (_loaded) return;

    final arabicData =
        await rootBundle.loadString('assets/quran/madinah.txt');
    final enData =
        await rootBundle.loadString('assets/quran/translation_en.txt');
    final urData =
        await rootBundle.loadString('assets/quran/translation_ur.txt');
    final hiData =
        await rootBundle.loadString('assets/quran/translation_hi.txt');

    _arabic = _parseFile(arabicData);
    _translationEn = _parseFile(enData);
    _translationUr = _parseFile(urData);
    _translationHi = _parseFile(hiData);

    _loaded = true;
  }

  static Map<String, String> _parseFile(String data) {
    final Map<String, String> result = {};
    final lines = data.split('\n');

    for (var line in lines) {
      if (line.trim().isEmpty) continue;

      final parts = line.split('|');
      if (parts.length < 3) continue;

      final key = "${parts[0]}:${parts[1]}";
      result[key] = parts.sublist(2).join('|').trim();
    }

    return result;
  }

  static String getArabic(int surah, int ayah) {
    return _arabic["$surah:$ayah"] ?? "";
  }

  static String getTranslation(
      int surah, int ayah, String language) {
    final key = "$surah:$ayah";

    if (language == "ur") return _translationUr[key] ?? "";
    if (language == "hi") return _translationHi[key] ?? "";

    return _translationEn[key] ?? "";
  }
static int getAyahCount(int surah) {
  int count = 0;

  _arabic.forEach((key, value) {
    if (key.startsWith("$surah:")) {
      count++;
    }
  });

  return count;
}
  // 🔹 2. Function to get Ayahs for a specific page
  static List<Map<String, int>> getAyahsForPage(int page) {
    List<Map<String, int>> result = [];

    int startIndex = (page - 1) * ayahsPerPage;
    int endIndex = startIndex + ayahsPerPage;

    int counter = 0;

    for (var key in _arabic.keys) {
      if (counter >= startIndex && counter < endIndex) {
        final parts = key.split(':');
        result.add({
          "surah": int.parse(parts[0]),
          "ayah": int.parse(parts[1]),
        });
      }
      counter++;
    }

    return result;
  }
}


