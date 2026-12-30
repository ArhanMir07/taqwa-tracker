import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

// --- Variables preserved outside the class ---
int count = 0;
int stage = 0;
int customTarget = 0;

class TasbeehScreen extends StatefulWidget {
  const TasbeehScreen({super.key});

  @override
  State<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends State<TasbeehScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _pressAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<String> arabicDhikr = [
    "سُبْحَانَ ٱللَّٰهِ",
    "ٱلْحَمْدُ لِلَّٰهِ",
    "ٱللَّٰهُ أَكْبَرُ",
  ];

  final List<String> englishDhikr = [
    "Glory be to Allah",
    "Praise be to Allah",
    "Allah is Greatest",
  ];

  List<int> defaultTargets = [33, 33, 34];

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );

    _pressAnimation = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  int get currentTarget {
    return customTarget > 0 ? customTarget : defaultTargets[stage];
  }

  void increment() {
    HapticFeedback.lightImpact();
    setState(() {
      count++;
      if (count >= currentTarget) {
        HapticFeedback.heavyImpact();
        _audioPlayer.play(AssetSource('sounds/success.mp3'));
        count = 0;
        stage = (stage + 1) % 3;
      }
    });
  }

  void resetCount() {
    HapticFeedback.vibrate();
    setState(() {
      count = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    double progress = count / currentTarget;

    return Scaffold(
      backgroundColor: Colors.black, // Pure Black like Quran tab
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "TASBEEH",
          style: TextStyle(
            letterSpacing: 4,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFFC9A26B), // Quran Gold
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white38),
            onPressed: resetCount,
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: Colors.white38),
            onPressed: openCustomSheet,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Progress Indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 4,
                width: stage == index ? 24 : 8,
                decoration: BoxDecoration(
                  color: stage == index ? const Color(0xFFC9A26B) : Colors.white10,
                  borderRadius: BorderRadius.circular(2),
                ),
              )),
            ),
            const Spacer(),
            // Dhikr Text
            Text(
              arabicDhikr[stage],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              englishDhikr[stage].toUpperCase(),
              style: const TextStyle(
                fontSize: 13,
                letterSpacing: 1.5,
                color: Color(0xFFC9A26B),
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            // Counter Progress Circle
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 220,
                  height: 220,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 4,
                    backgroundColor: Colors.white.withOpacity(0.05),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFC9A26B)),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "$count",
                      style: const TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.w200,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "OF $currentTarget",
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 3,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            // Fingerprint Tap Button
            GestureDetector(
              onTapDown: (_) => _pressController.forward(),
              onTapUp: (_) => _pressController.reverse(),
              onTapCancel: () => _pressController.reverse(),
              onTap: increment,
              child: ScaleTransition(
                scale: _pressAnimation,
                child: Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1A1A1A), // Subtle Card Black
                    border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.fingerprint,
                    color: Color(0xFFC9A26B),
                    size: 45,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "TAP TO COUNT",
              style: TextStyle(
                color: Colors.white24,
                fontSize: 10,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void openCustomSheet() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF121212),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "SET TARGET",
                style: TextStyle(color: Color(0xFFC9A26B), letterSpacing: 2, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 32),
                decoration: const InputDecoration(
                  hintText: "33",
                  hintStyle: TextStyle(color: Colors.white24),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFC9A26B))),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFC9A26B), width: 2)),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          customTarget = 0;
                          count = 0;
                          stage = 0;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text("RESET DEFAULT", style: TextStyle(color: Colors.white38)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC9A26B),
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        final val = int.tryParse(controller.text) ?? 33;
                        setState(() {
                          customTarget = val;
                          count = 0;
                          stage = 0;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text("APPLY", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
