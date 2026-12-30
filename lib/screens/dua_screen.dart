import 'package:flutter/material.dart';
import 'dua_detail_screen.dart';

class DuaScreen extends StatelessWidget {
  const DuaScreen({super.key});

  final List<Map<String, dynamic>> moodCards = const [
    {
      "title": "Healing Heart",
      "description": "For heartbreak or fatigue.",
      "icon": Icons.favorite_rounded,
      "tag": "Healing"
    },
    {
      "title": "Overcoming Anxiety",
      "description": "For when you need peace.",
      "icon": Icons.waves_rounded,
      "tag": "Anxiety"
    },
    {
      "title": "Social Burnout",
      "description": "When the world is too loud.",
      "icon": Icons.battery_charging_full_rounded,
      "tag": "Social Burnout"
    },
    {
      "title": "The Daily Hustle",
      "description": "Exams and work focus.",
      "icon": Icons.bolt_rounded,
      "tag": "Hustle"
    },
    {
      "title": "Ramadan Special",
      "description": "Suhoor, Iftar, and Mercy.",
      "icon": Icons.nights_stay_rounded,
      "tag": "Ramadan"
    },
    {
      "title": "Daily Essentials",
      "description": "Morning and Night Duas.",
      "icon": Icons.wb_sunny_rounded,
      "tag": "Daily"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10), // Balanced padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "HOW ARE YOU\nFEELING TODAY?",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26, // Increased slightly
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Find a Dua for your specific state of mind.",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5), 
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 25), // Space before cards
              
              // We use Expanded + Column or a non-scrolling ListView
              Expanded(
                child: Column(
                  children: moodCards.map((card) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12.0), // Space between cards
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DuaDetailScreen(category: card['tag']),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(
                              color: const Color(0xFF161616),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.05),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFC9A26B).withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    card['icon'], 
                                    color: const Color(0xFFC9A26B), 
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 18),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        card['title'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16, // Increased size
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        card['description'],
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.5),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded, 
                                  color: Colors.white24, 
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}