import 'package:flutter/material.dart';

class HomeTabScreen extends StatelessWidget {
  const HomeTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "🏠 Home Tab Content",
        style: TextStyle(fontSize: 24),
      ),
    );
  }
}
