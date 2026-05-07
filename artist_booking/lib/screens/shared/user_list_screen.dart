import 'package:flutter/material.dart';
import '../../services/chat_service.dart';
import 'profile_detail_screen.dart';

class UserListScreen extends StatelessWidget {
  final String role;
  const UserListScreen({super.key, required this.role});

  String _displayName(Map<String, dynamic> u) {
    if (role == 'artist') {
      final stage = (u['stageName'] as String?)?.trim();
      if (stage != null && stage.isNotEmpty) return stage;
    } else {
      final org = (u['orgName'] as String?)?.trim();
      if (org != null && org.isNotEmpty) return org;
    }
    return (u['name'] as String?) ?? 'Unnamed';
  }

  String _subtitle(Map<String, dynamic> u) {
    final pieces = <String>[];
    if (role == 'artist') {
      final cat = (u['category'] as String?)?.trim();
      if (cat != null && cat.isNotEmpty) pieces.add(cat);
    } else {
      final type = (u['orgType'] as String?)?.trim();
      if (type != null && type.isNotEmpty) pieces.add(type);
    }
    final city = (u['city'] as String?)?.trim();
    if (city != null && city.isNotEmpty) pieces.add(city);
    return pieces.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final chat = ChatService();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: chat.streamUsersByRole(role),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('Error: ${snap.error}'));
        }
        final users = snap.data ?? [];
        if (users.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                role == 'artist'
                    ? 'No artists yet. Check back later.'
                    : 'No organizers yet. Check back later.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: users.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final u = users[i];
            final name = _displayName(u);
            final sub = _subtitle(u);
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: CircleAvatar(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: sub.isEmpty
                    ? null
                    : Text(
                        sub,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                trailing: Icon(
                  Icons.chevron_right,
                  color: Colors.grey.shade500,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfileDetailScreen(profile: u),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
