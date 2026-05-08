// lib/screens/assignments/assignments_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/app_widgets.dart';
import 'assignments_controller.dart';
import 'assignment_form_sheet.dart';

class AssignmentsView extends StatelessWidget {
  final AssignmentsController controller;

  const AssignmentsView({super.key, required this.controller});

  static const _statuses = ['', 'active', 'expired', 'unassigned', 'revoked'];
  static const _statusLabels = ['Tous', 'Actif', 'Expiré', 'Retiré', 'Révoqué'];

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: controller.loading
                ? const LoadingWidget()
                : controller.error != null
                    ? ErrorWidget2(
                        message: controller.error!,
                        onRetry: () => controller.load(),
                      )
                    : controller.items.isEmpty
                        ? const EmptyState(
                            title: 'Aucune affectation',
                            subtitle: 'Les affectations carte ↔ utilisateur apparaissent ici.',
                            icon: Icons.link_off_rounded,
                          )
                        : Column(
                            children: [
                              Expanded(
                                child: ListView.separated(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: controller.items.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                                  itemBuilder: (ctx, i) => _AssignmentCard(
                                    assignment: controller.items[i],
                                    isAdmin: isAdmin,
                                    onAction: (a, act) => _handleAction(ctx, a, act),
                                  ),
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
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _openCreateForm(context),
              backgroundColor: AppTheme.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Nouvelle affectation', style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Affectations RFID',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
          const Text('Gestion des liaisons carte ↔ utilisateur',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppSearchField(
                  hint: 'Rechercher par utilisateur ou UID...',
                  initialValue: controller.search,
                  onChanged: (v) => controller.setSearch(v),
                ),
              ),
              const SizedBox(width: 8),
              _ScanSearchButton(onScan: (uid) => controller.setSearch(uid)),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_statuses.length, (i) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(_statusLabels[i], style: const TextStyle(fontSize: 12)),
                  selected: controller.statusFilter == _statuses[i],
                  onSelected: (_) => controller.setStatusFilter(_statuses[i]),
                  backgroundColor: AppTheme.bgDark,
                  selectedColor: AppTheme.primary.withOpacity(0.2),
                  checkmarkColor: AppTheme.primary,
                  side: BorderSide(
                    color: controller.statusFilter == _statuses[i] ? AppTheme.primary : AppTheme.border,
                  ),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, RfidAssignment assignment, String action) async {
    String label;
    Color color;
    switch (action) {
      case 'unassign': label = 'Retirer'; color = AppTheme.warning; break;
      case 'revoke': label = 'Révoqué'; color = AppTheme.danger; break;
      case 'expire': label = 'Expirer'; color = AppTheme.warning; break;
      default: return;
    }
    final ok = await showConfirmDialog(
      context,
      title: '$label l\'affectation ?',
      content: 'Cette action est irréversible.',
      confirmLabel: label,
      confirmColor: color,
    );
    if (!ok) return;
    
    final success = await controller.performAction(assignment.id, action);
    if (context.mounted) {
      if (success) {
        showSuccessSnack(context, 'Action effectuée.');
      } else {
        showErrorSnack(context, controller.error ?? 'Une erreur est survenue');
      }
    }
  }

  Future<void> _openCreateForm(BuildContext context) async {
    final result = await AssignmentFormSheet.show(context);
    if (result == true) controller.load();
  }
}

class _ScanSearchButton extends StatefulWidget {
  final Function(String) onScan;
  const _ScanSearchButton({required this.onScan});

  @override
  State<_ScanSearchButton> createState() => _ScanSearchButtonState();
}

class _ScanSearchButtonState extends State<_ScanSearchButton> {
  bool _scanning = false;
  final _api = ApiService();

  Future<void> _scan() async {
    setState(() => _scanning = true);
    try {
      final uid = await _api.scanRfidCard();
      if (uid.isNotEmpty) {
        widget.onScan(uid);
        if (mounted) showSuccessSnack(context, 'Badge scanné : $uid');
      } else {
        if (mounted) showErrorSnack(context, 'Aucun badge détecté.');
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, 'Erreur de scan: $e');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      width: 48,
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: _scanning
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : IconButton(
              icon: const Icon(Icons.sensors, color: AppTheme.primary),
              onPressed: _scan,
              tooltip: 'Filtrer par scan de badge',
            ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final RfidAssignment assignment;
  final bool isAdmin;
  final void Function(RfidAssignment, String) onAction;

  const _AssignmentCard({
    required this.assignment,
    required this.isAdmin,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = assignment.status == 'active';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(
                image: assignment.authorizedUser?.profileImage,
                initials: assignment.authorizedUser?.firstName.isNotEmpty == true
                    ? assignment.authorizedUser!.firstName[0]
                    : '?',
                size: 40,
                borderRadius: 10,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            assignment.authorizedUser?.fullName ?? 'Utilisateur #${assignment.authorizedUserId}',
                            style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(status: assignment.status, label: _statusLabel(assignment.status)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          'Carte: ${assignment.rfidCard?.uid ?? "#${assignment.rfidCardId}"}',
                          style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, fontFamily: 'monospace'),
                        ),
                        if (assignment.rfidCard?.issuedAt != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            '• Émise: ${formatDate(assignment.rfidCard!.issuedAt, withTime: false)}',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (isAdmin && isActive)
                PopupMenuButton<String>(
                  onSelected: (v) => onAction(assignment, v),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'unassign', child: Text('Retirer')),
                    const PopupMenuItem(value: 'revoke', child: Text('Révoqué', style: TextStyle(color: AppTheme.danger))),
                    const PopupMenuItem(value: 'expire', child: Text('Expirer')),
                  ],
                  icon: const Icon(Icons.more_vert, color: AppTheme.textMuted, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              _DateChip(label: 'Assigné', date: assignment.assignedAt),
              const SizedBox(width: 8),
              if (assignment.expiredAt != null)
                _DateChip(label: 'Expire', date: assignment.expiredAt),
            ],
          ),
        ],
      ),
    );
  }

  String _statusLabel(String s) {
    const map = {'active': 'Actif', 'expired': 'Expiré', 'unassigned': 'Retiré', 'revoked': 'Révoqué'};
    return map[s] ?? s;
  }
}

class _DateChip extends StatelessWidget {
  final String label;
  final DateTime? date;
  const _DateChip({required this.label, required this.date});

  @override
  Widget build(BuildContext context) {
    if (date == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.bgDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(
        '$label: ${formatDate(date, withTime: false)}',
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
      ),
    );
  }
}
