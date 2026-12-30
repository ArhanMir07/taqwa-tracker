import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ===== PASSWORD RESET (NEW) =====
  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-email') {
        return "Invalid email format.";
      } else if (e.code == 'user-not-found') {
        return "No account found with this email.";
      }
      return e.message;
    } catch (e) {
      return "Something went wrong.";
    }
  }

  // ===== CHANGE PASSWORD =====
  Future<String?> changePassword(String newPassword) async {
    try {
      await _auth.currentUser!.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return "Please logout and login again before changing password.";
      }
      return e.message;
    } catch (e) {
      return "Something went wrong.";
    }
  }

  // ===== REGISTER =====
  Future<User?> register(
    String email,
    String password,
    String name,
    String phone,
    DateTime dob,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        await _firestore.collection("users").doc(user.uid).set({
          "name": name,
          "email": email,
          "phone": phone,
          "dob": dob.toIso8601String(),
          "level": 1,
          "xp": 0,
          "streak": 0,

          // ✅ FIXED HERE
          "quranPlan": false,

          "photoUrl": "",
          "createdAt": FieldValue.serverTimestamp(),
        });

        return user;
      }

      return null;
    } catch (e) {
      print("REGISTER ERROR: $e");
      return null;
    }
  }

  // ===== LOGIN =====
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return "No account found with this email.";
      } else if (e.code == 'wrong-password') {
        return "Incorrect password.";
      } else if (e.code == 'invalid-email') {
        return "Invalid email format.";
      } else {
        return "Login failed. Please try again.";
      }
    } catch (e) {
      return "Something went wrong.";
    }
  }

  // ===== LOGOUT =====
  Future<void> logout() async {
    await _auth.signOut();
  }
}

