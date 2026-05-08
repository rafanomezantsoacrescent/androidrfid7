// lib/screens/devices/devices_view.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../services/auth_provider.dart';
import '../../widgets/app_widgets.dart';
import 'devices_controller.dart';
import 'device_form_sheet.dart';

class DevicesView extends StatelessWidget {
  final DevicesController controller;

  const DevicesView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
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
                    : controller.devices.isEmpty
                        ? const EmptyState(title: 'Aucun appareil trouvé', icon: Icons.router_outlined)
                        : Column(
                            children: [
                              Expanded(
                                child: ListView.separated(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: controller.devices.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                                  itemBuilder: (ctx, i) => _DeviceCard(
                                    device: controller.devices[i],
                                    isAdmin: isAdmin,
                                    onEdit: () => _openForm(ctx, device: controller.devices[i]),
                                    onRegenerateToken: () => _regenerateToken(ctx, controller.devices[i]),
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
              onPressed: () => _openForm(context),
              backgroundColor: AppTheme.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Nouvel appareil', style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Appareils ESP32',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
          const Text('Gestion des lecteurs RFID connectés',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: AppSearchField(
                hint: 'Rechercher un appareil...',
                initialValue: controller.search,
                onChanged: (v) => controller.setSearch(v),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<bool?>(
              initialValue: controller.filterActive,
              onSelected: (v) => controller.setFilterActive(v),
              itemBuilder: (_) => [
                const PopupMenuItem(value: null, child: Text('Tous')),
                const PopupMenuItem(value: true, child: Text('Actifs')),
                const PopupMenuItem(value: false, child: Text('Inactifs')),
              ],
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Icon(Icons.filter_list, color: AppTheme.textSecondary, size: 20),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {Device? device}) async {
    final result = await DeviceFormSheet.show(context, device: device);
    if (result == true) controller.load();
  }

  Future<void> _regenerateToken(BuildContext context, Device device) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Régénérer le token ?',
      content: 'L\'ancien token sera invalidé immédiatement.',
      confirmLabel: 'Régénérer',
      confirmColor: AppTheme.warning,
    );
    if (!ok) return;
    try {
      final result = await controller.regenerateToken(device.id);
      final token = result['api_token'] ?? result['plain_token'] ?? '';
      if (context.mounted && token.isNotEmpty) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Nouveau token généré'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Copiez ce token maintenant, il ne sera plus affiché :',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.bgDark,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(token,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppTheme.accent)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 16),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: token));
                          showSuccessSnack(context, 'Token copié !');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) showErrorSnack(context, e.toString());
    }
  }
}

class _DeviceCard extends StatelessWidget {
  final Device device;
  final bool isAdmin;
  final VoidCallback onEdit;
  final VoidCallback onRegenerateToken;

  const _DeviceCard({
    required this.device,
    required this.isAdmin,
    required this.onEdit,
    required this.onRegenerateToken,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: device.isActive
                  ? AppTheme.success.withOpacity(0.1)
                  : AppTheme.textMuted.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.router_rounded,
              color: device.isActive ? AppTheme.success : AppTheme.textMuted,
              size: 22,
            ),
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
                        device.deviceName,
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    StatusBadge(
                      status: device.isActive ? 'active' : 'inactive',
                      label: device.isActive ? 'Actif' : 'Inactif',
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  device.deviceCode,
                  style: const TextStyle(
                      color: AppTheme.accent, fontSize: 11, fontFamily: 'monospace'),
                ),
                if (device.location != null)
                  Text(device.location!,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                if (device.lastSeenAt != null)
                  Text('Vu ${formatRelative(device.lastSeenAt!)}',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
          if (isAdmin)
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') onEdit();
                if (v == 'token') onRegenerateToken();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Row(children: [
                  Icon(Icons.edit_outlined, size: 16, color: AppTheme.textSecondary),
                  SizedBox(width: 8), Text('Modifier'),
                ])),
                const PopupMenuItem(value: 'token', child: Row(children: [
                  Icon(Icons.refresh_rounded, size: 16, color: AppTheme.warning),
                  SizedBox(width: 8), Text('Régénérer token', style: TextStyle(color: AppTheme.warning)),
                ])),
              ],
              icon: const Icon(Icons.more_vert, color: AppTheme.textMuted, size: 20),
            ),
        ],
      ),
    );
  }
}
