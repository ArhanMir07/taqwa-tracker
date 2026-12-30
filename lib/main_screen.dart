import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:taqwa_tracker/quran/quran_screen.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart'; // Added this import
import 'tasbeeh_screen.dart';
import 'screens/dua_screen.dart';
import 'help_support_screen.dart';
import 'change_password_screen.dart';
import 'services/auth_service.dart';
import 'edit_profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  // ✅ ADDED FUNCTION (QURAN NAVIGATION)
  void _goToQuran() {
    setState(() {
      selectedIndex = 1; // Quran tab index
    });
  }

  @override
  void initState() {
    super.initState();
    // Refreshes the 5 daily reminders every time the app is opened
    NotificationService.scheduleDailyRoutine();
  }

  // ================= NAVIGATION PAGES =================

  Widget buildQuran() => const QuranScreen();
  Widget buildTasbeeh() => const TasbeehScreen();
  Widget buildDua() => const DuaScreen();

  // ================= IMAGE PICKER & PROFILE =================

  Future<void> pickImage() async {
    final user = AuthService().currentUser;
    if (user == null) return;
    final picker = ImagePicker();
    final pickedFile =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile == null) return;
    File file = File(pickedFile.path);

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child("profile_photos")
          .child("${user.uid}.jpg");
      await storageRef.putFile(file);
      final downloadUrl = await storageRef.getDownloadURL();
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .update({"photoUrl": downloadUrl});
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("UPLOAD ERROR: $e");
    }
  }

  Widget buildProfile() {
    final user = AuthService().currentUser;
    if (user == null)
      return const Center(
          child:
              Text("No user found", style: TextStyle(color: Colors.white)));

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFFC9A26B)));
        }
        final data =
            snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final String name = data["name"] ?? "User";
        final String photoUrl = data["photoUrl"] ?? "";

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const SizedBox(height: 30),
                _buildProfileHeader(
                    name: name,
                    email: user.email ?? "",
                    photoUrl: photoUrl),
                const SizedBox(height: 30),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF161616),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Column(
                    children: [
                      SettingsTile(
                        icon: Icons.lock_outline,
                        title: "Change Password",
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const ChangePasswordScreen())),
                      ),
                      Divider(
                          height: 1,
                          color:
                              Colors.white.withOpacity(0.05)),
                      SettingsTile(
                        icon: Icons.help_outline,
                        title: "Help & Support",
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const HelpSupportScreen())),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF161616),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.05)),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async =>
                        await AuthService().logout(),
                    child: const Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text("Log Out",
                            style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                const Opacity(
                  opacity: 0.6,
                  child: Text(
                    "MADE BY MUSLIMS",
                    style: TextStyle(
                      color: Color(0xFFC9A26B),
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 5.0,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(
      {required String name,
      required String email,
      required String photoUrl}) {
    const goldColor = Color(0xFFC9A26B);
    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: const Color(0xFF1A1A1A),
              backgroundImage:
                  photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
              child: photoUrl.isEmpty
                  ? const Icon(Icons.person,
                      size: 55, color: goldColor)
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Material(
                color: goldColor,
                shape: const CircleBorder(),
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: pickImage,
                  child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.edit,
                          size: 18, color: Colors.black)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(name.toUpperCase(),
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Colors.white)),
        const SizedBox(height: 5),
        Text(email,
            style:
                const TextStyle(fontSize: 14, color: Colors.white38)),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const EditProfileScreen())),
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 28, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF161616),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: goldColor, width: 1),
            ),
            child: const Text("EDIT PROFILE",
                style: TextStyle(
                    color: goldColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.5)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onNavigateToQuran: _goToQuran), // ✅ UPDATED
      buildQuran(),
      buildTasbeeh(),
      buildDua(),
      buildProfile()
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: const Text("TAQWA TRACKER",
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                color: Color(0xFFC9A26B))),
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        backgroundColor: const Color(0xFF0D0D0D),
        selectedItemColor: const Color(0xFFC9A26B),
        unselectedItemColor: Colors.white24,
        type: BottomNavigationBarType.fixed,
        onTap: (index) =>
            setState(() => selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_rounded),
              label: "Quran"),
          BottomNavigationBarItem(
              icon: ImageIcon(
                  AssetImage("assets/tasbeeh_icon.png"),
                  size: 22),
              label: 'Tasbeeh'),
          BottomNavigationBarItem(
              icon:
                  ImageIcon(AssetImage("assets/dua_icon.png"),
                      size: 22),
              label: 'Dua'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_2_rounded),
              label: "Profile"),
        ],
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const SettingsTile(
      {super.key,
      required this.icon,
      required this.title,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 18),
        child: Row(
          children: [
            Icon(icon,
                color: const Color(0xFFC9A26B), size: 22),
            const SizedBox(width: 16),
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500))),
            const Icon(Icons.arrow_forward_ios,
                size: 14, color: Colors.white24),
          ],
        ),
      ),
    );
  }
}