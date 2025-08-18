import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'google_signin_screen.dart';
import 'my_profile_screen.dart'; // Added import

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const GoogleSignInScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AxeBlood Home")),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Text("AxeBlood"),
            ),
            ListTile(
              title: const Text("Profile"),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const MyProfileScreen())); // Updated onTap
              },
            ),
            ListTile(
              title: const Text("About"),
              onTap: () {},
            ),
            ListTile(
              title: const Text("Languages"),
              onTap: () {},
            ),
            ListTile(
              title: const Text("Logout"),
              onTap: () => _logout(context),
            ),
          ],
        ),
      ),
      body: const Center(child: Text("Welcome to AxeBlood")),
    );
  }
}
