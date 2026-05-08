// lib/screens/authorized_users/authorized_users_view.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../services/auth_provider.dart';
import '../../widgets/app_widgets.dart';
import 'authorized_users_controller.dart';
import 'user_form_sheet.dart';

class AuthorizedUsersView extends StatelessWidget {
  final AuthorizedUsersController controller;
  const AuthorizedUsersView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthProvider>();
    final isAdmin = auth.isAdmin;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Column(
        children: [
          _buildHeader(context, isAdmin),
          _buildFilters(),
          Expanded(
            child: controller.loading
                ? const LoadingWidget()
                : controller.error != null
                ? ErrorWidget2(message: controller.error!, onRetry: controller.load)
                : controller.users.isEmpty
                ? EmptyState(
              title: 'Aucun utilisateur',
              subtitle: 'Commencez par en créer un.',
              icon: Icons.people_outline,
              action: isAdmin
                  ? ElevatedButton.icon(
                onPressed: () => _openForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Nouvel utilisateur'),
              )
                  : null,
            )
                : _buildList(context, isAdmin),
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
        onPressed: () => _openForm(context),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context, bool isAdmin) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Utilisateurs autorisés',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
              Text('Gérer les personnes et accès',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            ],
          ),
          if (isAdmin)
            TextButton.icon(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add_circle_outline, size: 20),
              label: const Text('Nouveau'),
              style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
            ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: AppSearchField(
              hint: 'Rechercher...',
              initialValue: controller.search,
              onChanged: (v) => controller.setSearch(v),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<bool?>(
            initialValue: controller.filterActive,
            onSelected: (v) => controller.setFilterActive(v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: null,  child: Text('Tous')),
              PopupMenuItem(value: true,  child: Text('Actifs')),
              PopupMenuItem(value: false, child: Text('Inactifs')),
            ],
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Icon(Icons.filter_list_rounded, color: AppTheme.textSecondary, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, bool isAdmin) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, i) {
              final user = controller.users[i];
              final imageSource = controller.resolvedImage(user);
              return _UserCard(
                user: user,
                imageSource: imageSource,
                isAdmin: isAdmin,
                onEdit: () => _openForm(context, user: user),
                onDelete: () => _confirmDelete(context, user),
              );
            },
          ),
        ),
        if (controller.totalPages > 1)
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
    );
  }

  Future<void> _openForm(BuildContext context, {AuthorizedUser? user}) async {
    final result = await UserFormSheet.show(
      context,
      user: user,
      controller: controller, // ← controller passé directement, pas via Provider
    );
    if (result == true) controller.load();
  }

  Future<void> _confirmDelete(BuildContext context, AuthorizedUser user) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Supprimer',
      content: 'Supprimer ${user.fullName} ?',
      confirmLabel: 'Supprimer',
      confirmColor: AppTheme.danger,
    );
    if (ok) {
      try {
        await controller.deleteUser(user.id);
        if (context.mounted) showSuccessSnack(context, 'Utilisateur supprimé');
      } catch (e) {
        if (context.mounted) showErrorSnack(context, e.toString());
      }
    }
  }
}

// ---------------------------------------------------------------------------
// Carte utilisateur
// ---------------------------------------------------------------------------

class _UserCard extends StatelessWidget {
  final AuthorizedUser user;
  final String?        imageSource; // chemin local, base64 ou URL
  final bool           isAdmin;
  final VoidCallback   onEdit, onDelete;

  const _UserCard({
    required this.user,
    required this.imageSource,
    required this.isAdmin,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          GestureDetector(
            onTap: imageSource != null ? () => _showFullImage(context) : null,
            child: Hero(
              tag: 'user_avatar_${user.id}',
              child: _buildAvatar(48),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.fullName,
                        style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusBadge(
                      status: user.isActive ? 'active' : 'inactive',
                      label: user.isActive ? 'Actif' : 'Inactif',
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(user.email ?? 'Pas d\'email',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text('Réf: ${user.referenceCode ?? 'N/A'}',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
          if (isAdmin)
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit')   onEdit();
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Modifier')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Supprimer', style: TextStyle(color: AppTheme.danger)),
                ),
              ],
              icon: const Icon(Icons.more_vert_rounded, color: AppTheme.textMuted, size: 20),
            ),
        ],
      ),
    );
  }

  /// Avatar construit sans AppAvatar pour éviter le paramètre `imageProvider`.
  Widget _buildAvatar(double size) {
    final provider = resolveImageProvider(imageSource);
    final initials = user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : '?';

    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppTheme.bgDark,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: user.isActive
                  ? AppTheme.primary.withOpacity(0.4)
                  : AppTheme.border,
              width: 2,
            ),
            image: provider != null
                ? DecorationImage(image: provider, fit: BoxFit.cover)
                : null,
          ),
          child: provider == null
              ? Center(
            child: Text(
              initials,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: size * 0.35,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
              : null,
        ),
        // Indicateur de statut
        Positioned(
          bottom: 2, right: 2,
          child: Container(
            width: 10, height: 10,
            decoration: BoxDecoration(
              color: user.isActive ? Colors.greenAccent : Colors.grey,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.bgCard, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  void _showFullImage(BuildContext context) {
    final provider = resolveImageProvider(imageSource);
    if (provider == null) return;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Hero(
                    tag: 'user_avatar_${user.id}',
                    child: Image(image: provider, fit: BoxFit.contain),
                  ),
                ),
                Positioned(
                  top: 10, right: 10,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(user.fullName,
                style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

/// Résout n'importe quelle source image en [ImageProvider].
/// Exportée pour être réutilisée dans user_form_sheet.dart.
ImageProvider? resolveImageProvider(String? source) {
  if (source == null || source.isEmpty) return null;
  if (source.startsWith('/') || source.startsWith('file://')) {
    return FileImage(File(source.replaceFirst('file://', '')));
  }
  if (source.startsWith('data:image')) {
    return MemoryImage(base64Decode(source.split(',').last));
  }
  if (source.startsWith('http')) {
    return NetworkImage(source);
  }
  return null;
}