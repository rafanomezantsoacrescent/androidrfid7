// lib/screens/authorized_users/user_form_sheet.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../widgets/app_widgets.dart';
import 'authorized_users_controller.dart';
import 'authorized_users_view.dart'; // pour resolveImageProvider

class UserFormSheet extends StatefulWidget {
  final AuthorizedUser?             user;
  final AuthorizedUsersController   controller; // ← passé directement

  const UserFormSheet({
    super.key,
    this.user,
    required this.controller,
  });

  /// Ouvre le bottom sheet en injectant le controller existant.
  static Future<bool?> show(
      BuildContext context, {
        AuthorizedUser? user,
        required AuthorizedUsersController controller,
      }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => UserFormSheet(user: user, controller: controller),
    );
  }

  @override
  State<UserFormSheet> createState() => _UserFormSheetState();
}

class _UserFormSheetState extends State<UserFormSheet> {
  final _api     = ApiService();
  final _picker  = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _firstName, _lastName, _phone, _email, _refCode, _notes;
  String  _gender   = 'Homme';
  bool    _isActive = true;
  bool    _loading  = false;
  String? _error;

  // Nouvelle image sélectionnée dans cette session
  File?      _imageFile;
  List<int>? _imageBytes;
  String?    _base64Image;

  // Image existante (cache local, base64 ou URL serveur)
  String? _existingImageSource;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _firstName = TextEditingController(text: u?.firstName     ?? '');
    _lastName  = TextEditingController(text: u?.lastName      ?? '');
    _phone     = TextEditingController(text: u?.phone         ?? '');
    _email     = TextEditingController(text: u?.email         ?? '');
    _refCode   = TextEditingController(text: u?.referenceCode ?? '');
    _notes     = TextEditingController(text: u?.notes         ?? '');
    _gender    = u?.gender   ?? 'Homme';
    _isActive  = u?.isActive ?? true;

    // Résolution directe via le controller passé en paramètre (pas de context.read)
    if (u != null) {
      _existingImageSource = widget.controller.resolvedImage(u);
    }
  }

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _phone, _email, _refCode, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Sélection image
  // ---------------------------------------------------------------------------

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppTheme.bgCard,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: AppTheme.primary),
              title: const Text('Prendre une photo',
                  style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppTheme.primary),
              title: const Text('Choisir dans la galerie',
                  style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;

    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 75,
    );
    if (picked == null) return;

    final file  = File(picked.path);
    final bytes = await file.readAsBytes();

    setState(() {
      _imageFile   = file;
      _imageBytes  = bytes;
      _base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    });
  }

  // ---------------------------------------------------------------------------
  // Soumission : envoi serveur PUIS sauvegarde locale
  // ---------------------------------------------------------------------------

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    final payload = {
      'first_name'     : _firstName.text.trim(),
      'last_name'      : _lastName.text.trim(),
      'gender'         : _gender,
      'phone'          : _phone.text.trim().isEmpty   ? null : _phone.text.trim(),
      'email'          : _email.text.trim().isEmpty   ? null : _email.text.trim(),
      'reference_code' : _refCode.text.trim().isEmpty ? null : _refCode.text.trim(),
      'notes'          : _notes.text.trim().isEmpty   ? null : _notes.text.trim(),
      'is_active'      : _isActive,
      if (_base64Image != null) 'profile_image': _base64Image,
    };

    try {
      if (widget.user != null) {
        // ÉDITION
        await _api.updateAuthorizedUser(widget.user!.id, payload);

        if (_imageBytes != null) {
          await widget.controller.saveImageLocally(widget.user!.id, _imageBytes!);
        }
      } else {
        // CRÉATION — retourne un AuthorizedUser directement
        final newUser = await _api.createAuthorizedUser(payload);

        if (_imageBytes != null) {
          await widget.controller.saveImageLocally(newUser.id, _imageBytes!);
        }
      }

      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      setState(() { _error = e.message; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.user != null;

    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle bar
              Center(child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(2)),
              )),
              const SizedBox(height: 16),

              Text(
                isEdit ? 'Modifier l\'utilisateur' : 'Nouvel utilisateur',
                style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 24),

              // ── AVATAR ────────────────────────────────────────────────────
              Center(
                child: Stack(
                  children: [
                    _buildAvatarPreview(),
                    Positioned(
                      bottom: 0, right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt_rounded,
                              size: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── ERREUR ────────────────────────────────────────────────────
              if (_error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.danger.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_error!,
                      style: const TextStyle(color: AppTheme.danger, fontSize: 13)),
                ),

              // ── CHAMPS ────────────────────────────────────────────────────
              Row(children: [
                Expanded(child: _field(_firstName, 'Prénom', required: true)),
                const SizedBox(width: 12),
                Expanded(child: _field(_lastName, 'Nom', required: true)),
              ]),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _gender,
                onChanged: (v) => setState(() => _gender = v!),
                dropdownColor: AppTheme.bgDark,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Genre'),
                items: ['Homme', 'Femme']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
              ),
              const SizedBox(height: 12),
              _field(_phone,   'Téléphone', keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              _field(_email,   'E-mail', keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _field(_refCode, 'Code de référence'),
              const SizedBox(height: 12),
              _field(_notes,   'Notes', maxLines: 3),
              const SizedBox(height: 12),
              Row(children: [
                const Text('Actif',
                    style: TextStyle(color: AppTheme.textSecondary)),
                const Spacer(),
                Switch(
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              ]),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                    : Text(isEdit
                    ? 'Enregistrer les modifications'
                    : 'Créer l\'utilisateur'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarPreview() {
    final provider = _imageFile != null
        ? FileImage(_imageFile!) as ImageProvider
        : resolveImageProvider(_existingImageSource);

    return Container(
      width: 100, height: 100,
      decoration: BoxDecoration(
        color: AppTheme.bgDark,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppTheme.border, width: 2),
        image: provider != null
            ? DecorationImage(image: provider, fit: BoxFit.cover)
            : null,
      ),
      child: provider == null
          ? const Icon(Icons.person_rounded, size: 50, color: AppTheme.textMuted)
          : null,
    );
  }

  Widget _field(
      TextEditingController ctrl,
      String label, {
        bool required = false,
        TextInputType? keyboardType,
        int maxLines = 1,
      }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: InputDecoration(labelText: label),
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? '$label requis' : null
          : null,
    );
  }
}