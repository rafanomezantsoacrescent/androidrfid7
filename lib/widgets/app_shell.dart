// lib/widgets/app_shell.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/models.dart';
import '../services/auth_provider.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/authorized_users/authorized_users_screen.dart';
import '../screens/rfid_cards/rfid_cards_screen.dart';
import '../screens/assignments/assignments_screen.dart';
import '../screens/devices/devices_screen.dart';
import '../screens/access_logs/access_logs_screen.dart';
import 'app_widgets.dart';

// ✅ AppRole est maintenant importé depuis models/models.dart

class AppShell extends StatefulWidget {
  final AppRole role;
  const AppShell({super.key, required this.role});

  // Permet de trouver l'état de l'AppShell depuis n'importe où
  static AppShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<AppShellState>();

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void setIndex(int index) {
    setState(() => _selectedIndex = index);
  }

  List<_NavItem> get _navItems {
    if (widget.role == AppRole.admin) {
      return [
        _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard', screen: const DashboardScreen()),
        _NavItem(icon: Icons.people_rounded, label: 'Utilisateurs', screen: const AuthorizedUsersScreen()),
        _NavItem(icon: Icons.credit_card_rounded, label: 'Cartes RFID', screen: const RfidCardsScreen()),
        _NavItem(icon: Icons.link_rounded, label: 'Affectations', screen: const AssignmentsScreen()),
        _NavItem(icon: Icons.router_rounded, label: 'Appareils', screen: const DevicesScreen()),
        _NavItem(icon: Icons.history_rounded, label: 'Logs d\'accès', screen: const AccessLogsScreen()),
      ];
    } else {
      return [
        _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard', screen: const DashboardScreen()),
        _NavItem(icon: Icons.history_rounded, label: 'Logs d\'accès', screen: const AccessLogsScreen()),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 800;
    return isWide ? _buildWideLayout() : _buildNarrowLayout();
  }

  Widget _buildWideLayout() {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(child: _navItems[_selectedIndex].screen),
        ],
      ),
    );
  }

  Widget _buildNarrowLayout() {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text(_navItems[_selectedIndex].label),
        actions: const [_ProfileButton()],
      ),
      body: _navItems[_selectedIndex].screen,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: setIndex,
        backgroundColor: AppTheme.bgCard,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textMuted,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: _navItems
            .map((e) => BottomNavigationBarItem(icon: Icon(e.icon), label: e.label))
            .toList(),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(right: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.accent]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.lock_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('RFID Door', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 16)),
                    Text('Platform', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _navItems.length,
              itemBuilder: (ctx, i) {
                final item = _navItems[i];
                final selected = i == _selectedIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setIndex(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? AppTheme.primary.withOpacity(0.12) : null,
                          borderRadius: BorderRadius.circular(10),
                          border: selected ? Border.all(color: AppTheme.primary.withOpacity(0.3)) : null,
                        ),
                        child: Row(
                          children: [
                            Icon(item.icon, color: selected ? AppTheme.primary : AppTheme.textMuted, size: 20),
                            const SizedBox(width: 12),
                            Text(item.label, style: TextStyle(color: selected ? AppTheme.primary : AppTheme.textSecondary, fontWeight: selected ? FontWeight.w600 : FontWeight.w400, fontSize: 14)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          const _SidebarUserSection(),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final Widget screen;
  const _NavItem({required this.icon, required this.label, required this.screen});
}

class _SidebarUserSection extends StatelessWidget {
  const _SidebarUserSection();
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          AppAvatar(image: user?.profileImage, initials: user?.firstName.isNotEmpty == true ? user!.firstName[0] : '?', size: 38, borderRadius: 10),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.fullName ?? '', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 13), overflow: TextOverflow.ellipsis),
                Text(user?.roleName ?? '', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.logout_rounded, size: 18), color: AppTheme.textMuted, onPressed: () => auth.logout()),
        ],
      ),
    );
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton();
  @override
  Widget build(BuildContext context) {
    return IconButton(icon: const Icon(Icons.logout_rounded), onPressed: () => context.read<AuthProvider>().logout());
  }
}
