import 'package:flutter/material.dart';
import '../../services/chat_service.dart';
import 'chat_screen.dart';

class ProfileDetailScreen extends StatelessWidget {
  final Map<String, dynamic> profile;
  const ProfileDetailScreen({super.key, required this.profile});

  bool get _isArtist => profile['role'] == 'artist';

  String get _displayName {
    if (_isArtist) {
      final stage = (profile['stageName'] as String?)?.trim();
      if (stage != null && stage.isNotEmpty) return stage;
    } else {
      final org = (profile['orgName'] as String?)?.trim();
      if (org != null && org.isNotEmpty) return org;
    }
    return (profile['name'] as String?) ?? 'Unnamed';
  }

  Future<void> _openChat(BuildContext context) async {
    final chat = ChatService();
    final scaffold = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final chatId = await chat.createOrGetChat(
        otherUid: profile['uid'],
        otherName: _displayName,
        otherRole: profile['role'] ?? '',
      );
      navigator.push(
        MaterialPageRoute(
          builder: (_) =>
              ChatScreen(chatId: chatId, otherName: _displayName),
        ),
      );
    } catch (e) {
      scaffold.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Widget _row(IconData icon, String label, String? value) {
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = _displayName.isNotEmpty
        ? _displayName[0].toUpperCase()
        : '?';

    final detailRows = <Widget>[];
    if (_isArtist) {
      detailRows.add(_row(Icons.category, 'Category', profile['category']));
      final rate = profile['baseRate'];
      detailRows.add(
        _row(
          Icons.currency_rupee,
          'Base rate per event',
          rate == null ? null : rate.toString(),
        ),
      );
      detailRows.add(_row(Icons.location_city, 'City', profile['city']));
      detailRows.add(_row(Icons.info_outline, 'Bio', profile['bio']));
      detailRows.add(_row(Icons.camera_alt, 'Instagram', profile['instagram']));
      detailRows.add(
        _row(Icons.play_circle_fill, 'YouTube', profile['youtube']),
      );
    } else {
      detailRows.add(_row(Icons.event, 'Type', profile['orgType']));
      detailRows.add(_row(Icons.location_city, 'City', profile['city']));
      detailRows.add(_row(Icons.info_outline, 'Bio', profile['bio']));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _displayName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isArtist ? 'Artist' : 'Organizer',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ...detailRows,
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openChat(context),
                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                label: const Text('Message for booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
