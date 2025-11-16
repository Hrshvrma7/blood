import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../colors.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final TextEditingController _postController = TextEditingController();
  final CollectionReference _postsRef =
  FirebaseFirestore.instance.collection('community_posts');

  // Add a post to Firestore with sender's name
  Future<void> _addPost() async {
    final user = FirebaseAuth.instance.currentUser;
    if (_postController.text.trim().isEmpty || user == null) return;

    // Fetch user's name from donors collection
    final snapshot = await FirebaseFirestore.instance
        .collection('donors')
        .doc(user.uid)
        .get();
    String senderName = snapshot.exists
        ? "${snapshot['firstName'] ?? ''} ${snapshot['lastName'] ?? ''}"
        : "Anonymous";

    await _postsRef.add({
      'content': _postController.text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
      'postedBy': senderName,
    });

    _postController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Community",
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Roboto',
          ),
        ),
        backgroundColor: AppColors.lightPrimary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // ✅ Post Input Area
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.lightPrimary.withOpacity(0.05),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _postController,
                    decoration: InputDecoration(
                      hintText: "Share something with the community...",
                      hintStyle: TextStyle(color: Colors.grey.shade600),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lightPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _addPost,
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ✅ Community Posts Feed
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _postsRef.orderBy('timestamp', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No community posts yet. Be the first to share!",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                final posts = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index].data() as Map<String, dynamic>;
                    final content = post['content'] ?? '';
                    final postedBy = post['postedBy'] ?? "Anonymous";
                    final timestamp = post['timestamp'] as Timestamp?;
                    final time = timestamp != null
                        ? "${timestamp.toDate().hour}:${timestamp.toDate().minute.toString().padLeft(2, '0')}"
                        : '';

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Post content
                            Text(
                              content,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Posted by info
                            Text(
                              "Posted by: $postedBy",
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Timestamp
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Text(
                                time.isNotEmpty ? "🕒 $time" : "",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
