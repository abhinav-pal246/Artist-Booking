import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/chat_service.dart';
import 'chat_screen.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  String _otherName(Map<String, dynamic> chat, String myUid) {
    final names = (chat['participantNames'] as Map?) ?? {};
    final participants = (chat['participants'] as List?) ?? [];
    final other = participants.firstWhere(
      (p) => p != myUid,
      orElse: () => null,
    );
    if (other == null) return 'Unknown';
    return names[other]?.toString() ?? 'Unknown';
  }

  String _otherUid(Map<String, dynamic> chat, String myUid) {
    final participants = (chat['participants'] as List?) ?? [];
    return participants.firstWhere((p) => p != myUid, orElse: () => '');
  }

  String _formatTime(Timestamp? ts) {
    if (ts == null) return '';
    final dt = ts.toDate();
    final now = DateTime.now();
    final sameDay =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    if (sameDay) {
      final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final m = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return '$h:$m $ampm';
    }
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final chat = ChatService();
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: chat.streamMyChats(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error: ${snap.error}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            );
          }
          final chats = snap.data ?? [];
          if (chats.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No messages yet.\nTap a profile and start a conversation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final c = chats[i];
              final name = _otherName(c, myUid);
              final last = c['lastMessage']?.toString() ?? '';
              final ts = c['lastMessageAt'] as Timestamp?;
              final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  child: Text(
                    initial,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  last.isEmpty ? 'No messages yet' : last,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                trailing: Text(
                  _formatTime(ts),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                onTap: () {
                  // Read other uid is captured for completeness; not used inside ChatScreen.
                  _otherUid(c, myUid);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ChatScreen(chatId: c['id'], otherName: name),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
