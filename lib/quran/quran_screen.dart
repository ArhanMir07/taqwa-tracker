import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'quran_browse_tab.dart';
import 'quran_plan_view.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  // Logic remains exactly the same
  void _activatePlan(String uid, int days) async {
    double pagesPerSalah = (604 / days) / 5;

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'quranPlan': true,
      'quranTotalDays': days,
      'pagesPerSalah': double.parse(pagesPerSalah.toStringAsFixed(1)),
      'currentProgress': 0,
     'quranCurrentDay': 1,
      'lastUpdated': DateTime.now().millisecondsSinceEpoch,
      'dailyStatus': {
        'Fajr': false,
        'Dhuhr': false,
        'Asr': false,
        'Maghrib': false,
        'Isha': false,
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    const accentColor = Color(0xFFE6C79C);

    return DefaultTabController(
      length: 2,
      initialIndex: 0, // Set to 0 to open the first tab (My Plan) directly
      child: Scaffold(
        backgroundColor: const Color(0xFF090909),
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
          title: const Text("The Noble Quran", 
            style: TextStyle(fontWeight: FontWeight.w700)),
          bottom: const TabBar(
            indicatorColor: accentColor,
            labelColor: accentColor,
            unselectedLabelColor: Colors.white54,
            tabs: [Tab(text: "My Plan"), Tab(text: "Browse")],
          ),
        ),
        body: TabBarView(
          children: [
            user == null 
              ? const Center(child: Text("Please Login", style: TextStyle(color: Colors.white)))
              : StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return const Center(child: Text("Error"));
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: accentColor));
                    
                    final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
                    bool hasPlan = data['quranPlan'] == true;

                    return hasPlan 
                        ? QuranPlanView(data: data, uid: user.uid) 
                        : _buildSetupView(user.uid);
                  },
                ),
            const QuranBrowseTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildSetupView(String uid) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        children: [
          const SizedBox(height: 30),
          const Icon(Icons.auto_stories_rounded, size: 60, color: Color(0xFFE6C79C)),
          const SizedBox(height: 20),
          const Text("KHATAM PLANNER", 
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 8),
          const Text("Select a journey that fits your schedule", 
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 13)),
          const SizedBox(height: 30),
          
          Expanded(
            child: Column(
              children: [
                _planCard(uid, "The Monthly Goal", 30, "20 pgs/day"),
                _planCard(uid, "Steady Progress", 60, "10 pgs/day"),
                _planCard(uid, "Deep Devotion", 90, "6.7 pgs/day"),
                _customPlanCard(uid),
              ],
            ),
          ),
          
          const Text("“The best of you are those who learn the Quran”", 
            style: TextStyle(color: Color(0xFFE6C79C), fontSize: 11, fontStyle: FontStyle.italic)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _planCard(String uid, String title, int days, String speed) {
    const accentColor = Color(0xFFE6C79C);
    return GestureDetector(
      onTap: () => _activatePlan(uid, days),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              height: 40, width: 40,
              decoration: BoxDecoration(color: accentColor.withOpacity(0.1), shape: BoxShape.circle),
              child: Center(child: Text("$days", style: const TextStyle(color: accentColor, fontWeight: FontWeight.bold))),
            ),
            const SizedBox(width: 15),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              Text(speed, style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ]),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, color: Colors.white12, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _customPlanCard(String uid) {
    return GestureDetector(
      onTap: () => _showCustomPicker(uid),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE6C79C).withOpacity(0.3)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit_calendar_rounded, color: Color(0xFFE6C79C), size: 18),
            SizedBox(width: 10),
            Text("SET CUSTOM DAYS", 
              style: TextStyle(color: Color(0xFFE6C79C), fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  void _showCustomPicker(String uid) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF121212),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 30, right: 30, top: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Enter Journey Duration", 
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFE6C79C), fontSize: 36, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(hintText: "7 - 120", 
                hintStyle: TextStyle(color: Colors.white10), border: InputBorder.none),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE6C79C), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                ),
                onPressed: () {
                  int? d = int.tryParse(controller.text);
                  if (d != null && d >= 7 && d <= 120) {
                    Navigator.pop(context);
                    _activatePlan(uid, d);
                  }
                },
                child: const Text("ACTIVATE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}