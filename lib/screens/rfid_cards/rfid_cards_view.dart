// lib/screens/rfid_cards/rfid_cards_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../services/auth_provider.dart';
import '../../widgets/app_widgets.dart';
import 'rfid_cards_controller.dart';
import 'card_form_sheet.dart';

class RfidCardsView extends StatelessWidget {
  final RfidCardsController controller;

  const RfidCardsView({super.key, required this.controller});

  static const _statuses = ['', 'available', 'assigned', 'lost', 'blocked', 'damaged', 'inactive'];
  static const _statusLabels = ['Tous', 'Disponible', 'Assignée', 'Perdue', 'Bloquée', 'Endommagée', 'Inactive'];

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
                : controller.cards.isEmpty
                ? const EmptyState(
              title: 'Aucune carte trouvée',
              icon: Icons.credit_card_off_outlined,
            )
                : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: controller.cards.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) => _CardItem(
                      card: controller.cards[i],
                      isAdmin: isAdmin,
                      onEdit: () => _openForm(ctx, card: controller.cards[i]),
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
        label: const Text('Nouvelle carte', style: TextStyle(color: Colors.white)),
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
          const Text('Cartes RFID',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
          const Text('Gérer les badges RFID',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 12),
          AppSearchField(
            hint: 'Rechercher par UID ou libellé...',
            initialValue: controller.search,
            onChanged: (v) => controller.setSearch(v),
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

  Future<void> _openForm(BuildContext context, {RfidCard? card}) async {
    final result = await CardFormSheet.show(context, card: card);
    if (result == true) controller.load();
  }
}

class _CardItem extends StatelessWidget {
  final RfidCard card;
  final bool isAdmin;
  final VoidCallback onEdit;

  const _CardItem({required this.card, required this.isAdmin, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
            ),
            child: const Icon(Icons.credit_card_rounded, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      card.uid,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    StatusBadge(status: card.status, label: _statusLabel(card.status)),
                    if (card.cardLabel != null) ...[
                      const SizedBox(width: 8),
                      Text(card.cardLabel!, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    ],
                  ],
                ),
                if (card.issuedAt != null) ...[
                  const SizedBox(height: 2),
                  Text('Émise le ${formatDate(card.issuedAt, withTime: false)}',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                ],
              ],
            ),
          ),
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18),
              color: AppTheme.textMuted,
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }

  String _statusLabel(String s) {
    const map = {
      'available': 'Disponible',
      'assigned': 'Assignée',
      'lost': 'Perdue',
      'blocked': 'Bloquée',
      'damaged': 'Endommagée',
      'inactive': 'Inactive',
    };
    return map[s] ?? s;
  }
}
