import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login.dart';
import 'edit_profile.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const Color rose = Color(0xFFE94057);
  static const Color coral = Color(0xFFFF6B6B);
  static const Color cream = Color(0xFFFFF9F8);
  static const Color dark = Color(0xFF1E1E2D);
  static const Color grey = Color(0xFF8B8BA5);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("Please log in")));
    }

    return Scaffold(
      backgroundColor: cream,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection("tbl_users").doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: rose));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return _buildNotFound(context);
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final name = userData['name'] ?? 'User';
          final age = userData['age'] ?? '??';
          final img = userData['profile_picture'] ?? 'https://api.dicebear.com/7.x/avataaars/png?seed=$name';
          final bio = userData['bio'] ?? 'No bio yet...';

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                const SizedBox(height: 60),
                
                // Profile Header
                Center(
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [rose, coral]),
                        ),
                        child: CircleAvatar(
                          radius: 75,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 71,
                            backgroundImage: NetworkImage(img),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 5,
                        right: 5,
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => EditProfilePage(userData: userData)),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                            ),
                            child: const Icon(Icons.edit_rounded, color: rose, size: 22),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                Text(
                  "$name, $age",
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: dark),
                ),
                Text(
                  userData['location'] ?? 'Nearby',
                  style: const TextStyle(color: grey, fontWeight: FontWeight.w600, fontSize: 16),
                ),
                
                const SizedBox(height: 30),
                
                _buildInfoCard("Bio", bio),
                _buildInfoCard("Relationship Goal", userData['relationship_goal'] ?? 'Not set'),
                
                const SizedBox(height: 20),
                
                _optionTile(Icons.music_note_rounded, "Favorite OPM", userData['favorite_opm'] ?? 'Not set'),
                _optionTile(Icons.local_cafe_rounded, "Vibe", userData['coffee_or_milktea'] ?? 'Not set'),
                
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                  child: Divider(color: Colors.black12),
                ),
                
                _optionTile(
                  Icons.logout_rounded, 
                  "Logout", 
                  () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushAndRemoveUntil(
                      context, 
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                      (route) => false,
                    );
                  },
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 50),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(String title, String content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: rose.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: grey, letterSpacing: 1.2),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(fontSize: 15, color: dark, height: 1.5, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _optionTile(IconData icon, String title, dynamic action, {Color? color}) {
    return ListTile(
      onTap: action is VoidCallback ? action : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 30),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: (color ?? rose).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color ?? rose, size: 22),
      ),
      title: Text(
        title, 
        style: TextStyle(color: color ?? dark, fontWeight: FontWeight.w700, fontSize: 16)
      ),
      subtitle: action is String ? Text(action, style: const TextStyle(color: grey)) : null,
      trailing: action is VoidCallback ? const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: grey) : null,
    );
  }

  Widget _buildNotFound(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, size: 80, color: rose),
          const SizedBox(height: 20),
          const Text("User data not found", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: rose),
            onPressed: () => FirebaseAuth.instance.signOut(), 
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }
}
