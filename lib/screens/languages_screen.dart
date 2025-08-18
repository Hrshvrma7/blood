import 'package:flutter/material.dart';

class LanguagesScreen extends StatelessWidget {
  const LanguagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Languages"), backgroundColor: Colors.red),
      body: const Center(
        child: Text("Choose Language", style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
