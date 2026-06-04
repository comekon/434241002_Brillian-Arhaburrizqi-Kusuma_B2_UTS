import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/notification_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/ticket.dart';
import '../../widgets/ticket_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      context.read<TicketProvider>().loadStatistics(
        role: authProvider.user?.role,
        userId: authProvider.user?.id,
      );
      context.read<TicketProvider>().loadTickets(
        role: authProvider.user?.role,
        userId: authProvider.user?.id,
      );
      context.read<NotificationProvider>().loadNotifications(
        authProvider.user?.id ?? '',
      );
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    context.read<AuthProvider>().user;

    final screens = [
      const _DashboardHomeTab(),
      const _TicketsTab(),
      const _HistoryTab(),
      const _ProfileTab(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_num_outlined),
            selectedIcon: Icon(Icons.confirmation_num),
            label: 'Tickets',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.pushNamed(context, '/create-ticket');
              },
              icon: const Icon(Icons.add),
              label: const Text('New Ticket'),
            )
          : null,
    );
  }
}

class _DashboardHomeTab extends StatelessWidget {
  const _DashboardHomeTab();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.read<AuthProvider>().user;
    final ticketProvider = context.watch<TicketProvider>();
    final notificationProvider = context.watch<NotificationProvider>();
    final stats = ticketProvider.statistics;
    final textMutedColor = isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            // Welcome header — sky blue bento (colorIndex 4)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: isDark
                  ? BoxDecoration(
                      color: AppTheme.darkSurface,
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
                    )
                  : AppTheme.bentoBox(isDark: false, colorIndex: 4),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: isDark ? AppTheme.darkSurfaceAlt : AppTheme.surface,
                    child: Icon(
                      Icons.person,
                      color: isDark ? AppTheme.lime : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(
                            fontSize: 14,
                            color: textMutedColor,
                          ),
                        ),
                        Text(
                          user?.fullName ?? 'User',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/notifications'),
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: isDark
                                ? BoxDecoration(
                                    color: AppTheme.darkSurfaceAlt,
                                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                                    border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
                                  )
                                : AppTheme.bentoBox(isDark: false, colorIndex: 2, shadow: false),
                            child: Icon(
                              Icons.notifications_outlined,
                              color: isDark ? AppTheme.darkTextPrimary : null,
                            ),
                          ),
                          if (notificationProvider.unreadCount > 0)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppTheme.errorColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isDark ? AppTheme.darkSurfaceAlt : AppTheme.mint,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Statistics Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatisticsGrid(stats, isDark),
            const SizedBox(height: 24),
            Text(
              'Recent Tickets',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (ticketProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (ticketProvider.tickets.isEmpty)
              _buildEmptyState(context, isDark)
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: ticketProvider.tickets.take(5).length,
                itemBuilder: (context, index) {
                  return TicketCard(
                    ticket: ticketProvider.tickets[index],
                    colorIndex: index,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/ticket-detail',
                        arguments: ticketProvider.tickets[index].id,
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsGrid(Map<String, int> stats, bool isDark) {
    final total = stats['total'] ?? 0;
    final open = stats['open'] ?? 0;
    final inProgress = stats['inProgress'] ?? 0;
    final resolved = stats['resolved'] ?? 0;

    // Stat cards: skyBlue(4), coral(3), peach(6), mint(2)
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Total Tickets',
                value: total.toString(),
                icon: Icons.confirmation_num,
                accentColor: const Color(0xFF4A90D9),
                isDark: isDark,
                colorIndex: 4,
                accentIndex: 0, // periwinkle
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Open',
                value: open.toString(),
                icon: Icons.folder_open,
                accentColor: AppTheme.openColor,
                isDark: isDark,
                colorIndex: 3,
                accentIndex: 1, // coral pink
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'In Progress',
                value: inProgress.toString(),
                icon: Icons.pending_actions,
                accentColor: AppTheme.inProgressColor,
                isDark: isDark,
                colorIndex: 6,
                accentIndex: 2, // lavender
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Resolved',
                value: resolved.toString(),
                icon: Icons.check_circle,
                accentColor: AppTheme.resolvedColor,
                isDark: isDark,
                colorIndex: 2,
                accentIndex: 3, // mint green
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    final textMutedColor = isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.darkSurface,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
            )
          : AppTheme.bentoBox(isDark: false, colorIndex: 9), // sage
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: textMutedColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No tickets yet',
            style: TextStyle(
              fontSize: 16,
              color: textMutedColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first ticket to get started',
            style: TextStyle(
              fontSize: 14,
              color: textMutedColor.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;
  final bool isDark;
  final int colorIndex;
  final int accentIndex;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.isDark,
    required this.colorIndex,
    required this.accentIndex,
  });

  @override
  Widget build(BuildContext context) {
    final textMutedColor = isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary;

    // Darker shade for the icon container in dark mode
    final iconBgColor = isDark
        ? Color.lerp(AppTheme.darkAccentColors[accentIndex % AppTheme.darkAccentColors.length], Colors.black, 0.25)!
        : accentColor;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: isDark
          ? AppTheme.darkAccentBox(accentIndex: accentIndex)
          : AppTheme.bentoBox(isDark: false, colorIndex: colorIndex),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            ),
            child: Icon(icon, color: isDark ? Colors.black : Colors.white, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.black : accentColor,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.black : textMutedColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketsTab extends StatefulWidget {
  const _TicketsTab();

  @override
  State<_TicketsTab> createState() => _TicketsTabState();
}

class _TicketsTabState extends State<_TicketsTab> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              // Search bar in a bento box (colorIndex 5 = lemon)
              decoration: isDark
                  ? BoxDecoration(
                      color: AppTheme.darkSurfaceAlt,
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
                    )
                  : AppTheme.bentoBox(isDark: false, colorIndex: 5),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search tickets...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      context.read<TicketProvider>().setSearchQuery('');
                      _searchController.clear();
                    },
                  ),
                  filled: true,
                  fillColor: AppTheme.bentoColor(5, isDark),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: (value) {
                  context.read<TicketProvider>().setSearchQuery(value);
                },
              ),
            ),
          ),
          _buildFilterChips(context),
          Expanded(
            child: Consumer<TicketProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.tickets.isEmpty) {
                  return _buildEmptyState(context);
                }

                return RefreshIndicator(
                  onRefresh: () => provider.loadTickets(
                    role: context.read<AuthProvider>().user?.role,
                    userId: context.read<AuthProvider>().user?.id,
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.tickets.length,
                    itemBuilder: (context, index) {
                      return TicketCard(
                        ticket: provider.tickets[index],
                        colorIndex: index,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/ticket-detail',
                            arguments: provider.tickets[index].id,
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    final provider = context.watch<TicketProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFFE0E0E0) : AppTheme.black;
    final unselectedBg = isDark ? AppTheme.darkSurfaceAlt : AppTheme.surface;
    final unselectedText = isDark ? const Color(0xFFE0E0E0) : AppTheme.textPrimary;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildBentoChip(
            label: 'All',
            isSelected: provider.filterStatus == null,
            selectedColor: isDark ? const Color(0xFFF5C542) : AppTheme.black,
            isDark: isDark,
            borderColor: borderColor,
            unselectedBg: unselectedBg,
            unselectedText: unselectedText,
            onTap: () => provider.clearFilter(),
          ),
          const SizedBox(width: 8),
          ...TicketStatus.values.map((status) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _buildBentoChip(
                label: status.label,
                isSelected: provider.filterStatus == status,
                selectedColor: status.color,
                isDark: isDark,
                borderColor: borderColor,
                unselectedBg: unselectedBg,
                unselectedText: unselectedText,
                onTap: () => provider.setFilterStatus(
                  provider.filterStatus == status ? null : status,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBentoChip({
    required String label,
    required bool isSelected,
    required Color selectedColor,
    required bool isDark,
    required Color borderColor,
    required Color unselectedBg,
    required Color unselectedText,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : unselectedBg,
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          border: Border.all(
            color: isSelected ? selectedColor : borderColor,
            width: AppTheme.borderWidth,
          ),
          boxShadow: isSelected
              ? (isDark ? [] : AppTheme.stickerShadow)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? (isDark ? AppTheme.black : Colors.white) : unselectedText,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textMutedColor = isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary;

    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        decoration: isDark
            ? BoxDecoration(
                color: AppTheme.darkSurface,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
              )
            : AppTheme.bentoBox(isDark: false, colorIndex: 9), // sage
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: textMutedColor.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No tickets found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textMutedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tickets = context.watch<TicketProvider>().tickets;
    final resolvedTickets = tickets.where((t) =>
      t.status == TicketStatus.resolved || t.status == TicketStatus.closed
    ).toList();
    final textMutedColor = isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              // History tab header: mint bento (colorIndex 2)
              decoration: isDark
                  ? BoxDecoration(
                      color: AppTheme.darkSurface,
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
                    )
                  : AppTheme.bentoBox(isDark: false, colorIndex: 2),
              child: Row(
                children: [
                  Icon(Icons.history, color: AppTheme.resolvedColor),
                  const SizedBox(width: 12),
                  Text(
                    'Ticket History',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: resolvedTickets.isEmpty
                ? Center(
                    child: Container(
                      margin: const EdgeInsets.all(32),
                      padding: const EdgeInsets.all(32),
                      // Empty states: sage color (colorIndex 9)
                      decoration: isDark
                          ? BoxDecoration(
                              color: AppTheme.darkSurface,
                              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
                            )
                          : AppTheme.bentoBox(isDark: false, colorIndex: 9),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history_toggle_off_outlined,
                            size: 64,
                            color: textMutedColor.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No resolved tickets yet',
                            style: TextStyle(
                              color: textMutedColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: resolvedTickets.length,
                    itemBuilder: (context, index) {
                      return TicketCard(
                        ticket: resolvedTickets[index],
                        colorIndex: index + 2,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/ticket-detail',
                            arguments: resolvedTickets[index].id,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.read<AuthProvider>().user;
    final themeProvider = context.watch<ThemeProvider>();
    final textMutedColor = isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Profile header: sky blue bento (colorIndex 4)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: isDark
                  ? BoxDecoration(
                      color: AppTheme.darkSurface,
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
                    )
                  : AppTheme.bentoBox(isDark: false, colorIndex: 4),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: isDark ? AppTheme.darkSurfaceAlt : AppTheme.surface,
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: isDark ? AppTheme.lime : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.fullName ?? 'User',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle(context, 'Preferences', textMutedColor),
            _buildSettingsCard([
              _buildThemeTile(context, themeProvider),
            ], isDark, 6), // peach
            const SizedBox(height: 16),
            _buildSectionTitle(context, 'Account', textMutedColor),
            _buildSettingsCard([
              _buildListTile(
                icon: Icons.person_outline,
                title: 'Edit Profile',
                onTap: () => Navigator.pushNamed(context, '/edit-profile'),
              ),
              _buildListTile(
                icon: Icons.lock_outline,
                title: 'Change Password',
                onTap: () => Navigator.pushNamed(context, '/change-password'),
              ),
              _buildListTile(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                onTap: () => Navigator.pushNamed(context, '/notifications'),
              ),
            ], isDark, 1), // cream
            const SizedBox(height: 16),
            _buildSectionTitle(context, 'Support', textMutedColor),
            _buildSettingsCard([
              _buildListTile(
                icon: Icons.help_outline,
                title: 'Help Center',
                onTap: () => Navigator.pushNamed(context, '/about'),
              ),
              _buildListTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                onTap: () => Navigator.pushNamed(context, '/about'),
              ),
              _buildListTile(
                icon: Icons.info_outline,
                title: 'About',
                subtitle: 'Version 1.0.0',
                onTap: () => Navigator.pushNamed(context, '/about'),
              ),
            ], isDark, 7), // lavender
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

  Widget _buildSettingsCard(List<Widget> children, bool isDark, int colorIndex) {
    return Container(
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.darkSurface,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
            )
          : AppTheme.bentoBox(isDark: false, colorIndex: colorIndex),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildThemeTile(BuildContext context, themeProvider) {
    return ListTile(
      leading: const Icon(Icons.dark_mode_outlined),
      title: const Text('Dark Mode'),
      trailing: Switch(
        value: themeProvider.isDarkMode,
        onChanged: (_) => themeProvider.toggleTheme(),
      ),
    );
  }
}
