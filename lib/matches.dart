import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat.dart';

const _rose = Color(0xFFD7263D);
const _coral = Color(0xFFFF5D73);
const _yellow = Color(0xFFFFC857);
const _cream = Color(0xFFFFF8F0);
const _dark = Color(0xFF3A2E2E);
const _muted = Color(0xFFB07070);
const _grey = Color(0xFF8B8BA5);

class MatchesPage extends StatelessWidget {
  const MatchesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(
        backgroundColor: _cream,
        body: Center(child: Text("Please login to see matches")),
      );
    }

    final matchStream = FirebaseFirestore.instance
        .collection("tbl_matches")
        .where(Filter.or(
      Filter('user_id_1', isEqualTo: uid),
      Filter('user_id_2', isEqualTo: uid),
    ))
        .snapshots();

    return Scaffold(
      backgroundColor: _cream,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
              child: Row(
                children: [
                  const Text("Matches",
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: _dark, letterSpacing: -1)),
                  const Spacer(),
                  StreamBuilder<QuerySnapshot>(
                    stream: matchStream,
                    builder: (context, snap) {
                      final count = snap.data?.docs.length ?? 0;
                      if (count == 0) return const SizedBox();
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [_rose, _coral]),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: _rose.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Row(children: [
                          const Icon(Icons.favorite_rounded, color: Colors.white, size: 12),
                          const SizedBox(width: 5),
                          Text("$count matches",
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                        ]),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          StreamBuilder<QuerySnapshot>(
            stream: matchStream,
            builder: (context, snap) {
              if (!snap.hasData || snap.data!.docs.isEmpty) return const SizedBox();
              final docs = snap.data!.docs;
              final uid2 = FirebaseAuth.instance.currentUser?.uid;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(22, 4, 0, 8),
                    child: Text("NEW MATCHES",
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _muted, letterSpacing: 0.8)),
                  ),
                  SizedBox(
                    height: 80,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (c, i) {
                        final d = docs[i].data() as Map<String, dynamic>;
                        final otherId = (d['user_id_1'] == uid2) ? d['user_id_2'] : d['user_id_1'];
                        return _NewMatchBubble(userId: otherId ?? '');
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 4, 0, 8),
            child: Text("ALL MATCHES",
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _muted, letterSpacing: 0.8)),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: matchStream,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _rose));
                }
                if (!snap.hasData || snap.data!.docs.isEmpty) {
                  return const _EmptyState();
                }
                final matches = snap.data!.docs;
                final uid2 = FirebaseAuth.instance.currentUser?.uid;
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                  physics: const BouncingScrollPhysics(),
                  itemCount: matches.length,
                  itemBuilder: (context, i) {
                    final d = matches[i].data() as Map<String, dynamic>;
                    final otherId = (d['user_id_1'] == uid2) ? d['user_id_2'] : d['user_id_1'];
                    final score = (d['compatibility_score'] ?? 0) as int;
                    if (otherId == null || (otherId as String).isEmpty) return const SizedBox();
                    return _MatchTile(otherUserId: otherId, score: score);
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

class _NewMatchBubble extends StatelessWidget {
  final String userId;
  const _NewMatchBubble({required this.userId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection("tbl_users").doc(userId).get(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox(width: 52);
        final d = snap.data!.data() as Map<String, dynamic>? ?? {};
        final name = (d['name'] ?? 'User').toString().split(' ').first;
        final img = d['profile_picture'] ?? '';
        return Column(
          children: [
            Container(
              width: 54, height: 54,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [_rose, _coral, _yellow],
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: Container(
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                padding: const EdgeInsets.all(2),
                child: CircleAvatar(
                  backgroundImage: img.isNotEmpty ? NetworkImage(img) : null,
                  child: img.isEmpty ? const Icon(Icons.person_rounded, size: 22, color: _muted) : null,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(name,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _dark),
                overflow: TextOverflow.ellipsis),
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110, height: 110,
            decoration: BoxDecoration(
              color: _rose.withOpacity(0.06), shape: BoxShape.circle,
              border: Border.all(color: _rose.withOpacity(0.10), width: 1),
            ),
            child: Icon(Icons.favorite_border_rounded, size: 50, color: _rose.withOpacity(0.3)),
          ),
          const SizedBox(height: 22),
          const Text("Wala pang match!", style: TextStyle(color: _dark, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text("Start swiping to find your connection.",
              style: TextStyle(color: _muted, fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _MatchTile extends StatelessWidget {
  final String otherUserId;
  final int score;
  const _MatchTile({required this.otherUserId, required this.score});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection("tbl_users").doc(otherUserId).get(),
      builder: (context, snap) {
        if (!snap.hasData || !snap.data!.exists) return const SizedBox();
        final d = snap.data!.data() as Map<String, dynamic>;
        final name = d['name'] ?? 'User';
        final img = d['profile_picture'] ?? 'https://api.dicebear.com/7.x/avataaars/png?seed=${Uri.encodeComponent(name)}';

        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => ChatPage(receiverId: otherUserId, receiverName: name),
          )),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _rose.withOpacity(0.06), width: 0.5),
              boxShadow: [BoxShadow(color: _dark.withOpacity(0.04), blurRadius: 18, offset: const Offset(0, 6))],
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 56, height: 56,
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [_rose, _coral, _yellow],
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                        ),
                      ),
                      child: Container(
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                        padding: const EdgeInsets.all(2),
                        child: CircleAvatar(backgroundImage: NetworkImage(img)),
                      ),
                    ),
                    Positioned(
                      bottom: 1, right: 1,
                      child: Container(
                        width: 13, height: 13,
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E), shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(name,
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: _dark),
                                overflow: TextOverflow.ellipsis),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _rose.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(children: [
                              const Icon(Icons.favorite_rounded, color: _rose, size: 10),
                              const SizedBox(width: 4),
                              Text("$score%",
                                  style: const TextStyle(color: _rose, fontWeight: FontWeight.w800, fontSize: 10)),
                            ]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      const Text("You matched! Say hi!",
                          style: TextStyle(color: _muted, fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: _rose.withOpacity(0.08), shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chat_bubble_rounded, color: _rose, size: 17),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}