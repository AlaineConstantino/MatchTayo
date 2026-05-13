import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'matches.dart';
import 'profile.dart';

const _rose = Color(0xFFD7263D);
const _coral = Color(0xFFFF5D73);
const _yellow = Color(0xFFFFC857);
const _cream = Color(0xFFFFF8F0);
const _dark = Color(0xFF3A2E2E);
const _muted = Color(0xFFB07070);
const _grey = Color(0xFF8B8BA5);

class DiscoveryPage extends StatefulWidget {
  const DiscoveryPage({super.key});
  @override
  State<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<DiscoveryPage> {
  int _currentIndex = 0;
  
  // Updated to match the 4 icons in BottomNav
  final List<Widget> _pages = const [
    DiscoverBody(), 
    MatchesPage(), 
    MatchesPage(), // Chat/Matches Inbox
    ProfilePage()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _rose.withOpacity(0.07), width: 0.5)),
        boxShadow: [BoxShadow(color: _rose.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -6))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(icon: Icons.explore_outlined, activeIcon: Icons.explore_rounded, index: 0, current: currentIndex, onTap: onTap),
            _NavItem(icon: Icons.favorite_border_rounded, activeIcon: Icons.favorite_rounded, index: 1, current: currentIndex, onTap: onTap),
            _NavItem(icon: Icons.chat_bubble_outline_rounded, activeIcon: Icons.chat_bubble_rounded, index: 2, current: currentIndex, onTap: onTap),
            _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, index: 3, current: currentIndex, onTap: onTap),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final int index, current;
  final ValueChanged<int> onTap;
  const _NavItem({required this.icon, required this.activeIcon, required this.index, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, color: active ? _rose : _grey.withOpacity(0.4), size: active ? 28 : 24),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: active ? 5 : 0,
              height: active ? 5 : 0,
              decoration: const BoxDecoration(color: _rose, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    );
  }
}

class DiscoverBody extends StatefulWidget {
  const DiscoverBody({super.key});
  @override
  State<DiscoverBody> createState() => _DiscoverBodyState();
}

class _DiscoverBodyState extends State<DiscoverBody> {
  Map<String, dynamic>? me;

  @override
  void initState() {
    super.initState();
    _loadMe();
  }

  Future<void> _loadMe() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    
    // Use snapshots to listen real-time to 'is_engaged' status
    FirebaseFirestore.instance.collection("tbl_users").doc(uid).snapshots().listen((doc) {
      if (mounted) setState(() => me = doc.data());
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    // EXCLUSIVITY: Show loyalty screen if already chatting with someone
    if (me != null && me!['is_engaged'] == true) {
      return _buildEngagedState();
    }

    return Column(
      children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                const Icon(Icons.favorite_rounded, color: _rose, size: 28),
                const SizedBox(width: 10),
                const Text("MatchTayo", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: _rose)),
              ],
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection("tbl_likes")
                .where('sender_id', isEqualTo: uid).snapshots(),
            builder: (context, likesSnap) {
              final likedIds = likesSnap.hasData 
                  ? likesSnap.data!.docs.map((e) => (e.data() as Map)['receiver_id'] as String).toSet()
                  : <String>{};

              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection("tbl_rejections")
                    .where('sender_id', isEqualTo: uid).snapshots(),
                builder: (context, rejSnap) {
                  final rejIds = rejSnap.hasData
                      ? rejSnap.data!.docs.map((e) => (e.data() as Map)['receiver_id'] as String).toSet()
                      : <String>{};

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection("tbl_users")
                        .where('is_engaged', isNotEqualTo: true).snapshots(),
                    builder: (context, snap) {
                      if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: _rose));
                      
                      final users = snap.data!.docs.where((e) {
                        return e.id != uid && !likedIds.contains(e.id) && !rejIds.contains(e.id);
                      }).toList();
                      
                      if (users.isEmpty) return _buildEmptyState();
                      
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
                        itemCount: users.length,
                        itemBuilder: (c, i) {
                          final u = users[i].data() as Map<String, dynamic>;
                          return _UserCard(
                            userId: users[i].id,
                            data: u,
                            myId: uid,
                            onMatch: (name) => _showMatchDialog(context, name),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEngagedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_person_rounded, size: 80, color: _rose),
            const SizedBox(height: 20),
            const Text("Loyalty Mode On! 🔒", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _dark)),
            const SizedBox(height: 10),
            const Text(
              "Bawal muna mag-match sa iba habang may ka-chat ka. Focus muna sa isa para hindi maging malandi! 😉",
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 16),
            ),
            const SizedBox(height: 20),
            const Text("Go to your matches to talk or disconnect.", style: TextStyle(color: _grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text("Wala nang tao malapit sa'yo. 💔"));
  }

  void _showMatchDialog(BuildContext context, String name) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("It's a Match! ❤️", textAlign: TextAlign.center),
        content: Text("You and $name are now exclusive! Bawal muna mag-swipe sa iba ha?", textAlign: TextAlign.center),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _rose, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: () => Navigator.pop(c),
              child: const Text("KILIG!", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final String userId;
  final Map<String, dynamic> data;
  final String? myId;
  final ValueChanged<String> onMatch;
  const _UserCard({required this.userId, required this.data, required this.myId, required this.onMatch});

  void _showDeclineDialog(BuildContext context) {
    final List<String> reasons = ["Not my type", "Masyadong malayo", "Fake Profile", "Walang chemistry", "Iba na lang"];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (c) => Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Bakit ayaw mo sa kanya? 💔", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _dark)),
            const SizedBox(height: 15),
            ...reasons.map((r) => ListTile(
              title: Text(r, style: const TextStyle(fontWeight: FontWeight.w500)),
              onTap: () async {
                // STORE: Rejection reason in database
                await FirebaseFirestore.instance.collection("tbl_rejections").add({
                  'sender_id': myId,
                  'receiver_id': userId,
                  'reason': r,
                  'timestamp': FieldValue.serverTimestamp(),
                });
                if (context.mounted) Navigator.pop(c);
              },
            )),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLike(BuildContext context) async {
    if (myId == null) return;
    
    await FirebaseFirestore.instance.collection("tbl_likes").add({
      'sender_id': myId, 'receiver_id': userId, 'timestamp': FieldValue.serverTimestamp(),
    });
    
    final otherLike = await FirebaseFirestore.instance.collection("tbl_likes")
        .where('sender_id', isEqualTo: userId).where('receiver_id', isEqualTo: myId).get();
        
    if (otherLike.docs.isNotEmpty) {
      // It's a match! Activate LOYALTY mode
      await FirebaseFirestore.instance.collection("tbl_users").doc(myId).update({'is_engaged': true});
      await FirebaseFirestore.instance.collection("tbl_users").doc(userId).update({'is_engaged': true});

      await FirebaseFirestore.instance.collection("tbl_matches").add({
        'user_id_1': myId, 'user_id_2': userId, 'timestamp': FieldValue.serverTimestamp(),
      });
      onMatch(data['name'] ?? 'User');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32),
          boxShadow: [BoxShadow(color: _rose.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 10))]),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: Image.network(data['profile_picture'] ?? '', height: 350, width: double.infinity, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(data['name'] ?? 'User', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(icon: const Icon(Icons.close, color: _grey, size: 35), onPressed: () => _showDeclineDialog(context)),
                    const SizedBox(width: 40),
                    IconButton(icon: const Icon(Icons.favorite, color: _rose, size: 35), onPressed: () => _handleLike(context)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
