import 'dart:async';
import 'package:flutter/material.dart';
import '../colors.dart';
import 'google_signin_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const GoogleSignInScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ✅ Your logo
            Image.asset(
              "assets/images/axeblood_Logo.png", // <- put your logo here
              height: 150,
            ),
            const SizedBox(height: 20),
            Text(
              "AxeBlood",
              style: TextStyle(
                color: AppColors.lightPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Connecting Donors, Saving Lives",
              style: TextStyle(
                color: AppColors.lightAccent,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
