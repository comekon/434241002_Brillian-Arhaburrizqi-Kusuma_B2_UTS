import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final textMutedColor =
        isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Header card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: isDark
                    ? BoxDecoration(
                        color: AppTheme.darkSurface,
                        borderRadius:
                            BorderRadius.circular(AppTheme.borderRadius),
                        border: Border.all(
                            color: const Color(0xFF2A2A2A), width: 1.5),
                      )
                    : AppTheme.bentoBox(isDark: false, colorIndex: 6),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: isDark
                          ? BoxDecoration(
                              color: AppTheme.darkSurfaceAlt,
                              borderRadius: BorderRadius.circular(
                                  AppTheme.borderRadius),
                              border: Border.all(
                                  color: const Color(0xFF2A2A2A), width: 1.5),
                            )
                          : AppTheme.bentoBox(isDark: false, colorIndex: 5),
                      child: Icon(
                        Icons.settings_rounded,
                        size: 56,
                        color: isDark ? AppTheme.lime : AppTheme.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Settings',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kelola tampilan & preferensi aplikasi',
                      style: TextStyle(color: textMutedColor, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // === Appearance ===
              _buildSectionTitle(context, 'Appearance', textMutedColor),
              _buildSettingsCard(
                context,
                isDark,
                colorIndex: 4, // sky blue
                children: [
                  _buildThemeModeTile(
                    context,
                    icon: Icons.light_mode_outlined,
                    title: 'Light Mode',
                    isSelected: themeProvider.isLightMode,
                    onTap: () =>
                        themeProvider.setThemeMode(ThemeMode.light),
                  ),
                  _divider(isDark),
                  _buildThemeModeTile(
                    context,
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    isSelected: themeProvider.isDarkMode,
                    onTap: () => themeProvider.setThemeMode(ThemeMode.dark),
                  ),
                  _divider(isDark),
                  _buildThemeModeTile(
                    context,
                    icon: Icons.brightness_auto_outlined,
                    title: 'System Default',
                    isSelected: themeProvider.isSystemMode,
                    onTap: () =>
                        themeProvider.setThemeMode(ThemeMode.system),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Mode saat ini: ${_currentModeLabel(themeProvider.themeMode)}',
                  style: TextStyle(color: textMutedColor, fontSize: 12),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _currentModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  Widget _buildSectionTitle(BuildContext context, String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context,
    bool isDark, {
    required int colorIndex,
    required List<Widget> children,
  }) {
    return Container(
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.darkSurface,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
            )
          : AppTheme.bentoBox(isDark: false, colorIndex: colorIndex),
      child: Column(children: children),
    );
  }

  Widget _divider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 1,
      color: isDark ? const Color(0xFF2A2A2A) : Colors.black.withValues(alpha: 0.08),
    );
  }

  Widget _buildThemeModeTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: AppTheme.lime)
          : Icon(Icons.radio_button_unchecked,
              color: Theme.of(context).colorScheme.onSurfaceVariant),
      onTap: onTap,
    );
  }
}
