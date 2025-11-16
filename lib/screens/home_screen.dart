import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:url_launcher/url_launcher.dart';

import 'google_signin_screen.dart';
import '../colors.dart';

// Import screens
import 'community.dart';
import 'search_screen.dart';
import 'my_profile_screen.dart';
import 'donate_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const BottomNavBar();
  }
}

// -----------------------------------------------------------
//  BOTTOM NAVIGATION
// -----------------------------------------------------------
class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});
  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _intpage = 0;
  final GlobalKey<CurvedNavigationBarState> _curvednavigationkey = GlobalKey();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> _pages = const [
    HomeContent(),
    SearchScreen(),
    MyProfileScreen(),
    CommunityScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,

      // Home AppBar
      appBar: _intpage == 0
          ? AppBar(
        iconTheme: const IconThemeData(color: AppColors.lightBackground),
        title: const Text(
          "Home",
          style: TextStyle(
            color: AppColors.lightBackground,
            fontSize: 24,
            fontFamily: 'Roboto',
          ),
        ),
        backgroundColor: AppColors.lightPrimary,
      )
          : null,

      drawer: _intpage == 0
          ? Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: AppColors.lightPrimary,
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: AppColors.lightBackground,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile( leading: const Icon(Icons.person),
              title: const Text('My Profile'),
              onTap: () { Navigator.push( context,
                MaterialPageRoute(builder: (_) => const MyProfileScreen()),);
              },
            ),
            ListTile(leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async { await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement( context,
                MaterialPageRoute(builder: (_) => const GoogleSignInScreen()), );
              },
            ),
            ListTile( leading: const Icon(Icons.settings),
              title: const Text('Settings'), onTap: () {},
            ),
            ListTile( leading: const Icon(Icons.info_outline),
              title: const Text('About'), onTap: () {},
            ),
            ListTile( leading: const Icon(Icons.feedback_outlined),
              title: const Text('Feedback'), onTap: () {},
            ),
          ],
        ),
      )
          : null,

      bottomNavigationBar: CurvedNavigationBar(
        key: _curvednavigationkey,
        index: _intpage,
        height: 60.0,
        items: const [
          Icon(Icons.home, size: 30, color: AppColors.lightBackground),
          Icon(Icons.search, size: 30, color: AppColors.lightBackground),
          Icon(Icons.person, size: 30, color: AppColors.lightBackground),
          Icon(Icons.groups, size: 30, color: AppColors.lightBackground),
        ],
        color: AppColors.lightPrimary,
        buttonBackgroundColor: AppColors.lightPrimary,
        backgroundColor: AppColors.lightBackground,
        animationCurve: Curves.easeInOut,
        animationDuration: const Duration(milliseconds: 600),
        onTap: (index) => setState(() => _intpage = index),
      ),

      body: _pages[_intpage],
    );
  }
}

// -----------------------------------------------------------
//  HOME CONTENT
// -----------------------------------------------------------
class HomeContent extends StatefulWidget {
  const HomeContent({super.key});
  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  String userName = "";
  String bloodGroup = "";

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  // -------------------- FETCH CURRENT USER DATA --------------------
  Future<void> fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection("donors")
          .doc(user.uid)
          .get();

      if (snapshot.exists) {
        setState(() {
          userName =
          "${snapshot['firstName'] ?? ''} ${snapshot['lastName'] ?? ''}";
          bloodGroup = snapshot['bloodGroup'] ?? "Unknown";
        });
      }
    }
  }

  void _sendEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) await launchUrl(emailUri);
  }

  int selectedTab = 0; // 0 = Blood, 1 = Platelets

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width > 700;
    final double cardPadding = isTablet ? 24 : 16;
    final double fontScale = isTablet ? 1.3 : 1.0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -----------------------------------------------------------
          // WELCOME BAR
          // -----------------------------------------------------------
          Container(
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(
              color: AppColors.lightPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person,
                      color: AppColors.lightPrimary, size: 32),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Welcome $userName",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18 * fontScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Icon(Icons.notifications, color: Colors.white, size: 28),
              ],
            ),
          ),

          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
              child: Image(image: AssetImage('assets/images/Banner1.png'),
                fit: BoxFit.cover,
                width: double.infinity,
                height: 200,

              )
          ),

          SizedBox(height: cardPadding),

          // -----------------------------------------------------------
          // PROFILE CARD
          // -----------------------------------------------------------
          Card(
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 3,
            child: Padding(
              padding: EdgeInsets.all(cardPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(userName,
                          style: TextStyle(
                              fontSize: 18 * fontScale,
                              fontWeight: FontWeight.bold)),
                      SizedBox(height: 5 * fontScale),
                      Text("Blood Group: $bloodGroup",
                          style: TextStyle(
                              fontSize: 16 * fontScale, color: Colors.grey)),
                    ],
                  ),
                  const Icon(Icons.bloodtype,
                      size: 40, color: AppColors.lightPrimary),
                ],
              ),
            ),
          ),

          SizedBox(height: cardPadding),

          // -----------------------------------------------------------
          // QUICK ACTIONS
          // -----------------------------------------------------------
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildQuickAction(
                  icon: Icons.volunteer_activism,
                  title: "Donate",
                  color: Colors.red,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DonateScreen()),
                    );
                  },
                ),
                _buildQuickAction(
                    icon: Icons.people,
                    title: "Beneficiaries",
                    color: Colors.green,
                    onTap: () {}),
                _buildQuickAction(
                    icon: Icons.favorite,
                    title: "Contribute",
                    color: Colors.orange,
                    onTap: () {}),
              ],
            ),
          ),

          SizedBox(height: cardPadding),

          // -----------------------------------------------------------
          // 🔥 NEW BLOOD REQUEST SECTION (Using donors collection)
          // -----------------------------------------------------------

          const Text(
            "Blood Requests",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          // TABS (Blood | Platelets)
          Row(
            children: [
              _tabButton("Blood", 0),
              const SizedBox(width: 12),
              _tabButton("Platelets", 1),
            ],
          ),

          const SizedBox(height: 12),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("donors")
                .orderBy("age")
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final donors = snapshot.data!.docs;

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: donors.length,
                itemBuilder: (context, index) {
                  var donor = donors[index].data() as Map<String, dynamic>;

                  return _buildRequestCard(donor);
                },
              );
            },
          ),

          SizedBox(height: cardPadding * 1.5),

          // -----------------------------------------------------------
          // EXISTING: AVAILABLE DONORS IN AHMEDABAD
          // -----------------------------------------------------------
          Text(
            "Available Donors in Ahmedabad",
            style:
            TextStyle(fontSize: 20 * fontScale, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("donors")
                .where("city", isEqualTo: "Ahmedabad")
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting)
                return const Center(child: CircularProgressIndicator());
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                return const Center(
                    child: Text("No donors found in Ahmedabad"));

              final donors = snapshot.data!.docs;

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: donors.length,
                itemBuilder: (context, index) {
                  var donor = donors[index].data() as Map<String, dynamic>;

                  return Card(
                    margin:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text(
                        "${donor['firstName']} ${donor['lastName']}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("📍 ${donor['city']}, ${donor['state']}"),
                          Text("🩸 Blood Group: ${donor['bloodGroup']}"),
                          Text("📧 ${donor['email']}"),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.email, color: Colors.teal),
                        onPressed: () => _sendEmail(donor['email'] ?? ""),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  // -----------------------------------------------------------
  // TABS
  // -----------------------------------------------------------
  Widget _tabButton(String text, int index) {
    final bool active = selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.lightPrimary : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // -----------------------------------------------------------
  // BLOOD REQUEST CARD (like screenshot)
  // -----------------------------------------------------------
  Widget _buildRequestCard(Map<String, dynamic> donor) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            blurRadius: 5,
            offset: const Offset(0, 2),
            color: Colors.grey.withOpacity(.15),
          ),
        ],
      ),
      child: Row(
        children: [
          // Circle avatar
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.red.shade100,
            child: Text(
              donor["bloodGroup"] ?? "?",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(width: 14),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${donor['firstName']} ${donor['lastName']}"
                  "${donor['age']} years old ${donor['gender']}",
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  donor["city"],
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                Text("Blood Group: ${donor['bloodGroup']}"),
              ],
            ),
          ),

          // Action button
          ElevatedButton(
            onPressed: () => _sendEmail(donor["email"]),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: const Text("Contact"),
          )
        ],
      ),
    );
  }

  // -----------------------------------------------------------
  // QUICK ACTION BUTTON
  // -----------------------------------------------------------
  Widget _buildQuickAction(
      {required IconData icon,
        required String title,
        required Color color,
        required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(title,
                style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
