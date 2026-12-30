import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class DuaDetailScreen extends StatefulWidget {
  final String category;
  const DuaDetailScreen({super.key, required this.category});

  @override
  State<DuaDetailScreen> createState() => _DuaDetailScreenState();
}

class _DuaDetailScreenState extends State<DuaDetailScreen> {
  double _textScale = 1.0;

  void _increaseTextSize() {
    setState(() {
      // Cycles through 1.0 -> 1.2 -> 1.4 -> back to 1.0
      if (_textScale >= 1.4) {
        _textScale = 1.0;
      } else {
        _textScale += 0.2;
      }
    });
  }

  List<Map<String, String>> getDuas() {
    switch (widget.category) {
      case "Ramadan":
        return [
          {
            "purpose": "INTENTION FOR FASTING (SUHOOR)",
            "arabic": "وَبِصَوْمِ غَدٍ نَّوَيْتُ مِنْ شَهْرِ رَمَضَانَ",
            "translation": "I intend to keep the fast for tomorrow in the month of Ramadan.",
            "ref": "An-Nawawi, Al-Majmu'"
          },
          {
            "purpose": "UPON BREAKING FAST (IFTAR)",
            "arabic": "ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الأَجْرُ إِنْ شَاءَ اللَّهُ",
            "translation": "The thirst has gone, the veins are moistened, and reward is confirmed, if Allah wills.",
            "ref": "Abu Dawud, No. 2357"
          },
          {
            "purpose": "DURING TAHAJJUD (NIGHT PRAYER)",
            "arabic": "اللَّهُمَّ لَكَ الْحَمْدُ أَنْتَ نُورُ السَّمَواتِ وَالأَرْضِ",
            "translation": "O Allah, to You belongs all praise, You are the Light of the heavens and the earth.",
            "ref": "Sahih Bukhari, No. 1120"
          },
          {
            "purpose": "FOR THE NIGHT OF DECREE (LAYLATUL QADR)",
            "arabic": "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي",
            "translation": "O Allah, You are Forgiving and love forgiveness, so forgive me.",
            "ref": "Sunan At-Tirmidhi, No. 3513"
          }
        ];
      case "Daily":
        return [
          {
            "purpose": "UPON WAKING UP",
            "arabic": "الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ",
            "translation": "All praise be to Allah who gave us life after ascribing death to us, and to Him is the resurrection.",
            "ref": "Sahih Bukhari, No. 6312"
          },
          {
            "purpose": "BEFORE SLEEPING",
            "arabic": "بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا",
            "translation": "In Your name, O Allah, I die and I live.",
            "ref": "Sahih Bukhari, No. 6324"
          },
          {
            "purpose": "AFTER EVERY OBLIGATORY PRAYER",
            "arabic": "اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ",
            "translation": "O Allah, help me in remembering You, thanking You, and worshipping You in the best manner.",
            "ref": "Abu Dawud, No. 1522"
          }
        ];
      case "Healing":
        return [
          {
            "arabic": "أَنِّي مَسَّنِيَ الضُّرُّ وَأَنْتَ أَرْحَمُ الرَّاحِمِينَ",
            "translation": "Indeed, adversity has touched me, and You are the Most Merciful of the merciful.",
            "ref": "Surah Al-Anbiya 21:83"
          },
          {
            "arabic": "يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ",
            "translation": "O Ever-Living, O Sustainer, in Your Mercy I seek relief.",
            "ref": "Sunan At-Tirmidhi, No. 3524"
          }
        ];
      case "Anxiety":
        return [
          {
            "arabic": "حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ",
            "translation": "Allah is sufficient for us, and He is the best Disposer of affairs.",
            "ref": "Surah Ali 'Imran 3:173"
          },
          {
            "arabic": "اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ",
            "translation": "O Allah, I seek refuge in You from anxiety and sorrow.",
            "ref": "Sahih Bukhari, No. 2893"
          }
        ];
      case "Social Burnout":
        return [
          {
            "arabic": "رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي",
            "translation": "My Lord, expand for me my chest and ease for me my task.",
            "ref": "Surah Taha 20:25"
          }
        ];
      case "Hustle":
        return [
          {
            "arabic": "اللَّهُمَّ بَارِكْ لِي فِي وَقْتِي",
            "translation": "O Allah, bless me in my time and my efforts.",
            "ref": "Daily Adhkar"
          },
          {
            "arabic": "رَبِّ زِدْنِي عِلْمًا",
            "translation": "My Lord, increase me in knowledge.",
            "ref": "Surah Taha 20:114"
          }
        ];
      default:
        return [];
    }
  }

  void _shareAsMessage(Map<String, String> dua) {
    final String message = 
      "🌿 *TAQWA TRACKER: ${widget.category}* 🌿\n\n"
      "${dua.containsKey('purpose') ? "✨ *Occasion:* ${dua['purpose']}\n\n" : ""}"
      "📖 *Arabic:* ${dua['arabic']}\n\n"
      "✨ *Translation:* \"${dua['translation']}\"\n\n"
      "📍 *Source:* ${dua['ref']}\n\n"
      "Build your spiritual streak here: [App Link]";
    
    Share.share(message);
  }

  @override
  Widget build(BuildContext context) {
    final duas = getDuas();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFC9A26B)),
        title: Text(widget.category.toUpperCase(), 
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 2)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        itemCount: duas.length,
        itemBuilder: (context, index) {
          final dua = duas[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: const Color(0xFF161616),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Column(
              children: [
                if (dua.containsKey('purpose')) ...[
                  Text(
                    dua['purpose']!,
                    style: const TextStyle(
                      color: Color(0xFFC9A26B),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Divider(color: Colors.white.withOpacity(0.05), thickness: 1),
                  const SizedBox(height: 15),
                ],
                Text(dua['arabic']!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white, 
                        fontSize: 24 * _textScale, 
                        height: 1.8, 
                        fontFamily: 'Amiri')),
                const SizedBox(height: 20),
                Text(dua['translation']!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white70, 
                        fontSize: 15 * _textScale, 
                        fontStyle: FontStyle.italic)),
                const SizedBox(height: 12),
                Text(dua['ref']!, style: const TextStyle(color: Color(0xFFC9A26B), fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: () => _shareAsMessage(dua),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC9A26B),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.share_rounded, size: 18, color: Colors.black),
                        SizedBox(width: 10),
                        Text("SHARE WITH FRIENDS", 
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: _increaseTextSize,
        backgroundColor: const Color(0xFF161616),
        foregroundColor: const Color(0xFFC9A26B),
        shape: CircleBorder(side: BorderSide(color: Colors.white.withOpacity(0.1))),
        child: const Icon(Icons.format_size_rounded),
      ),
    );
  }
}