import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../colors.dart';
import '../services/donation_drive_service.dart';

class DonateScreen extends StatelessWidget {
  const DonateScreen({super.key});

  // ✅ Function to launch email
  void _launchEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  // ✅ Function to launch phone call
  void _launchPhone(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Blood Donation Drives",
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Roboto',
          ),
        ),
        backgroundColor: AppColors.lightPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<List<DonationDrive>>(
          future: DonationDriveService.fetchDonationDrives(
            state: 'Gujarat',
            district: 'Ahmedabad',
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  "No upcoming donation drives in Ahmedabad.",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            } else {
              final drives = snapshot.data!;
              return ListView.builder(
                itemCount: drives.length,
                itemBuilder: (context, index) {
                  final drive = drives[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            drive.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(drive.location),
                          Text("📅 ${drive.date}"),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (drive.contact.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.email, color: Colors.teal),
                                  onPressed: () => _launchEmail(drive.contact),
                                ),
                              // Optional: add phone icon if available
                              // IconButton(
                              //   icon: Icon(Icons.phone, color: Colors.teal),
                              //   onPressed: () => _launchPhone(drive.phone),
                              // ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}
