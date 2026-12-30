import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_tracker/quran/quran_service.dart';

// Standard Quranic Data for Markers
const Map<int, List<int>> sajdaAyahs = {
  7: [206], 13: [15], 16: [50], 17: [109], 19: [58], 22: [18, 77], 
  25: [60], 27: [26], 32: [15], 38: [24], 41: [38], 53: [62], 84: [21], 96: [19]
};

const Map<int, Map<String, String>> surahNames = {
  1: {"ar": "الفاتحة", "en": "Al-Fatiha"}, 2: {"ar": "البقرة", "en": "Al-Baqarah"},
  3: {"ar": "آل عمران", "en": "Aal-Imran"}, 4: {"ar": "النساء", "en": "An-Nisa"},
  5: {"ar": "المائدة", "en": "Al-Ma'idah"}, 6: {"ar": "الأنعام", "en": "Al-An'am"},
  7: {"ar": "الأعراف", "en": "Al-A'raf"}, 8: {"ar": "الأنفال", "en": "Al-Anfal"},
  9: {"ar": "التوبة", "en": "At-Tawbah"}, 10: {"ar": "يونس", "en": "Yunus"},
  11: {"ar": "هود", "en": "Hud"}, 12: {"ar": "يوسف", "en": "Yusuf"},
  13: {"ar": "الرعد", "en": "Ar-Ra'd"}, 14: {"ar": "إبراهيم", "en": "Ibrahim"},
  15: {"ar": "الحجر", "en": "Al-Hijr"}, 16: {"ar": "النحل", "en": "An-Nahl"},
  17: {"ar": "الإسراء", "en": "Al-Isra"}, 18: {"ar": "الكهف", "en": "Al-Kahf"},
  19: {"ar": "مريم", "en": "Maryam"}, 20: {"ar": "طه", "en": "Ta-Ha"},
  21: {"ar": "الأنبياء", "en": "Al-Anbiya"}, 22: {"ar": "الحج", "en": "Al-Hajj"},
  23: {"ar": "المؤمنون", "en": "Al-Mu'minun"}, 24: {"ar": "النور", "en": "An-Nur"},
  25: {"ar": "الفرقان", "en": "Al-Furqan"}, 26: {"ar": "الشعراء", "en": "Ash-Shu'ara"},
  27: {"ar": "النمل", "en": "An-Naml"}, 28: {"ar": "القصص", "en": "Al-Qasas"},
  29: {"ar": "العنكبوت", "en": "Al-Ankabut"}, 30: {"ar": "الروم", "en": "Ar-Rum"},
  31: {"ar": "لقمان", "en": "Luqman"}, 32: {"ar": "السجدة", "en": "As-Sajdah"},
  33: {"ar": "الأحزاب", "en": "Al-Ahzab"}, 34: {"ar": "سبأ", "en": "Saba"},
  35: {"ar": "فاطر", "en": "Fatir"}, 36: {"ar": "يس", "en": "Ya-Sin"},
  37: {"ar": "الصافات", "en": "As-Saffat"}, 38: {"ar": "ص", "en": "Sad"},
  39: {"ar": "الزمر", "en": "Az-Zumar"}, 40: {"ar": "غافر", "en": "Ghafir"},
  41: {"ar": "فصلت", "en": "Fussilat"}, 42: {"ar": "الشورى", "en": "Ash-Shura"},
  43: {"ar": "الزخرف", "en": "Az-Zukhruf"}, 44: {"ar": "الدخان", "en": "Ad-Dukhan"},
  45: {"ar": "الجاثية", "en": "Al-Jathiyah"}, 46: {"ar": "الأحقاف", "en": "Al-Ahqaf"},
  47: {"ar": "محمد", "en": "Muhammad"}, 48: {"ar": "الفتح", "en": "Al-Fath"},
  49: {"ar": "الحجرات", "en": "Al-Hujurat"}, 50: {"ar": "ق", "en": "Qaf"},
  51: {"ar": "الذاريات", "en": "Adh-Dhariyat"}, 52: {"ar": "الطور", "en": "At-Tur"},
  53: {"ar": "النجم", "en": "An-Najm"}, 54: {"ar": "القمر", "en": "Al-Qamar"},
  55: {"ar": "الرحمن", "en": "Ar-Rahman"}, 56: {"ar": "الواقعة", "en": "Al-Waqi'ah"},
  57: {"ar": "الحديد", "en": "Al-Hadid"}, 58: {"ar": "المجادلة", "en": "Al-Mujadila"},
  59: {"ar": "الحشر", "en": "Al-Hashr"}, 60: {"ar": "الممتحنة", "en": "Al-Mumtahanah"},
  61: {"ar": "الصف", "en": "As-Saff"}, 62: {"ar": "الجمعة", "en": "Al-Jumu'ah"},
  63: {"ar": "المنافقون", "en": "Al-Munafiqun"}, 64: {"ar": "التغابن", "en": "At-Taghabun"},
  65: {"ar": "الطلاق", "en": "At-Talaq"}, 66: {"ar": "التحريم", "en": "At-Tahrim"},
  67: {"ar": "الملك", "en": "Al-Mulk"}, 68: {"ar": "القلم", "en": "Al-Qalam"},
  69: {"ar": "الحاقة", "en": "Al-Haqqah"}, 70: {"ar": "المعارج", "en": "Al-Ma'arij"},
  71: {"ar": "نوح", "en": "Nuh"}, 72: {"ar": "الجن", "en": "Al-Jinn"},
  73: {"ar": "المزمل", "en": "Al-Muzzammil"}, 74: {"ar": "المدثر", "en": "Al-Muddaththir"},
  75: {"ar": "القيامة", "en": "Al-Qiyamah"}, 76: {"ar": "الإنسان", "en": "Al-Insan"},
  77: {"ar": "المرسلات", "en": "Al-Mursalat"}, 78: {"ar": "النبأ", "en": "An-Naba"},
  79: {"ar": "النازعات", "en": "An-Nazi'at"}, 80: {"ar": "عبس", "en": "Abasa"},
  81: {"ar": "التكوير", "en": "At-Takwir"}, 82: {"ar": "الانفطار", "en": "Al-Infitar"},
  83: {"ar": "المطففين", "en": "Al-Mutaffifin"}, 84: {"ar": "الانشقاق", "en": "Al-Inshiqaq"},
  85: {"ar": "البروج", "en": "Al-Buruj"}, 86: {"ar": "الطارق", "en": "At-Tariq"},
  87: {"ar": "الأعلى", "en": "Al-A'la"}, 88: {"ar": "الغاشية", "en": "Al-Ghashiyah"},
  89: {"ar": "الفجر", "en": "Al-Fajr"}, 90: {"ar": "البلد", "en": "Al-Balad"},
  91: {"ar": "الشمس", "en": "Ash-Shams"}, 92: {"ar": "الليل", "en": "Al-Lail"},
  93: {"ar": "الضحى", "en": "Ad-Duha"}, 94: {"ar": "الشرح", "en": "Ash-Sharh"},
  95: {"ar": "التين", "en": "At-Tin"}, 96: {"ar": "العلق", "en": "Al-Alaq"},
  97: {"ar": "القدر", "en": "Al-Qadr"}, 98: {"ar": "البينة", "en": "Al-Bayyina"},
  99: {"ar": "الزلزلة", "en": "Az-Zalzalah"}, 100: {"ar": "العاديات", "en": "Al-Adiyat"},
  101: {"ar": "القارعة", "en": "Al-Qari'ah"}, 102: {"ar": "التكاثر", "en": "At-Takathur"},
  103: {"ar": "العصر", "en": "Al-Asr"}, 104: {"ar": "الهمزة", "en": "Al-Humazah"},
  105: {"ar": "الفيل", "en": "Al-Fil"}, 106: {"ar": "قريش", "en": "Quraysh"},
  107: {"ar": "الماعون", "en": "Al-Ma'un"}, 108: {"ar": "الكوثر", "en": "Al-Kawthar"},
  109: {"ar": "الكافرون", "en": "Al-Kafirun"}, 110: {"ar": "النصر", "en": "An-Nasr"},
  111: {"ar": "المسد", "en": "Al-Masad"}, 112: {"ar": "الإخلاص", "en": "Al-Ikhlas"},
  113: {"ar": "الفلق", "en": "Al-Falaq"}, 114: {"ar": "الناس", "en": "An-Nas"},
};

class QuranBrowseTab extends StatefulWidget {
  const QuranBrowseTab({super.key});

  @override
  State<QuranBrowseTab> createState() => _QuranBrowseTabState();
}

class _QuranBrowseTabState extends State<QuranBrowseTab> {
  int selectedSurah = 1;
  String selectedLanguage = "en";
  double arabicFontSize = 26;
  double translationFontSize = 16;
  bool readingMode = false;
  int bookmarkedAyah = -1;
  bool isRedirecting = true;

  final ScrollController _scrollController = ScrollController();
  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedSurah = prefs.getInt('surah') ?? 1;
      selectedLanguage = prefs.getString('lang') ?? "en";
      arabicFontSize = prefs.getDouble('arSize') ?? 26.0;
      translationFontSize = prefs.getDouble('enSize') ?? 16.0;
      readingMode = prefs.getBool('readMode') ?? false;
      bookmarkedAyah = prefs.getInt('bookmark_$selectedSurah') ?? -1;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        double savedOffset = prefs.getDouble('scroll_$selectedSurah') ?? 0.0;
        _scrollController.jumpTo(savedOffset);
      }
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => isRedirecting = false);
      });
    });

    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        _saveSetting('scroll_$selectedSurah', _scrollController.offset);
      }
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is int) await prefs.setInt(key, value);
    if (value is String) await prefs.setString(key, value);
    if (value is double) await prefs.setDouble(key, value);
    if (value is bool) await prefs.setBool(key, value);
  }

  void _shareAyatAsImage(String arabic, String translation, int ayahNum) async {
    HapticFeedback.lightImpact();
    final surahName = surahNames[selectedSurah]!["en"];

    final Uint8List imageBytes = await _screenshotController.captureFromWidget(
      Container(
        padding: const EdgeInsets.all(40),
        width: 1080,
        decoration: const BoxDecoration(
          color: Color(0xFF090909),
          image: DecorationImage(
            image: NetworkImage("https://www.transparenttextures.com/patterns/dark-matter.png"),
            opacity: 0.1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, color: Color(0xFFE6C79C), size: 40),
            const SizedBox(height: 30),
            Text(
              arabic,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 48, color: Colors.white, fontWeight: FontWeight.bold, height: 1.6),
            ),
            const SizedBox(height: 30),
            Text(
              "\"$translation\"",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, color: Color(0xFFE6C79C), fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 50),
            const Divider(color: Colors.white10),
            const SizedBox(height: 20),
            Text(
              "Surah $surahName ($selectedSurah:$ayahNum)",
              style: const TextStyle(color: Colors.white38, fontSize: 20),
            ),
            const SizedBox(height: 10),
            const Text(
              "Created with Taqwa Tracker 🌙",
              style: TextStyle(color: Color(0xFFE6C79C), fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final imagePath = await File('${directory.path}/ayat_share.png').create();
    await imagePath.writeAsBytes(imageBytes);

    await Share.shareXFiles(
      [XFile(imagePath.path)],
      text: "Check out this beautiful Ayat from Taqwa Tracker 🌙",
    );
    }

  void _changeSurah(int s) {
    setState(() {
      selectedSurah = s;
      bookmarkedAyah = -1;
    });
    _saveSetting('surah', s);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _showSurahSearch() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) {
        String query = "";
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredList = surahNames.entries.where((e) {
              final search = query.toLowerCase();
              return e.key.toString().contains(search) || 
                     e.value["en"]!.toLowerCase().contains(search) || 
                     e.value["ar"]!.contains(search);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10))),
                  const SizedBox(height: 20),
                  TextField(
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search Surah...",
                      hintStyle: const TextStyle(color: Colors.white30),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFFE6C79C)),
                      filled: true,
                      fillColor: Colors.black38,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                    onChanged: (val) => setModalState(() => query = val),
                  ),
                  Expanded(
                    child: ListView.separated(
                      separatorBuilder: (_, __) => const Divider(color: Colors.white10, height: 1),
                      itemCount: filteredList.length,
                      itemBuilder: (context, i) {
                        final entry = filteredList[i];
                        return ListTile(
                          title: Text("${entry.key}. ${entry.value["en"]}", style: const TextStyle(color: Colors.white)),
                          trailing: Text(entry.value["ar"]!, style: const TextStyle(color: Color(0xFFE6C79C), fontSize: 18)),
                          onTap: () {
                            _changeSurah(entry.key);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(color: Color(0xFF1C1C1E), borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Translation", style: TextStyle(color: Colors.white, fontSize: 16)),
                  DropdownButton<String>(
                    dropdownColor: const Color(0xFF1C1C1E),
                    underline: const SizedBox(),
                    value: selectedLanguage,
                    items: const [
                      DropdownMenuItem(value: "en", child: Text("English", style: TextStyle(color: Colors.white))),
                      DropdownMenuItem(value: "ur", child: Text("Urdu", style: TextStyle(color: Colors.white))),
                      DropdownMenuItem(value: "hi", child: Text("Hindi", style: TextStyle(color: Colors.white))),
                    ],
                    onChanged: (lang) {
                      if (lang != null) {
                        setState(() => selectedLanguage = lang);
                        _saveSetting('lang', lang);
                        setModalState(() {});
                      }
                    },
                  ),
                ],
              ),
              const Divider(color: Colors.white10),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text("Reading Mode Only", style: TextStyle(color: Colors.white, fontSize: 16)),
                activeColor: const Color(0xFFE6C79C),
                value: readingMode, 
                onChanged: (v) {
                  setState(() => readingMode = v);
                  _saveSetting('readMode', v);
                  setModalState(() {});
                }
              ),
              _slider("Arabic Size", arabicFontSize, 26.0, (v) { 
                setState(() => arabicFontSize = v); 
                _saveSetting('arSize', v);
              }),
              _slider("Translation Size", translationFontSize, 16.0, (v) { 
                setState(() => translationFontSize = v); 
                _saveSetting('enSize', v);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _slider(String label, double currentValue, double defaultValue, Function(double) onSave) {
    return StatefulBuilder(
      builder: (context, setSliderState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(color: Colors.white60, fontSize: 13)),
                TextButton(
                  onPressed: () {
                    setSliderState(() => currentValue = defaultValue);
                    onSave(defaultValue);
                  },
                  child: const Text("Reset", style: TextStyle(color: Color(0xFFE6C79C), fontSize: 12)),
                )
              ],
            ),
            Slider.adaptive(
              value: currentValue, min: 16, max: 40, 
              activeColor: const Color(0xFFE6C79C),
              onChanged: (v) => setSliderState(() => currentValue = v),
              onChangeEnd: (v) => onSave(v),
            ),
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFF090909),
          // We add the tune icon here so it remains accessible in the Browse tab
          floatingActionButton: FloatingActionButton(
            backgroundColor: const Color(0xFF1C1C1E),
            onPressed: _openSettings,
            child: const Icon(Icons.tune, color: Color(0xFFE6C79C)),
          ),
          body: ListView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildTopHeader(),
              _buildAyahListContent(),
              _buildNavigationButtons(),
            ],
          ),
        ),
        if (isRedirecting)
          Container(
            color: const Color(0xFF090909),
            width: double.infinity,
            height: double.infinity,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 40, height: 40,
                    child: CircularProgressIndicator(color: Color(0xFFE6C79C), strokeWidth: 2),
                  ),
                  const SizedBox(height: 24),
                  Text("Resuming your progress...", style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTopHeader() {
    final name = surahNames[selectedSurah];
    return GestureDetector(
      onTap: _showSurahSearch,
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.05))
        ),
        child: Column(
          children: [
            Text(name?["ar"] ?? "", style: const TextStyle(color: Color(0xFFE6C79C), fontSize: 42, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("${name?["en"]}", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 18)),
                const Icon(Icons.keyboard_arrow_down, color: Color(0xFFE6C79C)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAyahListContent() {
    final ayahCount = QuranService.getAyahCount(selectedSurah);
    return Column(
      children: List.generate(ayahCount + 1, (index) {
        if (index == 0) return _buildBismillah();
        final ayahNumber = index;
        final isBookmarked = bookmarkedAyah == ayahNumber;
        final isSajda = sajdaAyahs[selectedSurah]?.contains(ayahNumber) ?? false;
        final arabic = QuranService.getArabic(selectedSurah, ayahNumber);
        final translation = QuranService.getTranslation(selectedSurah, ayahNumber, selectedLanguage);

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05)))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: const Color(0xFFE6C79C).withOpacity(0.1),
                    child: Text("$ayahNumber", style: const TextStyle(color: Color(0xFFE6C79C), fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                  if (isSajda) 
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                      child: const Text("SAJDA", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border, color: isBookmarked ? const Color(0xFFE6C79C) : Colors.white24),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      setState(() => bookmarkedAyah = ayahNumber);
                      _saveSetting('bookmark_$selectedSurah', ayahNumber);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(arabic, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: TextStyle(fontSize: arabicFontSize, color: Colors.white, height: 1.9)),
              if (!readingMode) ...[
                const SizedBox(height: 16),
                Text(translation, style: TextStyle(fontSize: translationFontSize, color: const Color(0xFFE6C79C).withOpacity(0.8), height: 1.5)),
              ],
              const SizedBox(height: 20),
              InkWell(
                onTap: () => _shareAyatAsImage(arabic, translation, ayahNumber),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6C79C).withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE6C79C).withOpacity(0.2))
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.share_outlined, color: Color(0xFFE6C79C), size: 18),
                      SizedBox(width: 12),
                      Text("share this ayat with your friend", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.5)),
                      Spacer(),
                      Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildBismillah() {
    if (selectedSurah == 1 || selectedSurah == 9) return const SizedBox();
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 30),
        child: Text("بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ", style: TextStyle(color: Color(0xFFE6C79C), fontSize: 32)),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Row(
        children: [
          if (selectedSurah > 1) Expanded(child: _navButton("Previous", () => _changeSurah(selectedSurah - 1))),
          if (selectedSurah > 1 && selectedSurah < 114) const SizedBox(width: 15),
          if (selectedSurah < 114) Expanded(child: _navButton("Next Surah", () => _changeSurah(selectedSurah + 1))),
        ],
      ),
    );
  }

  Widget _navButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1C1C1E),
        foregroundColor: const Color(0xFFE6C79C),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 18),
      ),
      onPressed: onPressed,
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }
}