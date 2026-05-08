// lib/screens/access_logs/access_logs_view.dart
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/app_widgets.dart';
import 'access_logs_controller.dart';

class AccessLogsView extends StatelessWidget {
  final AccessLogsController controller;

  const AccessLogsView({super.key, required this.controller});

  static const _statuses = ['', 'granted', 'denied', 'ignored'];
  static const _statusLabels = ['Tous', 'Accordé', 'Refusé', 'Ignoré'];
  static const _directions = ['', 'entry', 'exit', 'unknown'];
  static const _directionLabels = ['Toutes', 'Entrée', 'Sortie', 'Inconnu'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: controller.loading
                ? const LoadingWidget()
                : controller.error != null
                    ? ErrorWidget2(message: controller.error!, onRetry: controller.load)
                    : controller.logs.isEmpty
                        ? const EmptyState(title: 'Aucun log d\'accès', icon: Icons.history_outlined)
                        : Column(
                            children: [
                              Expanded(
                                child: ListView.separated(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: controller.logs.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                                  itemBuilder: (ctx, i) => _LogCard(log: controller.logs[i]),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: PaginationBar(
                                  currentPage: controller.page,
                                  totalPages: controller.totalPages,
                                  total: controller.total,
                                  onPageChanged: (p) => controller.load(newPage: p),
                                ),
                              ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Historique d\'accès',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
          const Text('Enregistrements des scans RFID',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 12),
          AppSearchField(
            hint: 'Filtrer par UID...',
            initialValue: controller.uidFilter,
            onChanged: (v) => controller.setUidFilter(v),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...List.generate(_statuses.length, (i) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(_statusLabels[i], style: const TextStyle(fontSize: 11)),
                    selected: controller.statusFilter == _statuses[i],
                    onSelected: (_) => controller.setStatusFilter(_statuses[i]),
                    backgroundColor: AppTheme.bgDark,
                    selectedColor: AppTheme.primary.withOpacity(0.2),
                    checkmarkColor: AppTheme.primary,
                    side: BorderSide(color: controller.statusFilter == _statuses[i] ? AppTheme.primary : AppTheme.border),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                )),
                const SizedBox(width: 8),
                const Text('|', style: TextStyle(color: AppTheme.border)),
                const SizedBox(width: 8),
                ...List.generate(_directions.length, (i) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(_directionLabels[i], style: const TextStyle(fontSize: 11)),
                    selected: controller.directionFilter == _directions[i],
                    onSelected: (_) => controller.setDirectionFilter(_directions[i]),
                    backgroundColor: AppTheme.bgDark,
                    selectedColor: AppTheme.accent.withOpacity(0.2),
                    checkmarkColor: AppTheme.accent,
                    side: BorderSide(color: controller.directionFilter == _directions[i] ? AppTheme.accent : AppTheme.border),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  final AccessLog log;
  const _LogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(
            image: log.authorizedUser?.profileImage,
            initials: log.authorizedUser?.firstName.isNotEmpty == true ? log.authorizedUser!.firstName[0] : '?',
            size: 44,
            borderRadius: 12,
            borderColor: log.accessStatus == 'granted' ? AppTheme.success.withOpacity(0.5) : AppTheme.danger.withOpacity(0.5),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      log.authorizedUser?.fullName ?? log.uidScanned,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13),
                    ),
                    Text(
                      formatRelative(log.scannedAt),
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    StatusBadge(status: log.accessStatus, label: _statusLabel(log.accessStatus)),
                    if (log.accessDirection != null)
                      _DirectionChip(direction: log.accessDirection!),
                    if (log.doorOpened)
                      _Chip(label: '🚪 Ouvert', color: AppTheme.success),
                  ],
                ),
                if (log.reason != null) ...[
                  const SizedBox(height: 6),
                  Text(log.reason!,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                ],
                const SizedBox(height: 4),
                Text('Appareil: ${log.device?.deviceName ?? "#${log.deviceId}"}',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String s) {
    const map = {'granted': 'Accordé', 'denied': 'Refusé', 'ignored': 'Ignoré'};
    return map[s] ?? s;
  }
}

class _DirectionChip extends StatelessWidget {
  final String direction;
  const _DirectionChip({required this.direction});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    String label;
    Color color;
    switch (direction) {
      case 'entry':
        icon = Icons.login_rounded;
        label = 'Entrée';
        color = AppTheme.info;
        break;
      case 'exit':
        icon = Icons.logout_rounded;
        label = 'Sortie';
        color = AppTheme.warning;
        break;
      default:
        icon = Icons.help_outline;
        label = 'Inconnu';
        color = AppTheme.textMuted;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11)),
    );
  }
}
