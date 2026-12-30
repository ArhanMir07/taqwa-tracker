import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Pure black
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFFC9A26B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "PRIVACY POLICY",
          style: TextStyle(
            color: Color(0xFFC9A26B),
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Taqwa Tracker Legal",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Last Updated: February 2026",
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
            ),
            const SizedBox(height: 30),
            
            _buildPolicySection(
              "1. INFORMATION COLLECTION",
              "We collect essential user data including full name, email address, and authentication credentials. This information is required to establish a secure and personalized spiritual profile within the Taqwa Tracker ecosystem.",
            ),
            _buildPolicySection(
              "2. DATA UTILIZATION",
              "Your information is utilized exclusively to synchronize your progress across devices, facilitate secure authentication, and provide a tailored experience for Quranic and Tasbeeh tracking.",
            ),
            _buildPolicySection(
              "3. SECURITY ARCHITECTURE",
              "We employ industry-leading infrastructure powered by Google Firebase. Our security protocols ensure that your data is encrypted at rest and in transit, protecting your spiritual journey from unauthorized access.",
            ),
            _buildPolicySection(
              "4. THIRD-PARTY INTEGRATION",
              "Taqwa Tracker integrates with Google Firebase for backend services. We do not sell, trade, or distribute your personal metrics to third-party marketing entities.",
            ),
            _buildPolicySection(
              "5. DATA SOVEREIGNTY",
              "Users retain full control over their data. You may request permanent deletion of your account and all associated records at any time via the support channel listed below.",
            ),
            
            const SizedBox(height: 40),
            
            // Premium Contact Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFFC9A26B).withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  const Text(
                    "Support Inquiry",
                    style: TextStyle(color: Color(0xFFC9A26B), fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "taqwatrackerhelp@gmail.com",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicySection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFC9A26B),
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 15,
              height: 1.6,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
