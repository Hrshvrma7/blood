import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  Map<String, dynamic>? _donorData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchDonorData();
  }

  Future<void> _fetchDonorData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore
            .instance
            .collection('donors')
            .doc(user.uid)
            .get();

        if (snapshot.exists) {
          setState(() {
            _donorData = snapshot.data();
          });
        } else {
          setState(() {
            _errorMessage = "Profile data not found.";
          });
        }
      } else {
        setState(() {
          _errorMessage = "No user logged in.";
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Error fetching data: ${e.toString()}";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 16)))
                : _donorData == null
                    ? const Center(child: Text("No profile data found.", style: TextStyle(fontSize: 16)))
                    : Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildProfileItem("Name", (_donorData!["firstName"]?.toString() ?? "") + " " + (_donorData!["lastName"]?.toString() ?? "")),
                              _buildProfileItem("Email", _donorData!["email"]?.toString() ?? ""),
                              _buildProfileItem("Blood Group", _donorData!["bloodGroup"]?.toString() ?? ""),
                              _buildProfileItem("Address", (_donorData!["city"]?.toString() ?? "") + ", " + (_donorData!["state"]?.toString() ?? "") + ", " + (_donorData!["country"]?.toString() ?? "")),
                            ],
                          ),
                        ),
                      ),
      ),
    );
  }

  Widget _buildProfileItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text("$title: ",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
