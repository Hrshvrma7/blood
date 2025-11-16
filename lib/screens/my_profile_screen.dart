import 'dart:io';

import 'package:flutter/foundation.dart';
import '../colors.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  Map<String, dynamic>? donorData;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  XFile? _imageFile; // Changed from File to XFile

  final ImagePicker _picker = ImagePicker();

  // Controllers
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _ageController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _countryController;
  String? _gender;
  String? _bloodGroup;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection("donors")
          .doc(user.uid)
          .get();
      if (doc.exists) {
        setState(() {
          donorData = doc.data();
          _initControllers();
        });
      }
    }
    setState(() => _loading = false);
  }

  void _initControllers() {
    final data = donorData ?? {};
    _firstNameController = TextEditingController(text: data["firstName"] ?? "");
    _lastNameController = TextEditingController(text: data["lastName"] ?? "");
    _phoneController = TextEditingController(text: data["phone"] ?? "");
    _ageController =
        TextEditingController(text: data["age"]?.toString() ?? "");
    _cityController = TextEditingController(text: data["city"] ?? "");
    _stateController = TextEditingController(text: data["state"] ?? "");
    _countryController = TextEditingController(text: data["country"] ?? "");
    _gender = data["gender"];
    _bloodGroup = data["bloodGroup"];
  }

  Future<void> _pickImage() async {
    final pickedFile =
    await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() => _imageFile = pickedFile); // Assign XFile directly
    }
  }

  Future<String?> _uploadProfilePic(User user) async {
    if (_imageFile == null) return donorData?["profilePic"];
    try {
      final ref =
      FirebaseStorage.instance.ref().child("profile_pics/${user.uid}.jpg");

      // Platform-aware upload
      if (kIsWeb) {
        await ref.putData(await _imageFile!.readAsBytes());
      } else {
        await ref.putFile(File(_imageFile!.path));
      }

      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint("Error uploading profile pic: $e");
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final profilePicUrl = await _uploadProfilePic(user);

      await FirebaseFirestore.instance.collection("donors").doc(user.uid).set({
        "firstName": _firstNameController.text.trim(),
        "lastName": _lastNameController.text.trim(),
        "phone": _phoneController.text.trim(),
        "age": int.tryParse(_ageController.text.trim()),
        "gender": _gender,
        "bloodGroup": _bloodGroup,
        "city": _cityController.text.trim(),
        "state": _stateController.text.trim(),
        "country": _countryController.text.trim(),
        "email": user.email,
        "profilePic": profilePicUrl,
      }, SetOptions(merge: true));

      await _fetchProfile();
      setState(() {
        _editing = false;
        _imageFile = null; // Clear picked image after save
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving profile: $e")),
      );
    } finally {
      setState(() => _saving = false);
    }
  }

  // Helper to get the correct image provider
  ImageProvider _getProfileImage() {
    // Logging as requested by user
    debugPrint("--- Deciding Image ---");
    debugPrint("Is Web: $kIsWeb");
    debugPrint("_imageFile is null: ${_imageFile == null}");
    if (_imageFile != null) {
      debugPrint("_imageFile path: ${_imageFile!.path}");
    }
    final picUrl = donorData?["profilePic"]?.toString();
    debugPrint("donorData profilePic is null or empty: ${picUrl == null || picUrl.isEmpty}");
    if (picUrl != null) {
      debugPrint("donorData profilePic value: $picUrl");
    }
    debugPrint("----------------------");

    if (_imageFile != null) {
      return kIsWeb
          ? NetworkImage(_imageFile!.path)
          : FileImage(File(_imageFile!.path));
    }
    if (picUrl != null && picUrl.isNotEmpty) {
      return NetworkImage(picUrl);
    }
    return const AssetImage("assets/images/default_profile.png");
  }


  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (donorData == null) {
      return const Scaffold(
        body: Center(child: Text("No profile data found")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile", style: TextStyle(color: Colors.white, fontSize: 24)),
        backgroundColor: AppColors.lightPrimary,
        actions: [
          if (!_editing)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              onPressed: () => setState(() => _editing = true),
            ),
        ],
      ),
      body: _editing ? _buildEditForm() : _buildProfileView(),
    );
  }

  Widget _buildProfileView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundImage: _getProfileImage(), // Use helper
          ),
          const SizedBox(height: 20),
          Text(
            "${donorData!['firstName']} ${donorData!['lastName']}",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            "Blood Group: ${donorData!['bloodGroup'] ?? 'N/A'}",
            style: const TextStyle(fontSize: 16, color: Colors.red),
          ),
          const SizedBox(height: 20),
          _buildInfoRow(Icons.email, donorData!["email"] ?? "Not available"),
          _buildInfoRow(Icons.phone, donorData!["phone"] ?? "Not provided"),
          _buildInfoRow(Icons.cake, "Age: ${donorData!['age'] ?? 'N/A'}"),
          _buildInfoRow(Icons.location_city,
              "${donorData!['city']}, ${donorData!['state']}, ${donorData!['country']}"),
          _buildInfoRow(Icons.person,
              "Gender: ${donorData!['gender'] ?? 'N/A'}"),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return _saving
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: _getProfileImage(), // Use helper
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.red,
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _firstNameController,
                    decoration:
                    const InputDecoration(labelText: "First Name"),
                    validator: (value) =>
                    value!.isEmpty ? "Required" : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _lastNameController,
                    decoration:
                    const InputDecoration(labelText: "Last Name"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: _phoneController,
              decoration:
              const InputDecoration(labelText: "Phone Number"),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: _ageController,
              decoration: const InputDecoration(labelText: "Age"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: _gender,
              decoration: const InputDecoration(labelText: "Gender"),
              items: ["Male", "Female", "Other"]
                  .map((g) => DropdownMenuItem(
                value: g,
                child: Text(g),
              ))
                  .toList(),
              onChanged: (val) => setState(() => _gender = val),
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: _bloodGroup,
              decoration: const InputDecoration(labelText: "Blood Group"),
              items: [
                "A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"
              ]
                  .map((bg) => DropdownMenuItem(
                value: bg,
                child: Text(bg),
              ))
                  .toList(),
              onChanged: (val) => setState(() => _bloodGroup = val),
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(labelText: "City"),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _stateController,
              decoration: const InputDecoration(labelText: "State"),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _countryController,
              decoration: const InputDecoration(labelText: "Country"),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _saveProfile,
                  icon: const Icon(Icons.save),
                  label: const Text("Save"),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _editing = false;
                      _imageFile = null; // Also clear on cancel
                    });
                  },
                  icon: const Icon(Icons.cancel),
                  label: const Text("Cancel"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
