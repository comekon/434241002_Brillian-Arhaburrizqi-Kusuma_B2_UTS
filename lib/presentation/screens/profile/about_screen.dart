import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: isDark
                  ? BoxDecoration(
                      color: AppTheme.darkSurface,
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(
                        color: const Color(0xFF2A2A2A),
                        width: 1.5,
                      ),
                    )
                  : AppTheme.bentoBox(isDark: isDark, colorIndex: 0),
              child: Column(
                children: [
                  // Icon container — dark mode: dark surface with subtle lemon tint
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: isDark
                        ? BoxDecoration(
                            color: AppTheme.darkLemon,
                            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                            border: Border.all(
                              color: const Color(0xFF2A2A2A),
                              width: 1.5,
                            ),
                          )
                        : AppTheme.bentoBox(isDark: isDark, colorIndex: 5),
                    child: const Icon(
                      Icons.confirmation_num_rounded,
                      size: 64,
                      color: AppTheme.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'E-Ticketing Helpdesk',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.dkLemon : AppTheme.lime,
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(
                        color: isDark ? const Color(0xFF2A2A2A) : AppTheme.black,
                        width: isDark ? 1.5 : AppTheme.borderWidth,
                      ),
                    ),
                    child: const Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        color: AppTheme.black,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              context,
              isDark,
              icon: Icons.info_outline,
              title: 'About',
              colorIndex: 1,
              child: Text(
                'E-Ticketing Helpdesk adalah aplikasi pengelolaan tiket bantuan untuk memfasilitasi '
                'pelaporan dan penyelesaian masalah teknis. Dibuat sebagai tugas UTS.',
                style: TextStyle(color: colorScheme.onSurfaceVariant, height: 1.5),
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              context,
              isDark,
              icon: Icons.code,
              title: 'Built with Flutter & Dart',
              colorIndex: 2,
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              context,
              isDark,
              icon: Icons.school,
              title: 'Universitas Airlangga',
              colorIndex: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String title,
    required int colorIndex,
    Widget? child,
  }) {
    return Container(
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.bentoColor(colorIndex, true),
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(
                color: const Color(0xFF2A2A2A),
                width: 1.5,
              ),
            )
          : AppTheme.bentoBox(isDark: isDark, colorIndex: colorIndex),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child ??
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon),
              title: Text(title),
            ),
      ),
    );
  }
}
