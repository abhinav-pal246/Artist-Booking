import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../role_selection_screen.dart';

class ArtistHome extends StatelessWidget {
  const ArtistHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artist Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: const Center(child: Text('Welcome, Artist!')),
    );
  }
}
