import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'donor_registration_screen.dart';
import 'home_screen.dart';

class GoogleSignInScreen extends StatelessWidget {
  const GoogleSignInScreen({super.key});

  String getClientId() {
    if (kIsWeb) {
      return "1055402649069-gd4gf5rkjktglq9buciofkglaugg64cn.apps.googleusercontent.com"; // Web
    } else if (Platform.isAndroid) {
      return "1055402649069-fbgc59u27j5feplaght67i3o5t2veoir.apps.googleusercontent.com"; // Android
    } else if (Platform.isIOS) {
      return "1055402649069-pub5gu0dkvvsrlnjt1l0gd0kon2kkti7.apps.googleusercontent.com"; // iOS
    } else {
      throw UnsupportedError("Unsupported platform for Google Sign-In");
    }
  }

  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn(
        clientId: getClientId(),
      ).signIn();

      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCred =
      await FirebaseAuth.instance.signInWithCredential(credential);
      User? user = userCred.user;

      if (user != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection("donors")
            .doc(user.uid)
            .get();

        if (doc.exists) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => DonorRegistrationScreen(user: user)),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton.icon(
          onPressed: () => _signInWithGoogle(context),
          icon: Image.asset("assets/icons/google_logo.png", height: 24),
          label: const Text("Sign in with Google"),
        ),
      ),
    );
  }
}
