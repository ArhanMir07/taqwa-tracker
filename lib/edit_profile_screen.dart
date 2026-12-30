import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final dobController = TextEditingController();
  final emailController = TextEditingController();

  bool isLoading = false;
  DateTime? selectedDob;

  // Premium Color Palette
  final Color goldAccent = const Color(0xFFC9A26B);
  final Color pureBlack = Colors.black;
  final Color fieldBlack = const Color(0xFF161616);

  @override 
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final user = AuthService().currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        nameController.text = data["name"] ?? "";
        phoneController.text = data["phone"] ?? "";

        final rawDob = data["dob"];
        if (rawDob != null && rawDob.toString().isNotEmpty) {
          selectedDob = DateTime.parse(rawDob);
          dobController.text =
              DateFormat("dd MMM yyyy").format(selectedDob!);
        }

        emailController.text = user.email ?? "";
      });
    }
  }

  Future<void> saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => isLoading = true);

    try {
      if (emailController.text.trim() != user.email) {
        await user.updateEmail(emailController.text.trim());
      }

      String? dobToSave;
      if (selectedDob != null) {
        dobToSave = selectedDob!.toIso8601String();
      }

      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .update({
        "name": nameController.text.trim(),
        "email": emailController.text.trim(),
        "phone": phoneController.text.trim(),
        "dob": dobToSave ?? "",
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pureBlack, 
      appBar: AppBar(
        backgroundColor: pureBlack,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: goldAccent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "EDIT PROFILE",
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            color: goldAccent,
            fontSize: 16,
            letterSpacing: 2.0,
          ),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: goldAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildAppleField(
                    label: "FULL NAME",
                    controller: nameController,
                  ),
                  const SizedBox(height: 20),
                  buildAppleField(
                    label: "EMAIL ADDRESS",
                    controller: emailController,
                  ),
                  const SizedBox(height: 20),
                  buildAppleField(
                    label: "PHONE NUMBER",
                    controller: phoneController,
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDob ?? DateTime(2005),
                        firstDate: DateTime(1950),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.dark(
                                primary: goldAccent,
                                onPrimary: Colors.black,
                                surface: fieldBlack,
                                onSurface: Colors.white,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );

                      if (picked != null) {
                        setState(() {
                          selectedDob = picked;
                          dobController.text =
                              DateFormat("dd MMM yyyy").format(picked);
                        });
                      }
                    },
                    child: AbsorbPointer(
                      child: buildAppleField(
                        label: "DATE OF BIRTH",
                        controller: dobController,
                      ),
                    ),
                  ),
                  const SizedBox(height: 45),
                  
                  // Premium Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: goldAccent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "SAVE CHANGES",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget buildAppleField({
    required String label,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: goldAccent.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: fieldBlack, 
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(fontSize: 15, color: Colors.white),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}