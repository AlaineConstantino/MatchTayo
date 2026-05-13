import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const _rose = Color(0xFFD7263D);
const _coral = Color(0xFFFF5D73);
const _yellow = Color(0xFFFFC857);
const _cream = Color(0xFFFFF8F0);
const _dark = Color(0xFF3A2E2E);
const _muted = Color(0xFFB07070);
const _grey = Color(0xFF8B8BA5);

class ChatPage extends StatefulWidget {
  final String receiverId;
  final String receiverName;
  const ChatPage({super.key, required this.receiverId, required this.receiverName});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  
  Map<String, dynamic>? _receiverProfile;

  @override
  void initState() {
    super.initState();
    _loadReceiverProfile();
    _markMessagesAsSeen();
  }

  Future<void> _loadReceiverProfile() async {
    final doc = await FirebaseFirestore.instance.collection("tbl_users").doc(widget.receiverId).get();
    if (mounted) setState(() => _receiverProfile = doc.data());
  }

  // SEEN LOGIC: Mark all incoming messages as seen
  void _markMessagesAsSeen() {
    if (_uid == null) return;
    FirebaseFirestore.instance
        .collection("tbl_messages")
        .where('sender_id', isEqualTo: widget.receiverId)
        .where('receiver_id', isEqualTo: _uid)
        .where('seen', isEqualTo: false)
        .get()
        .then((snapshot) {
      for (var doc in snapshot.docs) {
        doc.reference.update({'seen': true});
      }
    });
  }
  
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _reportUser() async {
    final reasonCtrl = TextEditingController();
    bool? confirmed = await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Report User? ⚠️"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Bakit mo niri-report si ${widget.receiverName}?"),
            const SizedBox(height: 10),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                hintText: "Reason (e.g. Rude, Fake Profile)",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("CANCEL")),
          TextButton(
            onPressed: () => Navigator.pop(c, true), 
            child: const Text("SUBMIT REPORT", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && reasonCtrl.text.trim().isNotEmpty) {
      await FirebaseFirestore.instance.collection("tbl_reports").add({
        'reporter_id': _uid,
        'reported_id': widget.receiverId,
        'reason': reasonCtrl.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Salamat! I-re-review namin ito. 🛡️")));
        _disconnect(silent: true); 
      }
    }
  }

  Future<void> _disconnect({bool silent = false}) async {
    bool confirm = silent;
    if (!silent) {
      confirm = await showDialog(
        context: context,
        builder: (c) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Disconnect? 💔"),
          content: const Text("Sigurado ka ba? Mawawala ang exclusivity niyo at pwede na ulit mag-match sa iba."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("CANCEL")),
            TextButton(
              onPressed: () => Navigator.pop(c, true), 
              child: const Text("YES, DISCONNECT", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ) ?? false;
    }

    if (confirm && _uid != null) {
      await FirebaseFirestore.instance.collection("tbl_users").doc(_uid).update({'is_engaged': false});
      await FirebaseFirestore.instance.collection("tbl_users").doc(widget.receiverId).update({'is_engaged': false});
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _send({String? type}) async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty && type == null) return;
    
    final messageContent = type == "harana" ? "🎶 Sent a Harana (Voice Note)" : text;
    _msgCtrl.clear();
    
    try {
      await FirebaseFirestore.instance.collection("tbl_messages").add({
        'sender_id': _uid,
        'receiver_id': widget.receiverId,
        'message': messageContent,
        'type': type ?? 'text',
        'seen': false,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Hindi napadala: $e"), backgroundColor: _rose),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessages()),
          _buildInputBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundImage: NetworkImage(
              _receiverProfile?['profile_picture'] ?? 
              "https://api.dicebear.com/7.x/avataaars/png?seed=${widget.receiverName}",
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.receiverName, style: const TextStyle(color: _dark, fontWeight: FontWeight.bold, fontSize: 16)),
              const Text("Ka-MatchTayo", style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.chevron_left_rounded, color: _rose, size: 30),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.report_problem_rounded, color: Colors.orange, size: 20),
          onPressed: _reportUser,
          tooltip: "Report User",
        ),
        IconButton(
          icon: const Icon(Icons.link_off_rounded, color: _rose),
          onPressed: () => _disconnect(),
          tooltip: "Disconnect Match",
        ),
      ],
    );
  }

  Widget _buildMessages() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("tbl_messages")
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _rose));
        }
        
        final msgs = snap.hasData ? snap.data!.docs.where((doc) {
          final d = doc.data() as Map<String, dynamic>;
          final s = d['sender_id'] as String?;
          final r = d['receiver_id'] as String?;
          return (s == _uid && r == widget.receiverId) ||
              (s == widget.receiverId && r == _uid);
        }).toList() : [];

        if (msgs.isNotEmpty && msgs.first['receiver_id'] == _uid && msgs.first['seen'] == false) {
          _markMessagesAsSeen();
        }

        return ListView.builder(
          controller: _scrollCtrl,
          reverse: true,
          padding: const EdgeInsets.all(16),
          itemCount: msgs.length + 1,
          itemBuilder: (context, i) {
            if (i == msgs.length) return _buildIcebreaker();
            
            final d = msgs[i].data() as Map<String, dynamic>;
            final isMe = d['sender_id'] == _uid;
            final isSeen = d['seen'] == true;
            
            return _MessageBubble(
              text: d['message'] ?? '', 
              isMe: isMe, 
              isHarana: d['type'] == 'harana',
              showSeen: isMe && isSeen && i == 0,
            );
          },
        );
      },
    );
  }

  Widget _buildIcebreaker() {
    if (_receiverProfile == null) return const SizedBox();
    final opm = _receiverProfile!['favorite_opm'] ?? "Songs";
    final date = _receiverProfile!['ideal_date'] ?? "Surprise Date";

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _yellow.withOpacity(0.15),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: _yellow.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: _yellow, size: 30),
          const SizedBox(height: 10),
          const Text("ICEBREAKER TIP 💡", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: _muted)),
          const SizedBox(height: 8),
          Text(
            "Mahilig si ${widget.receiverName} sa \"$opm\". Bakit hindi mo siya ayain sa isang \"$date\"? 🌹",
            textAlign: TextAlign.center,
            style: const TextStyle(color: _dark, fontSize: 13, height: 1.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: SafeArea(
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _send(type: "harana"),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(color: _yellow, shape: BoxShape.circle),
                child: const Icon(Icons.mic_external_on_rounded, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: _cream, borderRadius: BorderRadius.circular(25)),
                child: TextField(
                  controller: _msgCtrl,
                  decoration: const InputDecoration(hintText: "Type a kilig message...", border: InputBorder.none),
                  onSubmitted: (_) => _send(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send_rounded, color: _rose),
              onPressed: () => _send(),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isMe;
  final bool isHarana;
  final bool showSeen;
  const _MessageBubble({required this.text, required this.isMe, this.isHarana = false, this.showSeen = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Align(
            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isHarana ? _yellow : (isMe ? _rose : Colors.white),
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(20),
                  bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(0),
                ),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
              ),
              child: Text(
                text,
                style: TextStyle(color: (isMe || isHarana) ? Colors.white : _dark, fontSize: 15),
              ),
            ),
          ),
          if (showSeen)
            const Padding(
              padding: EdgeInsets.only(top: 4, right: 4),
              child: Text("Seen", style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}
