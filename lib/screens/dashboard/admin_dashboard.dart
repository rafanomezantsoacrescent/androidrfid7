// lib/screens/dashboard/admin_dashboard.dart
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/app_widgets.dart';

class AdminDashboard extends StatelessWidget {
  final DashboardStats? stats;
  final List<AccessLog> recentLogs;
  final String userName;
  final String? userProfileImage;
  final Future<void> Function() onRefresh;
  final Function(int) onNavigate;

  const AdminDashboard({
    super.key,
    required this.stats,
    required this.recentLogs,
    required this.userName,
    this.userProfileImage,
    required this.onRefresh,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppTheme.primary,
      child: CustomScrollView(
        slivers: [
          _buildHeader(),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildQuickActions(context),
                  const _SectionTitle(title: 'Activité du jour'),
                  const SizedBox(height: 12),
                  _buildKpiRow(),
                  const SizedBox(height: 24),
                  const _SectionTitle(title: 'État métier'),
                  const SizedBox(height: 12),
                  _buildBusinessGrid(),
                  const SizedBox(height: 24),
                  _buildRecentLogs(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SliverAppBar(
      floating: true,
      pinned: true,
      backgroundColor: AppTheme.bgDark,
      elevation: 0,
      expandedHeight: 140,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          padding: const EdgeInsets.fromLTRB(16, 60, 16, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Dashboard Admin', 
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                    Text('Bienvenue $userName 👋',
                      style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              AppAvatar(
                image: userProfileImage,
                initials: userName.isNotEmpty ? userName[0] : '?',
                size: 48,
                borderRadius: 14,
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: onRefresh),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _actionBtn('Utilisateurs', Icons.person_add_rounded, AppTheme.primary, () => onNavigate(1)),
              const SizedBox(width: 10),
              _actionBtn('Cartes', Icons.credit_card_rounded, null, () => onNavigate(2)),
              const SizedBox(width: 10),
              _actionBtn('Affectations', Icons.link_rounded, null, () => onNavigate(3)),
              const SizedBox(width: 10),
              _actionBtn('Appareils', Icons.router_rounded, null, () => onNavigate(4)),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _actionBtn(String label, IconData icon, Color? color, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppTheme.bgCard,
        foregroundColor: color == null ? AppTheme.textPrimary : Colors.white,
        side: color == null ? const BorderSide(color: AppTheme.border) : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildKpiRow() {
    final s = stats ?? DashboardStats.mock();
    return Row(
      children: [
        Expanded(child: _metricCard('Accordés', s.todayGranted, AppTheme.success)),
        const SizedBox(width: 12),
        Expanded(child: _metricCard('Refusés', s.todayDenied, AppTheme.danger)),
        const SizedBox(width: 12),
        Expanded(child: _metricCard('Total', s.todayAccess, AppTheme.primary)),
      ],
    );
  }

  Widget _metricCard(String label, int value, Color color) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      borderColor: color.withOpacity(0.2),
      child: Column(
        children: [
          FittedBox(child: Text(value.toString(), style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w800))),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildBusinessGrid() {
    final s = stats ?? DashboardStats.mock();
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        KpiCard(label: 'Utilisateurs actifs', value: s.activeUsers.toString(), icon: Icons.people_rounded, color: AppTheme.primary),
        KpiCard(label: 'Affectations', value: s.activeAssignments.toString(), icon: Icons.link_rounded, color: AppTheme.accent),
        KpiCard(label: 'Cartes dispos', value: (s.totalRfidCards - s.assignedCards).toString(), icon: Icons.credit_card_rounded, color: AppTheme.success),
        KpiCard(label: 'Appareils actifs', value: s.activeDevices.toString(), icon: Icons.router_rounded, color: AppTheme.warning),
      ],
    );
  }

  Widget _buildRecentLogs() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _SectionTitle(title: 'Derniers accès'),
            TextButton(onPressed: () => onNavigate(5), child: const Text('Voir tout')),
          ],
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: recentLogs.isEmpty 
            ? const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('Aucun log récent')))
            : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentLogs.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (ctx, i) {
                  final log = recentLogs[i];
                  return ListTile(
                    dense: true,
                    leading: AppAvatar(
                      image: log.authorizedUser?.profileImage,
                      initials: log.authorizedUser?.firstName.isNotEmpty == true ? log.authorizedUser!.firstName[0] : '?',
                      size: 36,
                      borderRadius: 10,
                      borderColor: log.accessStatus == 'granted' ? AppTheme.success.withOpacity(0.5) : AppTheme.danger.withOpacity(0.5),
                    ),
                    title: Text(log.authorizedUser?.fullName ?? log.uidScanned, 
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    subtitle: Text(log.reason ?? (log.accessStatus == 'granted' ? 'Accès autorisé' : 'Accès refusé'), 
                        style: const TextStyle(fontSize: 11)),
                    trailing: Text(formatRelative(log.scannedAt), 
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                  );
                },
              ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) {
    return Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w700));
  }
}
