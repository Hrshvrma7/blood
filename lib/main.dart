import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'colors.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase for Web, Android, and iOS
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDTKBeBLLAGkO4nSYuEbyAgFvmHxZ-OBPA",
      appId: "1:1055402649069:web:a17f7fe9fad878a419b3e4", // Replace with your Web App ID
      messagingSenderId: "1055402649069",
      projectId: "axeblood",
      authDomain: "axeblood.firebaseapp.com", // Required for Web
      storageBucket: "axeblood.appspot.com",
      measurementId: "G-XXXXXXXXXX", // optional
    ),
  );

  runApp(const AxeBloodApp());
}

class AxeBloodApp extends StatelessWidget {
  const AxeBloodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AxeBlood',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.lightPrimary,
        scaffoldBackgroundColor: AppColors.lightBackground,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: AppColors.lightPrimary,
          secondary: AppColors.lightAccent,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
