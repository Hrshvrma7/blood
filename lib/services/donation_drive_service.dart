import 'dart:convert';
import 'package:http/http.dart' as http;

// Model class
class DonationDrive {
  final String title;
  final String date;
  final String location;
  final String contact;

  DonationDrive({
    required this.title,
    required this.date,
    required this.location,
    required this.contact,
  });

  factory DonationDrive.fromJson(Map<String, dynamic> json) {
    return DonationDrive(
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      location: json['location'] ?? '',
      contact: json['contact'] ?? '',
    );
  }
}

// API Service
class DonationDriveService {
  static Future<List<DonationDrive>> fetchDonationDrives({String state = 'Gujarat', String district = 'Ahmedabad'}) async {
    final url = Uri.parse('https://api.example.com/donation_drives?state=$state&district=$district');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((drive) => DonationDrive.fromJson(drive)).toList();
    } else {
      throw Exception('Failed to load donation drives');
    }
  }
}
