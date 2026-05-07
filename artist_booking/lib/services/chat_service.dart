import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _chatIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Stream<List<Map<String, dynamic>>> streamUsersByRole(String role) {
    return _db
        .collection('users')
        .where('role', isEqualTo: role)
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            return {...data, 'uid': d.id};
          }).toList(),
        );
  }

  Future<String> createOrGetChat({
    required String otherUid,
    required String otherName,
    required String otherRole,
  }) async {
    final me = _auth.currentUser;
    if (me == null) throw Exception('Not signed in');

    final chatId = _chatIdFor(me.uid, otherUid);
    final chatRef = _db.collection('chats').doc(chatId);
    final snap = await chatRef.get();

    if (!snap.exists) {
      final myDoc = await _db.collection('users').doc(me.uid).get();
      final myData = myDoc.data() ?? {};
      final myName = (myData['stageName'] as String?)?.trim().isNotEmpty == true
          ? myData['stageName']
          : (myData['orgName'] as String?)?.trim().isNotEmpty == true
          ? myData['orgName']
          : myData['name'] ?? 'User';

      await chatRef.set({
        'participants': [me.uid, otherUid],
        'participantNames': {me.uid: myName, otherUid: otherName},
        'participantRoles': {
          me.uid: myData['role'] ?? '',
          otherUid: otherRole,
        },
        'lastMessage': '',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return chatId;
  }

  Stream<List<Map<String, dynamic>>> streamMessages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            return {...data, 'id': d.id};
          }).toList(),
        );
  }

  Future<void> sendMessage(String chatId, String text) async {
    final me = _auth.currentUser;
    if (me == null) throw Exception('Not signed in');
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final batch = _db.batch();
    final msgRef = _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc();

    batch.set(msgRef, {
      'text': trimmed,
      'senderId': me.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(_db.collection('chats').doc(chatId), {
      'lastMessage': trimmed,
      'lastMessageAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Stream<List<Map<String, dynamic>>> streamMyChats() {
    final me = _auth.currentUser;
    if (me == null) return const Stream.empty();
    return _db
        .collection('chats')
        .where('participants', arrayContains: me.uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            return {...data, 'id': d.id};
          }).toList(),
        );
  }
}
