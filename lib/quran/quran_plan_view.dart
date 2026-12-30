import '../services/notification_service.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

// --- QURAN PLAN MANAGER ---
class QuranPlanManager {
  static Map<String, int> getPagesForSalah({
    required int currentDay,
    required int salahIndex,
    required int totalDays,
  }) {
    if (totalDays < 1) totalDays = 30;
    const int totalPages = 604;
    int totalSlots = totalDays * 5;
    int globalSlotIndex = ((currentDay - 1) * 5) + salahIndex;

    int startPage = ((globalSlotIndex * totalPages) / totalSlots).floor() + 1;
    int endPage = (((globalSlotIndex + 1) * totalPages) / totalSlots).floor();

    if (startPage > totalPages) startPage = totalPages;
    if (endPage > totalPages) endPage = totalPages;
    if (endPage < startPage) endPage = startPage - 1;

    return {
      'start': startPage,
      'end': endPage,
      'count': (endPage - startPage + 1) < 0 ? 0 : (endPage - startPage + 1),
    };
  }

  static bool isDayComplete(Map<String, dynamic>? status) {
    if (status == null) return false;
    return status['Fajr'] == true &&
        status['Dhuhr'] == true &&
        status['Asr'] == true &&
        status['Maghrib'] == true &&
        status['Isha'] == true;
  }
}

class QuranPlanView extends StatefulWidget {
  final Map<String, dynamic> data;
  final String uid;

  const QuranPlanView({super.key, required this.data, required this.uid});

  @override
  State<QuranPlanView> createState() => _QuranPlanViewState();
}

class _QuranPlanViewState extends State<QuranPlanView> {
  final GlobalKey _shareKey = GlobalKey();
  final Color gold = const Color(0xFFE6C79C);
  final Color bgBlack = const Color(0xFF000000);
  final Color cardGrey = const Color(0xFF111111);
  final Color dangerRed = const Color(0xFFFF453A);

  double _arabicFontSize = 30.0;
  double _translationFontSize = 16.0;
  String _selectedLang = 'English';
  final TextEditingController _customDayController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkAndResetForNewDay();
  }

  void _checkAndResetForNewDay() async {
  if (widget.data['quranPlan'] != true) return;

  final rawLastUpdated = widget.data['lastUpdated'];

  DateTime lastDate;

  if (rawLastUpdated is int) {
    lastDate = DateTime.fromMillisecondsSinceEpoch(rawLastUpdated);
  } else if (rawLastUpdated is String) {
    lastDate = DateTime.tryParse(rawLastUpdated) ?? DateTime.now();
  } else {
    lastDate = DateTime.now();
  }

  DateTime now = DateTime.now();

  if (now.year != lastDate.year ||
      now.month != lastDate.month ||
      now.day != lastDate.day) {

    if (QuranPlanManager.isDayComplete(widget.data['dailyStatus'])) {

      int nextDay = (widget.data['quranCurrentDay'] ?? 1) + 1;
      int totalDays =
          int.tryParse(widget.data['quranTotalDays']?.toString() ?? '30') ?? 30;

      if (nextDay <= totalDays) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(widget.uid)
            .update({
          'quranCurrentDay': nextDay,
          'dailyStatus': {
            'Fajr': false,
            'Dhuhr': false,
            'Asr': false,
            'Maghrib': false,
            'Isha': false,
          },
          'lastUpdated': DateTime.now().millisecondsSinceEpoch,
        });
      }
    }
  }
}


  @override
  void dispose() {
    _customDayController.dispose();
    super.dispose();
  }

  void _initializePlan(int days) async {
  await FirebaseFirestore.instance.collection('users').doc(widget.uid).update({
    'quranPlan': true,
    'quranTotalDays': days,
    'quranCurrentDay': 1,
    'currentProgress': 0,
    'dailyStatus': {
      'Fajr': false,
      'Dhuhr': false,
      'Asr': false,
      'Maghrib': false,
      'Isha': false
    },
    'lastUpdated': DateTime.now().millisecondsSinceEpoch,
  });

  // Schedule Day 2 notification
  await NotificationService.scheduleNextDayReminders(2);
}


  Widget _buildSelectionScreen() {
    return Container(
      color: bgBlack,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("CHOOSE YOUR", style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 3)),
          const Text("Journey", style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold, letterSpacing: -1)),
          const SizedBox(height: 10),
          Text("“The best amongst you is the one who learns the Qur'an and teaches it.”",
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14, fontStyle: FontStyle.italic)),
          const SizedBox(height: 40),
          _selectionCard("The Monthly Sprint", "30 Days Challenge", 30, Icons.bolt),
          _selectionCard("The Deep Devotion", "90 Days Challenge", 90, Icons.favorite),
          GestureDetector(
            onTap: _showCustomDayPicker,
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: cardGrey,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Row(
                children: [
                  Icon(Icons.edit_calendar, color: gold, size: 28),
                  const SizedBox(width: 20),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Custom Plan", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text("Choose 7 to 120 days", style: TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                  const Spacer(),
                  Icon(Icons.add, color: gold.withOpacity(0.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectionCard(String title, String subtitle, int days, IconData icon) {
    return GestureDetector(
      onTap: () => _initializePlan(days),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: cardGrey,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Icon(icon, color: gold, size: 28),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, color: gold.withOpacity(0.3), size: 14),
          ],
        ),
      ),
    );
  }

  void _showCustomDayPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardGrey,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 30, right: 30, top: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("How many days?", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: _customDayController,
              keyboardType: TextInputType.number,
              autofocus: true,
              textAlign: TextAlign.center,
              style: TextStyle(color: gold, fontSize: 32, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: "7 - 120",
                hintStyle: const TextStyle(color: Colors.white10),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: gold.withOpacity(0.2))),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: gold)),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                onPressed: () {
                  int? d = int.tryParse(_customDayController.text);
                  if (d != null && d >= 7 && d <= 120) {
                    Navigator.pop(context);
                    _initializePlan(d);
                  }
                },
                child: const Text("START CHALLENGE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isPlanActive = widget.data['quranPlan'] ?? false;
    if (!isPlanActive) return _buildSelectionScreen();

    int totalDays = int.tryParse(widget.data['quranTotalDays']?.toString() ?? '30') ?? 30;
    int day = widget.data['quranCurrentDay'] ?? 1;
    int progress = widget.data['currentProgress'] ?? 0;
    Map<String, dynamic> status = widget.data['dailyStatus'] ?? {};

    if (QuranPlanManager.isDayComplete(status)) return _buildSuccessView(day);

    final List<String> salahOrder = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

    return Scaffold(
      backgroundColor: bgBlack,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 60),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("DAY $day", style: TextStyle(color: gold, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1)),
                  Text("TARGET: $totalDays DAYS PLAN", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(border: Border.all(color: gold.withOpacity(0.3)), borderRadius: BorderRadius.circular(10)),
                child: Text("${604 - progress} PGS LEFT", style: TextStyle(color: gold, fontSize: 10, fontWeight: FontWeight.w900)),
              ),
            ]),
            const SizedBox(height: 30),
            Expanded(
              child: Column(
                children: salahOrder.asMap().entries.map((entry) {
                  int index = entry.key;
                  String salah = entry.value;
                  bool isSalahDone = status[salah] ?? false;
                  bool isLocked = !isSalahDone && index != 0 && !(status[salahOrder[index - 1]] ?? false);

                  var range = QuranPlanManager.getPagesForSalah(
                    currentDay: day,
                    salahIndex: index,
                    totalDays: totalDays
                  );

                  return Expanded(
                    child: GestureDetector(
                      onTap: (isSalahDone || isLocked) ? null : () => _openReadingMode(salah, range['start']!, range['end']!),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: isSalahDone ? Colors.white.withOpacity(0.02) : (isLocked ? Colors.transparent : cardGrey),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: isLocked ? Colors.white.withOpacity(0.05) : Colors.transparent),
                        ),
                        child: Row(children: [
                          Icon(isSalahDone ? Icons.check_circle : (isLocked ? Icons.lock_outline : Icons.radio_button_off), color: isLocked ? Colors.white12 : gold, size: 24),
                          const SizedBox(width: 15),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(salah, style: TextStyle(color: isLocked ? Colors.white24 : Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                              if (!isLocked)
                                Text("Pages ${range['start']} - ${range['end']} (${range['count']} pgs)",
                                  style: TextStyle(color: gold.withOpacity(0.4), fontSize: 11)),
                            ],
                          ),
                          const Spacer(),
                          if (!isSalahDone && !isLocked) Icon(Icons.arrow_forward_ios, size: 12, color: gold.withOpacity(0.2)),
                        ]),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Center(child: TextButton(onPressed: _showResetWarning, child: Text("RESET PROGRESS", style: TextStyle(color: dangerRed, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)))),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _shareAsImage(Map v) async {
    try {
      RenderRepaintBoundary boundary = _shareKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();
      final directory = await getTemporaryDirectory();
      final imagePath = await File('${directory.path}/quran_ayat.png').create();
      await imagePath.writeAsBytes(pngBytes);
      await Share.shareXFiles([XFile(imagePath.path)], text: "Taqwa Tracker: Download on PlayStore");
    } catch (e) { debugPrint("Share Error: $e"); }
  }

  Future<List<Map<String, dynamic>>> _loadQuranData(int startPage, int endPage) async {
    List<Map<String, dynamic>> verses = [];
    try {
      String transFile = _selectedLang == 'Urdu' ? 'translation_ur.txt' : (_selectedLang == 'Hindi' ? 'translation_hi.txt' : 'translation_en.txt');
      String arabicRaw = await rootBundle.loadString('assets/quran/madinah.txt');
      String transRaw = await rootBundle.loadString('assets/quran/$transFile');
      List<String> arabicLines = arabicRaw.split('\n');
      List<String> transLines = transRaw.split('\n');
      int startLine = (startPage - 1) * 15;
      int endLine = endPage * 15;
      for (int i = startLine; i < endLine; i++) {
        if (i >= arabicLines.length) break;
        String line = arabicLines[i].trim();
        if (line.isEmpty) continue;
        bool isNewSurah = line.contains("SURAH");
        verses.add({
          'arabic': isNewSurah ? "" : line,
          'translation': (isNewSurah || i >= transLines.length) ? "" : transLines[i].trim(),
          'isSurahHeader': isNewSurah,
          'surahName': isNewSurah ? line.replaceAll("SURAH", "").trim() : "",
          'isSujood': line.contains('۩'),
          'source': "Page $startPage - $endPage",
        });
      }
    } catch (e) { debugPrint("Error: $e"); }
    return verses;
  }

  void _openReadingMode(String salah, int start, int end) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bgBlack,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.95,
          child: Stack(
            children: [
              Positioned(left: -1000, child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _loadQuranData(start, end),
                builder: (context, snap) => snap.hasData ? _buildScreenshotTemplate(snap.data!.first) : const SizedBox()
              )),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: Colors.white)),
                        Text(salah.toUpperCase(), style: TextStyle(color: gold, fontWeight: FontWeight.bold, letterSpacing: 2)),
                        IconButton(onPressed: () => _showSettings(setModalState), icon: Icon(Icons.tune_rounded, color: gold)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _loadQuranData(start, end),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: gold));
                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 25),
                          itemCount: snapshot.data!.length,
                          itemBuilder: (context, index) {
                            final v = snapshot.data![index];
                            if (v['isSurahHeader']) return _buildSurahHeader(v['surahName']);
                            return Column(
                              children: [
                                Text(v['arabic'], textAlign: TextAlign.center, textDirection: ui.TextDirection.rtl,
                                    style: TextStyle(color: Colors.white, fontSize: _arabicFontSize, fontFamily: 'Amiri', height: 1.9)),
                                const SizedBox(height: 12),
                                Text(v['translation'], textAlign: TextAlign.center,
                                    style: TextStyle(color: gold, fontSize: _translationFontSize, fontWeight: FontWeight.w300)),
                                if (v['isSujood']) _buildSujoodTag(),
                                _buildShareButton(v),
                                const Divider(color: Colors.white10, height: 60),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                  _buildCompleteButton(salah, end),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurahHeader(String name) {
    return Column(children: [
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 30),
        decoration: BoxDecoration(border: Border.all(color: gold.withOpacity(0.5)), borderRadius: BorderRadius.circular(15)),
        child: Text(name, style: TextStyle(color: gold, fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Amiri')),
      ),
      const SizedBox(height: 40),
    ]);
  }

  Widget _buildSujoodTag() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.auto_awesome, color: gold, size: 14),
        const SizedBox(width: 5),
        Text("SUJOOD", style: TextStyle(color: gold, fontSize: 10, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildCompleteButton(String salah, int end) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: SizedBox(
        width: double.infinity, height: 60,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
          onPressed: () { Navigator.pop(context); _markAsDone(salah, end); },
          child: const Text("MARK AS COMPLETED", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
        ),
      ),
    );
  }

  void _showSettings(StateSetter setModalState) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: cardGrey,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: Text("Reader Settings", style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedLang,
                dropdownColor: cardGrey,
                style: TextStyle(color: gold),
                decoration: InputDecoration(
                  labelText: "Translation",
                  labelStyle: TextStyle(color: gold.withOpacity(0.5)),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: gold.withOpacity(0.2))),
                ),
                items: ['English', 'Urdu', 'Hindi'].map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                onChanged: (val) {
                  setState(() => _selectedLang = val!);
                  setDialogState(() {});
                  setModalState(() {});
                },
              ),
              const SizedBox(height: 25),
              _sizeSlider("Arabic Font Size", _arabicFontSize, (v) {
                setState(() => _arabicFontSize = v);
                setDialogState(() {});
                setModalState(() {});
              }),
              const SizedBox(height: 10),
              _sizeSlider("Translation Font Size", _translationFontSize, (v) {
                setState(() => _translationFontSize = v);
                setDialogState(() {});
                setModalState(() {});
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sizeSlider(String label, double val, Function(double) onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      Slider(
        value: val,
        min: 12,
        max: 50,
        activeColor: gold,
        inactiveColor: Colors.white10,
        onChanged: onChanged,
      ),
    ]);
  }

  void _showResetWarning() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: cardGrey,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        "Reset Progress?",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: const Text(
        "This will restart your journey from Day 1. This action cannot be undone.",
        style: TextStyle(color: Colors.white54),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "CANCEL",
            style: TextStyle(color: Colors.white38),
          ),
        ),
        TextButton(
  onPressed: () async {
    try {
      print("RESET CLICKED");
print("APP MODE: ${bool.fromEnvironment('dart.vm.product')}");
      // 🔥 Close the warning dialog FIRST
      Navigator.pop(context);

      await NotificationService.cancelAll();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .update({
        'quranPlan': false,
        'currentProgress': 0,
        'quranCurrentDay': 1,
        'dailyStatus': {
          'Fajr': false,
          'Dhuhr': false,
          'Asr': false,
          'Maghrib': false,
          'Isha': false,
        },
      });

      print("FIRESTORE UPDATE DONE");

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .get();

      print("NEW VALUE: ${doc['quranPlan']}");

      // ❌ NO setState here
      // StreamBuilder will rebuild automatically

    } catch (e) {
      print("RESET ERROR: $e");
    }
  },
  child: Text(
    "RESET PLAN",
    style: TextStyle(
      color: dangerRed, // 🔥 red color restored
      fontWeight: FontWeight.bold,
    ),
  ),



        ),
      ],
    ),
  );
}


  void _markAsDone(String salah, int newProgress) async {
  try {
    print("MARKING: $salah");

    // Get fresh document
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.uid)
        .get();

    Map<String, dynamic> currentStatus =
        Map<String, dynamic>.from(doc['dailyStatus'] ?? {});

    // Update the clicked salah
    currentStatus[salah] = true;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.uid)
        .update({
      'dailyStatus': currentStatus,
      'currentProgress': newProgress,
      'lastUpdated': DateTime.now().millisecondsSinceEpoch,
    });

    print("UPDATED SUCCESSFULLY");

  } catch (e) {
    print("MARK ERROR: $e");
  }
}




  Widget _buildSuccessView(int day) {
  return Scaffold(
    backgroundColor: bgBlack,
    body: Stack(
      children: [
        // Premium Background Element: Subtle Glow
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gold.withOpacity(0.05),
            ),
          ),
        ),
        
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              
              // Minimalist Success Icon
              Center(
                child: Icon(
                  Icons.done_all_rounded,
                  color: gold,
                  size: 80,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Day Heading
              Text(
                "DAY $day",
                style: TextStyle(
                  color: gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 5,
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Apple-style Bold Title
              const Text(
                "Completed",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1.5,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Quote Card with Glassmorphism effect
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Column(
                  children: [
                    Text(
                      "“Indeed, this Qur'an guides to that which is most suitable.”",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      "Al-Isra 17:9",
                      style: TextStyle(
                        color: gold.withOpacity(0.5),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              
              const Spacer(),

              // Larger, Premium Unlock Message
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: cardGrey,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: gold.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Text(
                      "NEXT MILESTONE",
                      style: TextStyle(
                        color: gold.withOpacity(0.5),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Day ${day + 1} unlocks at Fajr",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              
              // Subtle Reset Button
              TextButton(
                onPressed: _showResetWarning,
                style: TextButton.styleFrom(foregroundColor: dangerRed.withOpacity(0.6)),
                child: const Text(
                  "Reset Journey",
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                ),
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget _buildScreenshotTemplate(Map v) {
    return RepaintBoundary(
      key: _shareKey,
      child: Container(
        width: 360,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: bgBlack,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1A1A), Color(0xFF000000)],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_rounded, color: gold, size: 40),
            const SizedBox(height: 40),
            Text(v['arabic'], textAlign: TextAlign.center, textDirection: ui.TextDirection.rtl,
                style: const TextStyle(color: Colors.white, fontSize: 28, fontFamily: 'Amiri', height: 1.8)),
            const SizedBox(height: 30),
            Text(v['translation'], textAlign: TextAlign.center,
                style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.w300)),
            const SizedBox(height: 40),
            Divider(color: gold.withOpacity(0.2)),
            const SizedBox(height: 10),
            Text(v['source'], style: TextStyle(color: gold.withOpacity(0.5), fontSize: 12)),
            const SizedBox(height: 60),
            Text("TAQWA TRACKER", style: TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 4)),
            const Text("Download on PlayStore", style: TextStyle(color: Colors.white38, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildShareButton(Map v) {
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: InkWell(
        onTap: () => _shareAsImage(v),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [gold.withOpacity(0.2), Colors.transparent]),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: gold.withOpacity(0.3))
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.auto_awesome, color: gold, size: 18),
            const SizedBox(width: 12),
            const Text("Share this Ayat with your friends", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}