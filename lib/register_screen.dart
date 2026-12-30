import 'package:flutter/material.dart';
import 'services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  DateTime? selectedDate;
  bool isLoading = false;
  String errorMessage = '';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFC9A26B),
              onPrimary: Colors.black,
              surface: Color(0xFF1A1A1A),
              onSurface: Colors.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFC9A26B)),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  InputDecoration _buildInputDecoration(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white38, fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFFC9A26B), size: 20),
      suffixIcon: suffix,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFC9A26B)),
      ),
      filled: true,
      fillColor: const Color(0xFF1A1A1A),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFFC9A26B)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          children: [
            const Text(
              "CREATE PROFILE",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
                color: Color(0xFFC9A26B),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Join the Taqwa Tracker community",
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13),
            ),
            const SizedBox(height: 50),

            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: _buildInputDecoration("Full Name", Icons.person_outline_rounded),
            ),
            const SizedBox(height: 18),

            TextField(
              controller: emailController,
              style: const TextStyle(color: Colors.white),
              decoration: _buildInputDecoration("Email Address", Icons.email_outlined),
            ),
            const SizedBox(height: 18),

            TextField(
              controller: passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(color: Colors.white),
              decoration: _buildInputDecoration(
                "Password",
                Icons.lock_outline_rounded,
                suffix: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: Colors.white38,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            const SizedBox(height: 18),

            TextField(
              controller: confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              style: const TextStyle(color: Colors.white),
              decoration: _buildInputDecoration(
                "Confirm Password",
                Icons.lock_reset_rounded,
                suffix: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: Colors.white38,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
              ),
            ),
            const SizedBox(height: 18),

            GestureDetector(
              onTap: pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cake_outlined, color: Color(0xFFC9A26B), size: 20),
                    const SizedBox(width: 12),
                    Text(
                      selectedDate == null
                          ? "Date of Birth"
                          : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                      style: TextStyle(
                        color: selectedDate == null ? Colors.white38 : Colors.white,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.calendar_month_rounded, color: Colors.white24, size: 18),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            if (errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : () async {
                  String pass = passwordController.text;
                  String confPass = confirmPasswordController.text;

                  // Validation Logic
                  if (nameController.text.isEmpty || emailController.text.isEmpty) {
                    setState(() => errorMessage = "Please fill in all fields");
                    return;
                  }
                  if (pass != confPass) {
                    setState(() => errorMessage = "Passwords do not match");
                    return;
                  }
                  if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$').hasMatch(pass)) {
                    setState(() => errorMessage = "Password must contain both letters and numbers");
                    return;
                  }
                  if (selectedDate == null) {
                    setState(() => errorMessage = "Please select your date of birth");
                    return;
                  }

                  setState(() {
                    isLoading = true;
                    errorMessage = '';
                  });

                  final user = await AuthService().register(
                    emailController.text.trim(),
                    pass.trim(),
                    nameController.text.trim(),
                    "", // Empty string for phone since it was removed from UI
                    selectedDate!,
                  );

                  if (user == null) {
                    setState(() {
                      errorMessage = "Registration failed. Please try again.";
                      isLoading = false;
                    });
                  } else {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC9A26B),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                      )
                    : const Text(
                        "REGISTER",
                        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
                      ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}