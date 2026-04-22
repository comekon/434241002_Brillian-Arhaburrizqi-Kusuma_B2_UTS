import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 32),
            Icon(Icons.confirmation_num_rounded, size: 80, color: colorScheme.primary),
            const SizedBox(height: 16),
            Text('E-Ticketing Helpdesk', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Version 1.0.0', style: TextStyle(color: colorScheme.onSurfaceVariant)),
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('About', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text(
                      'E-Ticketing Helpdesk adalah aplikasi pengelolaan tiket bantuan untuk memfasilitasi '
                      'pelaporan dan penyelesaian masalah teknis. Dibuat sebagai tugas UTS.',
                      style: TextStyle(color: colorScheme.onSurfaceVariant, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.code),
                title: const Text('Built with'),
                subtitle: const Text('Flutter & Dart'),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.school),
                title: const Text('Universitas'),
                subtitle: const Text('Universitas Airlangga'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
