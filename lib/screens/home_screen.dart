import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:adhan/adhan.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onNavigateToQuran;

  const HomeScreen({
    super.key,
    required this.onNavigateToQuran,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  final ScreenshotController screenshotController = ScreenshotController();

  Map<String, String> _calculatedPrayerTimes = {};
  bool _isLoadingTimes = true; // Added loading state

  final List<Map<String, String>> _verses = [
    {"arabic": "فَاذْكُرُونِي أَذْكُرْكُمْ", "english": "“So remember Me; I will remember you.”", "source": "Surah Al-Baqarah 2:152"},
    {"arabic": "إِنَّ مَعَ الْعُسْرِ يُسْرًا", "english": "“Indeed, with hardship [will be] ease.”", "source": "Surah Ash-Sharh 94:6"},
    {"arabic": "لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا", "english": "“Allah does not charge a soul except [with that within] its capacity.”", "source": "Surah Al-Baqarah 2:286"},
    {"arabic": "ادْعُونِي أَسْتَجِبْ لَكُمْ", "english": "“Call upon Me; I will respond to you.”", "source": "Surah Ghafir 40:60"},
    {"arabic": "إِنَّ اللَّهَ مَعَ الصَّابِرِينَ", "english": "“Indeed, Allah is with the patient.”", "source": "Surah Al-Baqarah 2:153"},
    {"arabic": "وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهو حَسْبُهُ", "english": "“And whoever relies upon Allah - then He is sufficient for him.”", "source": "Surah At-Talaq 65:3"},
    {"arabic": "أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ", "english": "“Unquestionably, by the remembrance of Allah hearts are assured.”", "source": "Surah Ar-Ra'd 13:28"},
    {"arabic": "وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ", "english": "“And He is with you wherever you are.”", "source": "Surah Al-Hadid 57:4"},
    {"arabic": "لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ", "english": "“If you are grateful, I will surely increase you [in favor].”", "source": "Surah Ibrahim 14:7"},
    {"arabic": "إِنَّ رَبِّي قَرِيبٌ مُّجِيبٌ", "english": "“Indeed, my Lord is near and responsive.”", "source": "Surah Hud 11:61"},
    {"arabic": "وَقُل رَّبِّ زِدْنِي عِلْمًا", "english": "“And say, 'My Lord, increase me in knowledge.'”", "source": "Surah Taha 20:114"},
    {"arabic": "وَاسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ", "english": "“And seek help through patience and prayer.”", "source": "Surah Al-Baqarah 2:45"},
    {"arabic": "إِنَّ اللَّهَ يُحِبُّ الْمُتَوَكِّلِينَ", "english": "“Indeed, Allah loves those who rely [upon Him].”", "source": "Surah Ali 'Imran 3:159"},
    {"arabic": "قُلْ عَسَىٰ أَن يَكُونَ قَرِيبًا", "english": "“Say, 'Perhaps it will be soon.'”", "source": "Surah Al-Isra 17:51"},
    {"arabic": "وَرَحْمَتِي وَسِعَتْ كُلَّ شَيْءٍ", "english": "“But My mercy encompasses all things.”", "source": "Surah Al-A'raf 7:156"},
    {"arabic": "نَبِّئْ عِبَادِي أَنِّي أَنَا الْغَفُورُ الرَّحِيمُ", "english": "“Inform My servants that it is I who am the Forgiving, the Merciful.”", "source": "Surah Al-Hijr 15:49"},
    {"arabic": "فَاصْبِرْ صَبْرًا جَمِيلًا", "english": "“So be patient with gracious patience.”", "source": "Surah Al-Ma'arij 70:5"},
    {"arabic": "وَاللَّهُ يَعْلَمُ وَأَنتُمْ لَا تَعْلَمُونَ", "english": "“And Allah knows, while you know not.”", "source": "Surah Al-Baqarah 2:216"},
    {"arabic": "إِنَّ اللَّهَ لَا يُخْلِفُ الْمِيعَادَ", "english": "“Indeed, Allah does not fail in His promise.”", "source": "Surah Ali 'Imran 3:9"},
    {"arabic": "وَأَحْسِنُوا ۛ إِنَّ اللَّهَ يُحِبُّ الْمُحْسِنِينَ", "english": "“And do good; indeed, Allah loves the doers of good.”", "source": "Surah Al-Baqarah 2:195"},
    {"arabic": "لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ", "english": "“Do not despair of the mercy of Allah.”", "source": "Surah Az-Zumar 39:53"},
    {"arabic": "وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا", "english": "“And whoever fears Allah - He will make for him a way out.”", "source": "Surah At-Talaq 65:2"},
    {"arabic": "إِنَّ رَبِّي لَسَمِيعُ الدُّعَاءِ", "english": "“Indeed, my Lord is the Hearer of supplication.”", "source": "Surah Ibrahim 14:39"},
    {"arabic": "وَاصْبِرْ لِحُكْمِ رَبِّكَ فَإِنَّكَ بِأَعْيُنِنَا", "english": "“So be patient for the decision of your Lord, for indeed, you are in Our eyes.”", "source": "Surah At-Tur 52:48"},
    {"arabic": "إِنَّ اللَّهَ يُحِبُّ التَّوَّابِينَ", "english": "“Indeed, Allah loves those who are constantly repentant.”", "source": "Surah Al-Baqarah 2:222"},
    {"arabic": "يَهْدِي اللَّهُ لِنُورِهِ مَن يَشَاءُ", "english": "“Allah guides to His light whom He wills.”", "source": "Surah An-Nur 24:35"},
    {"arabic": "وَتَوَكَّلْ عَلَى الْحَيِّ الَّذِي لَا يَمُوتُ", "english": "“And rely upon the Ever-Living who does not die.”", "source": "Surah Al-Furqan 25:58"},
    {"arabic": "وَمَا تَوْفِيقِي إِلَّا بِاللَّهِ", "english": "“And my success is not but through Allah.”", "source": "Surah Hud 11:88"},
    {"arabic": "وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ", "english": "“And He is over all things competent.”", "source": "Surah Al-Ma'idah 5:120"},
    {"arabic": "فَإِنَّ مَعَ الْعُسْرِ يُسْرًا", "english": "“For indeed, with hardship [will be] ease.”", "source": "Surah Ash-Sharh 94:5"},
    {"arabic": "قُلِ اللَّهُ يُنَجِّيكُم مِّنْهَا وَمِن كُلِّ كَرْبٍ", "english": "“Say, 'It is Allah who sustains you from it and from every distress.'”", "source": "Surah Al-An'am 6:64"},
    {"arabic": "وَاللَّهُ غَالِبٌ عَلَىٰ أَمْرِهِ", "english": "“And Allah is predominant over His affair.”", "source": "Surah Yusuf 12:21"},
    {"arabic": "إِنَّ أَكْرَمَكُمْ عِندَ اللَّهِ أَتْقَاكُمْ", "english": "“Indeed, the most noble of you in the sight of Allah is the most righteous of you.”", "source": "Surah Al-Hujurat 49:13"},
    {"arabic": "رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً", "english": "“Our Lord, give us in this world [that which is] good.”", "source": "Surah Al-Baqarah 2:201"},
    {"arabic": "وَمَا كَانَ رَبُّكَ نَسِيًّا", "english": "“And never is your Lord forgetful.”", "source": "Surah Maryam 19:64"},
    {"arabic": "وَاصْبِرْ وَمَا صَبْرُكَ إِلَّا بِاللَّهِ", "english": "“And be patient, and your patience is not but through Allah.”", "source": "Surah An-Nahl 16:127"},
    {"arabic": "إِنَّ الْحَسَنَاتِ يُذْهِبْنَ السَّيِّئَاتِ", "english": "“Indeed, good deeds do away with misdeeds.”", "source": "Surah Hud 11:114"},
    {"arabic": "وَاعْتَصِمُوا بِحَبْلِ اللَّهِ جَمِيعًا", "english": "“And hold firmly to the rope of Allah all together.”", "source": "Surah Ali 'Imran 3:103"},
    {"arabic": "سَيَجْعَلُ اللَّهُ بَعْدَ عُسْرٍ يُسْرًا", "english": "“Allah will bring about, after hardship, ease.”", "source": "Surah At-Talaq 65:7"},
    {"arabic": "وَهُوَ الْغَفُورُ الْوَدُودُ", "english": "“And He is the Forgiving, the Affectionate.”", "source": "Surah Al-Buruj 85:14"},
    {"arabic": "فَسْتَبِقُوا الْخَيْرَاتِ", "english": "“So race to [all that is] good.”", "source": "Surah Al-Baqarah 2:148"},
    {"arabic": "وَقُل رَّبِّ اغْفِرْ وَارْحَمْ", "english": "“And say, 'My Lord, forgive and have mercy.'”", "source": "Surah Al-Mu'minun 23:118"},
    {"arabic": "إِنَّ اللَّهَ بَصِيرٌ بِالْعِبَادِ", "english": "“Indeed, Allah is Seeing of [His] servants.”", "source": "Surah Ghafir 40:44"},
    {"arabic": "فَإِنِّي قَرِيبٌ ۖ أُجِيبُ دَعْوَةَ الدَّاعِ", "english": "“Indeed I am near. I respond to the invocation of the supplicant.”", "source": "Surah Al-Baqarah 2:186"},
    {"arabic": "وَاللَّهُ يَهْدِي مَن يَشَاءُ", "english": "“And Allah guides whom He wills.”", "source": "Surah Al-Baqarah 2:213"},
    {"arabic": "إِنَّ اللَّهَ عَزِيزٌ ذُو انتِقَامٍ", "english": "“Indeed, Allah is Exalted in Might and Owner of Retribution.”", "source": "Surah Ibrahim 14:47"},
    {"arabic": "كُلُّ نَفْسٍ ذَائِقَةُ الْمَوْتِ", "english": "“Every soul will taste death.”", "source": "Surah Ali 'Imran 3:185"},
    {"arabic": "وَاللَّهُ مَعَ الصَّابِرِينَ", "english": "“And Allah is with the patient.”", "source": "Surah Al-Anfal 8:66"},
    {"arabic": "فَأَيْنَمَا تُوَلُّوا فَثَمَّ وَجْهُ اللَّهِ", "english": "“So wherever you [might] turn, there is the Face of Allah.”", "source": "Surah Al-Baqarah 2:115"},
    {"arabic": "وَاللَّهُ يُحِبُّ الصَّابِرِينَ", "english": "“And Allah loves the patient.”", "source": "Surah Ali 'Imran 3:146"},
    {"arabic": "إِنَّ اللَّهَ بِمَا تَعْمَلُونَ بَصِيرٌ", "english": "“Indeed, Allah is Seeing of what you do.”", "source": "Surah Al-Baqarah 2:110"},
    {"arabic": "لَا تَحْزَنْ إِنَّ اللَّهَ مَعَنَا", "english": "“Do not grieve; indeed Allah is with us.”", "source": "Surah At-Tawbah 9:40"},
    {"arabic": "وَاللَّهُ خَيْرُ الرَّازِقِينَ", "english": "“And Allah is the best of providers.”", "source": "Surah Al-Jumu'ah 62:11"},
    {"arabic": "فَصَبْرٌ جَمِيلٌ ۖ وَاللَّهُ الْمُسْتَعَانُ", "english": "“So patience is most fitting. And Allah is the one sought for help.”", "source": "Surah Yusuf 12:18"},
    {"arabic": "إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا", "english": "“Indeed, Allah forgives all sins.”", "source": "Surah Az-Zumar 39:53"},
    {"arabic": "وَاللَّهُ يَدْعُو إِلَىٰ دَارِ السَّلَامِ", "english": "“And Allah invites to the Home of Peace.”", "source": "Surah Yunus 10:25"},
    {"arabic": "فَبَشِّرِ الصَّابِرِينَ", "english": "“So give good tidings to the patient.”", "source": "Surah Al-Baqarah 2:155"},
    {"arabic": "إِنَّ رَبِّي لَطِيفٌ لِّمَا يَشَاءُ", "english": "“Indeed, my Lord is Subtle in what He wills.”", "source": "Surah Yusuf 12:100"},
    {"arabic": "وَتَزَوَّدُوا فَإِنَّ خَيْرَ الزَّادِ التَّقْوَىٰ", "english": "“And take provisions, but indeed, the best provision is righteousness.”", "source": "Surah Al-Baqarah 2:197"},
    {"arabic": "وَهُوَ اللَّطِيفُ الْخَبِيرُ", "english": "“And He is the Subtle, the Acquainted.”", "source": "Surah Al-An'am 6:103"},
    {"arabic": "رَبِّ اشْرَحْ لِي صَدْرِي", "english": "“My Lord, expand for me my breast [with assurance].”", "source": "Surah Taha 20:25"},
    {"arabic": "وَيَسِّرْ لِي أَمْرِي", "english": "“And ease for me my task.”", "source": "Surah Taha 20:26"},
    {"arabic": "إِنَّ اللَّهَ كَانَ عَلَيْكُمْ رَقِيبًا", "english": "“Indeed Allah is ever, over you, an Observer.”", "source": "Surah An-Nisa 4:1"},
    {"arabic": "فَاصْبِرْ إِنَّ وَعْدَ اللَّهِ حَقٌّ", "english": "“So be patient. Indeed, the promise of Allah is truth.”", "source": "Surah Ar-Rum 30:60"},
    {"arabic": "وَاللَّهُ لَا يُحِبُّ الظَّالِمِينَ", "english": "“And Allah does not love the wrongdoers.”", "source": "Surah Ali 'Imran 3:57"},
    {"arabic": "وَمَا اللَّهُ بِغَافِلٍ عَمَّا تَعْمَلُونَ", "english": "“And Allah is not unaware of what you do.”", "source": "Surah Al-Baqarah 2:74"},
    {"arabic": "يَا أَيُّهَا الَّذِينَ آمَنُوا اتَّقُوا اللَّهَ", "english": "“O you who have believed, fear Allah.”", "source": "Surah Al-Hashr 59:18"},
    {"arabic": "وَاللَّهُ ذُو فَضْلٍ عَظِيمٍ", "english": "“And Allah is the possessor of great bounty.”", "source": "Surah Al-Baqarah 2:105"},
    {"arabic": "إِنَّ اللَّهَ يُحِبُّ الْمُقْسِطِينَ", "english": "“Indeed, Allah loves those who act justly.”", "source": "Surah Al-Ma'idah 5:42"},
    {"arabic": "فَاذْكُرُوا اللَّهَ ذِكْرًا كَثِيرًا", "english": "“So remember Allah with much remembrance.”", "source": "Surah Al-Ahzab 33:41"},
    {"arabic": "وَاللَّهُ يَرزُقُ مَن يَشَاءُ بِغَيْرِ حِسَابٍ", "english": "“And Allah provides for whom He wills without account.”", "source": "Surah Al-Baqarah 2:212"},
    {"arabic": "إِنَّ اللَّهَ هُوَ الرَّزَّاقُ", "english": "“Indeed, it is Allah who is the Continual Provider.”", "source": "Surah Adh-Dhariyat 51:58"},
    {"arabic": "حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ", "english": "“Sufficient for me is Allah; there is no deity except Him.”", "source": "Surah At-Tawbah 9:129"},
    {"arabic": "عَلَيْهِ تَوَكَّلْتُ وَإِلَيْهِ أُنِيبُ", "english": "“Upon Him I have relied, and to Him I return.”", "source": "Surah Hud 11:88"},
    {"arabic": "وَمَا الْحَيَاةُ الدُّنْيَا إِلَّا مَتَاعُ الْغُرُورِ", "english": "“And what is the life of this world except the enjoyment of delusion.”", "source": "Surah Al-Hadid 57:20"},
    {"arabic": "وَقُلِ الْحَقُّ مِن رَّبِّكُمْ", "english": "“And say, 'The truth is from your Lord.'”", "source": "Surah Al-Kahf 18:29"},
    {"arabic": "وَأَقِيمُوا الصَّلَاةَ وَآتُوا الزَّكَاةَ", "english": "“And establish prayer and give zakah.”", "source": "Surah Al-Baqarah 2:43"},
    {"arabic": "وَمَا عِندَ اللَّهِ خَيْرٌ وَأَبْقَىٰ", "english": "“And what is with Allah is better and more lasting.”", "source": "Surah Ash-Shura 42:36"},
    {"arabic": "إِنَّ اللَّهَ سَمِيعٌ عَلِيمٌ", "english": "“Indeed, Allah is Hearing and Knowing.”", "source": "Surah Al-Baqarah 2:181"},
    {"arabic": "يَا بُنَيَّ أَقِمِ الصَّلَاةَ", "english": "“O my son, establish prayer.”", "source": "Surah Luqman 31:17"},
    {"arabic": "وَأْمُرْ بِالْمَعْرُوفِ وَانْهَ عَنِ الْمُنكَرِ", "english": "“And enjoin what is right and forbid what is wrong.”", "source": "Surah Luqman 31:17"},
    {"arabic": "وَاصْبِرْ عَلَىٰ مَا أَصَابَكَ", "english": "“And be patient over what befalls you.”", "source": "Surah Luqman 31:17"},
    {"arabic": "إِنَّ ذَٰلِكَ مِنْ عَزْمِ الْأُمُورِ", "english": "“Indeed, that is of the matters [requiring] determination.”", "source": "Surah Luqman 31:17"},
    {"arabic": "لَا تَمْشِ فِي الْأَرْضِ مَرَحًا", "english": "“And do not walk upon the earth exultantly.”", "source": "Surah Al-Isra 17:37"},
    {"arabic": "إِنَّ اللَّهَ لَا يُحِبُّ مَن كَانَ مُخْتَالًا فَخُورًا", "english": "“Indeed, Allah does not love one who is self-deluded and boastful.”", "source": "Surah An-Nisa 4:36"},
    {"arabic": "وَقُولُوا لِلنَّاسِ حُسْنًا", "english": "“And speak to people good [words].”", "source": "Surah Al-Baqarah 2:83"},
    {"arabic": "إِنَّ اللَّهَ يَأْمُرُ بِالْعَدْلِ وَالْإِحْسَانِ", "english": "“Indeed, Allah orders justice and good conduct.”", "source": "Surah An-Nahl 16:90"},
    {"arabic": "وَأَوْفُوا بِالْعَهْدِ", "english": "“And fulfill [every] commitment.”", "source": "Surah Al-Isra 17:34"},
    {"arabic": "إِنَّ الْعَهْدَ كَانَ مَسْئُولًا", "english": "“Indeed, the commitment is ever [that about which one is] questioned.”", "source": "Surah Al-Isra 17:34"},
    {"arabic": "وَأَوْفُوا الْكَيْلَ إِذَا كِلْتُمْ", "english": "“And give full measure when you measure.”", "source": "Surah Al-Isra 17:35"},
    {"arabic": "وَزِنُوا بِالْقِسْطَاسِ الْمُسْتَقِيمِ", "english": "“And weigh with an even balance.”", "source": "Surah Al-Isra 17:35"},
    {"arabic": "لَا تَقْفُ مَا لَيْسَ لَكَ بِهِ عِلْمٌ", "english": "“Do not pursue that of which you have no knowledge.”", "source": "Surah Al-Isra 17:36"},
    {"arabic": "إِنَّ السَّمْعَ وَالْبَصَرَ وَالْفُؤَادَ كُلُّ أُولَٰئِكَ كَانَ عَنْهُ مَسْئُولًا", "english": "“The hearing, the sight and the heart - about all those [one] will be questioned.”", "source": "Surah Al-Isra 17:36"},
    {"arabic": "وَاللَّهُ يَقُولُ الْحَقَّ", "english": "“And Allah says the truth.”", "source": "Surah Al-Ahzab 33:4"},
    {"arabic": "وَهُوَ يَهْدِي السَّبِيلَ", "english": "“And He guides to the [right] way.”", "source": "Surah Al-Ahzab 33:4"},
    {"arabic": "إِنَّ اللَّهَ لَا يَظْلِمُ مِثْقَالَ ذَرَّةٍ", "english": "“Indeed, Allah does not do injustice, [even] as much as an atom's weight.”", "source": "Surah An-Nisa 4:40"},
    {"arabic": "إِنَّ اللَّهَ كَانَ تَوَّابًا رَّحِيمًا", "english": "“Indeed, Allah is ever Accepting of repentance and Merciful.”", "source": "Surah An-Nisa 4:16"},
    {"arabic": "وَمَا أَرْسَلْنَاكَ إِلَّا رَحْمَةً لِّلْعَالَمِينَ", "english": "“And We have not sent you, [O Muhammad], except as a mercy to the worlds.”", "source": "Surah Al-Anbiya 21:107"},
    {"arabic": "الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ", "english": "“Praise be to Allah, Lord of the worlds.”", "source": "Surah Al-Fatiha 1:2"},
  ];

  @override
  void initState() {
    super.initState();
    _initializePrayerTimes();
  }

  Map<String, String> get _dailyVerse {
    final int daysSinceEpoch = DateTime.now().difference(DateTime(2024, 1, 1)).inDays;
    return _verses[daysSinceEpoch % _verses.length];
  }

  Future<void> _initializePrayerTimes() async {
  try {
    setState(() => _isLoadingTimes = true);

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position? position = await Geolocator.getLastKnownPosition();

    position ??= await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low,
    );

    final myCoordinates =
        Coordinates(position.latitude, position.longitude);

    final params = CalculationMethod.muslim_world_league.getParameters();
    params.madhab = Madhab.hanafi;

    final prayerTimes = PrayerTimes.today(myCoordinates, params);

    if (mounted) {
      setState(() {
        _calculatedPrayerTimes = {
          "Fajr": DateFormat.jm().format(prayerTimes.fajr),
          "Dhuhr": DateFormat.jm().format(prayerTimes.dhuhr),
          "Asr": DateFormat.jm().format(prayerTimes.asr),
          "Maghrib": DateFormat.jm().format(prayerTimes.maghrib),
          "Isha": DateFormat.jm().format(prayerTimes.isha),
        };
        _isLoadingTimes = false;
      });
    }
  } catch (e) {
    debugPrint("Error calculating prayer times: $e");
    if (mounted) setState(() => _isLoadingTimes = false);
  }
}


  bool _isPrayerTimeActive(String prayerName) {
    if (_calculatedPrayerTimes.isEmpty) return false;
    try {
      final now = DateTime.now();
      final format = DateFormat.jm();
      DateTime prayerTime = format.parse(_calculatedPrayerTimes[prayerName]!);
      DateTime prayerDateTime = DateTime(now.year, now.month, now.day, prayerTime.hour, prayerTime.minute);

      return now.isAfter(prayerDateTime);
    } catch (e) {
      return false;
    }
  }

  void _showPremiumToast(String message) {
    OverlayState? overlayState = Overlay.of(context);
    OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 60,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            builder: (context, double value, child) {
              return Transform.scale(
                scale: value,
                child: Opacity(
                  opacity: value.clamp(0.0, 1.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E).withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.info_outline_rounded, color: Color(0xFFC9A26B), size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            message,
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    overlayState.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 3), () => overlayEntry.remove());
  }

  void _showCompletionSheet(String prayerName, bool hasStartedQuran) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline, color: Color(0xFFC9A26B), size: 60),
            const SizedBox(height: 16),
            Text(
              hasStartedQuran ? "Alhamdulillah!" : "Mabrook!",
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              hasStartedQuran
                  ? "You've prayed $prayerName. Now finish your daily goal in the Quran tab!"
                  : "Great job on your $prayerName prayer. May Allah accept it!",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            if (hasStartedQuran) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onNavigateToQuran();
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC9A26B)),
                child: const Text("GO TO QURAN", style: TextStyle(color: Colors.black)),
              )
            ]
          ],
        ),
      ),
    );
  }

  String _getQuranQuote(double percent) {
    if (percent >= 1.0) return "Mabrook! You have completed the Quran.";
    if (percent >= 0.5) return "Halfway through! Your dedication is inspiring.";
    if (percent > 0) return "The journey of a thousand miles begins with a single verse.";
    return "“The best among you are those who learn the Quran and teach it.”";
  }

  Future<void> _shareVerse() async {
    HapticFeedback.mediumImpact();
    final currentVerse = _dailyVerse;
    
    final image = await screenshotController.captureFromWidget(
      Container(
        width: 400, height: 400,
        decoration: const BoxDecoration(
          color: Colors.black,
          image: DecorationImage(
            image: NetworkImage('https://images.unsplash.com/photo-1504194103304-47b99fb91551?q=80&w=1000&auto=format&fit=crop'),
            opacity: 0.3, fit: BoxFit.cover,
          ),
        ),
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("TAQWA TRACKER", style: TextStyle(color: Color(0xFFC9A26B), fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 5)),
            const Spacer(),
            Text(currentVerse['arabic']!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Text(currentVerse['english']!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 16, fontStyle: FontStyle.italic)),
            const SizedBox(height: 8),
            Text(currentVerse['source']!, style: const TextStyle(color: Color(0xFFC9A26B), fontSize: 11)),
            const Spacer(),
            const Divider(color: Colors.white10),
            const Text("Track your soul. Download Taqwa Tracker.", style: TextStyle(color: Colors.white38, fontSize: 12, letterSpacing: 1)),
          ],
        ),
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final imagePath = await File('${directory.path}/verse_${DateTime.now().millisecondsSinceEpoch}.png').create();
    await imagePath.writeAsBytes(image);

    await Share.shareXFiles([XFile(imagePath.path)], text: 'Beautiful reminder from Taqwa Tracker.');
  }

  Future<void> _shareQuranProgress(int pages, double percent) async {
    HapticFeedback.heavyImpact();
    final image = await screenshotController.captureFromWidget(
      Container(
        width: 400, height: 550,
        decoration: const BoxDecoration(
          color: Color(0xFF0F0F0F),
          image: DecorationImage(
            image: NetworkImage('https://images.unsplash.com/photo-1594494024332-9017637840ec?q=80&w=1000&auto=format&fit=crop'),
            opacity: 0.15, fit: BoxFit.cover,
          ),
        ),
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            const Text("MY QURAN JOURNEY", style: TextStyle(color: Color(0xFFC9A26B), fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 4)),
            const Spacer(),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(height: 180, width: 180, child: CircularProgressIndicator(value: percent, strokeWidth: 12, color: const Color(0xFFC9A26B), backgroundColor: Colors.white12)),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("${(percent * 100).toInt()}%", style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold)),
                    const Text("COMPLETED", style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text("$pages / 604 PAGES", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(_getQuranQuote(percent), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 14, fontStyle: FontStyle.italic)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(border: Border.all(color: const Color(0xFFC9A26B), width: 0.5), borderRadius: BorderRadius.circular(10)),
              child: const Text("Join me on Taqwa Tracker", style: TextStyle(color: Color(0xFFC9A26B), fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final imagePath = await File('${directory.path}/progress_${DateTime.now().millisecondsSinceEpoch}.png').create();
    await imagePath.writeAsBytes(image);
    await Share.shareXFiles([XFile(imagePath.path)], text: 'My Quran progress on Taqwa Tracker! $pages pages done. Join me!');
  }

  @override
  Widget build(BuildContext context) {
    final currentVerse = _dailyVerse;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
          builder: (context, userSnap) {
            if (!userSnap.hasData || userSnap.data?.data() == null) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFFC9A26B)));
            }

            final userData = userSnap.data!.data() as Map<String, dynamic>;
            final int completedPages = (userData['currentProgress'] as num? ?? 0).toInt();
            final int pagesPerSalah = (userData['pagesPerSalah'] as num? ?? 4).toInt();

            return StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('daily_logs').doc(DateFormat('yyyy-MM-dd').format(DateTime.now())).snapshots(),
                builder: (context, logSnap) {
                  final logData = logSnap.data?.data() as Map<String, dynamic>? ?? {};
                  final Map<String, dynamic> prayersProgress = logData['prayers'] ?? {};

                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          _buildVerseCard(currentVerse),
                          const SizedBox(height: 20),
                          _buildPremiumQuranCard(completedPages),
                          const SizedBox(height: 30),
                          const Text("DAILY SALAH", style: TextStyle(color: Colors.white38, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 10)),
                          const SizedBox(height: 12),
                          _buildPrayerList(prayersProgress, pagesPerSalah, completedPages > 0),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  );
                });
          },
        ),
      ),
    );
  }
   

  Widget _buildVerseCard(Map<String, String> verse) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          const Text("VERSE OF THE DAY", style: TextStyle(color: Color(0xFFC9A26B), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 3)),
          const SizedBox(height: 16),
          Text(verse['arabic']!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.3)),
          const SizedBox(height: 10),
          Text(verse['english']!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13, fontStyle: FontStyle.italic, height: 1.3)),
          const SizedBox(height: 6),
          Text(verse['source']!, style: const TextStyle(color: Color(0xFFC9A26B), fontSize: 10, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _shareVerse,
            child: Container(
              height: 45,
              width: 220,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
              child: const Center(
                child: Text("Share this verse with friends", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumQuranCard(int pages) {
    double percent = (pages / 604.0).clamp(0.0, 1.0);
    bool hasStarted = pages > 0;

    return InkWell(
      onTap: widget.onNavigateToQuran,
      borderRadius: BorderRadius.circular(32),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1C1C1E), Color(0xFF0F0F0F)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFFC9A26B).withOpacity(0.2), width: 1),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(height: 65, width: 65, child: CircularProgressIndicator(value: percent, color: const Color(0xFFC9A26B), backgroundColor: Colors.white.withOpacity(0.05), strokeWidth: 6)),
                    Text("${(percent * 100).toInt()}%", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("QURAN JOURNEY", style: TextStyle(color: Color(0xFFC9A26B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(hasStarted ? "$pages / 604 pages" : "Start Your Journey", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38, size: 14),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(_getQuranQuote(percent), style: const TextStyle(color: Colors.white38, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),


            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => _shareQuranProgress(pages, percent),
              child: Container(
                height: 45,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: const Center(
                  child: Text("Share Progress To Motivate Others", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerList(Map<String, dynamic> progress, int pagesToAdd, bool hasStartedQuran) {
    final prayers = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"];

    return Column(
      children: prayers.map((p) {
        bool isDone = progress[p] ?? false; // This is the real "checked" status
        bool isActive = _isPrayerTimeActive(p);
        String timeText = _isLoadingTimes ? "Loading..." : (_calculatedPrayerTimes[p] ?? "--:--");

        return GestureDetector(
          onTap: () {
            if (_isLoadingTimes) return; // Prevent tap while loading
            if (!isActive) {
              _showPremiumToast("It is not $p time yet ($timeText)");
              return;
            }
            HapticFeedback.lightImpact();
            _updatePrayer(p, isDone, progress, pagesToAdd, hasStartedQuran);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: isDone ? const Color(0xFFC9A26B).withOpacity(0.12) : const Color(0xFF1C1C1E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: (isDone || isActive) ? const Color(0xFFC9A26B).withOpacity(0.4) : Colors.white.withOpacity(0.04)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p, style: TextStyle(color: (isDone || isActive) ? Colors.white : Colors.white24, fontSize: 15, fontWeight: isDone ? FontWeight.w800 : FontWeight.w500)),
                    Text(timeText, style: const TextStyle(color: Colors.white38, fontSize: 10)),
                  ],
                ),
                Icon(
                  // FIX: The icon only shows 'check' if isDone is true in Firestore
                  !isActive ? Icons.lock_outline : isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: isDone ? const Color(0xFFC9A26B) : (isActive ? const Color(0xFFC9A26B).withOpacity(0.5) : Colors.white12),
                  size: 22,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _updatePrayer(
    String prayerName,
    bool currentStatus,
    Map<String, dynamic> fullMap,
    int pagesToAdd,
    bool hasStartedQuran) async {

  final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
  bool newStatus = !currentStatus;

  Map<String, dynamic> updatedPrayers = Map.from(fullMap);
  updatedPrayers[prayerName] = newStatus;

  WriteBatch batch = FirebaseFirestore.instance.batch();
  DocumentReference userRef =
      FirebaseFirestore.instance.collection('users').doc(uid);
  DocumentReference logRef =
      userRef.collection('daily_logs').doc(todayStr);

  // ✅ Only update prayer status
  batch.set(logRef, {'prayers': updatedPrayers},
      SetOptions(merge: true));

  await batch.commit();

  // ✅ Show completion sheet
  if (newStatus == true) {
    _showCompletionSheet(prayerName, hasStartedQuran);
  }
}

}