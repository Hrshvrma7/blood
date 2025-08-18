import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("About Us"), backgroundColor: Colors.red),
      body: const Center(
        child: Text("UBlood - Noble to save life", style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
