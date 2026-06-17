import 'package:flutter/material.dart';

import 'api.dart';
import 'reorder_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onLogout});

  final VoidCallback onLogout;

  void _open(BuildContext context, String strategy) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReorderScreen(strategy: strategy)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reorder Demo'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Api.instance.logout();
              onLogout();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton.icon(
              icon: const Icon(Icons.swap_vert),
              label: const Text('Reorder by shifting'),
              onPressed: () => _open(context, 'shift'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.tag),
              label: const Text('Reorder by position'),
              onPressed: () => _open(context, 'position'),
            ),
          ],
        ),
      ),
    );
  }
}
