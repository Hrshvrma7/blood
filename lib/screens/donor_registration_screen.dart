import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';

class DonorRegistrationScreen extends StatefulWidget {
  final User user;
  const DonorRegistrationScreen({super.key, required this.user});

  @override
  State<DonorRegistrationScreen> createState() =>
      _DonorRegistrationScreenState();
}

class _DonorRegistrationScreenState extends State<DonorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  String firstName = "";
  String lastName = "";
  String bloodGroup = "A+";
  String city = "Ahmedabad";
  String state = "Gujarat";
  String country = "India";

  final List<String> bloodGroups = ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"];
  final List<String> states = ["Gujarat", "Maharashtra", "Rajasthan"];
  final List<String> cities = ["Ahmedabad", "Mumbai", "Jaipur"];

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      await FirebaseFirestore.instance
          .collection("donors")
          .doc(widget.user.uid)
          .set({
        "firstName": firstName,
        "lastName": lastName,
        "bloodGroup": bloodGroup,
        "city": city,
        "state": state,
        "country": country,
        "email": widget.user.email,
      });

      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Donor Registration")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: "First Name"),
                onChanged: (val) => firstName = val,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Last Name"),
                onChanged: (val) => lastName = val,
              ),
              DropdownButtonFormField(
                value: bloodGroup,
                decoration: const InputDecoration(labelText: "Blood Group"),
                items: bloodGroups
                    .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                    .toList(),
                onChanged: (val) => setState(() => bloodGroup = val!),
              ),
              DropdownButtonFormField(
                value: state,
                decoration: const InputDecoration(labelText: "State"),
                items: states
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (val) => setState(() => state = val!),
              ),
              DropdownButtonFormField(
                value: city,
                decoration: const InputDecoration(labelText: "City"),
                items: cities
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => setState(() => city = val!),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _register,
                child: const Text("Register"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
