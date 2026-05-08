// lib/screens/assignments/assignment_form_sheet.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../widgets/app_widgets.dart';

class AssignmentFormSheet extends StatefulWidget {
  const AssignmentFormSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AssignmentFormSheet(),
    );
  }

  @override
  State<AssignmentFormSheet> createState() => _AssignmentFormSheetState();
}

class _AssignmentFormSheetState extends State<AssignmentFormSheet> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  // Données pour les dropdowns
  List<RfidCard> _availableCards = [];
  List<AuthorizedUser> _activeUsers = [];

  // Valeurs du formulaire
  int? _selectedCardId;
  int? _selectedUserId;
  DateTime _assignedAt = DateTime.now();
  DateTime _expiredAt = DateTime.now().add(const Duration(days: 365));
  String _status = 'active';
  final _notesController = TextEditingController();

  bool _loadingData = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      // On récupère les cartes dispo et les utilisateurs actifs
      final cardsRes = await _api.getRfidCards(status: 'available', perPage: 100);
      final usersRes = await _api.getAuthorizedUsers(isActive: true, perPage: 100);

      setState(() {
        _availableCards = cardsRes.items;
        _activeUsers = usersRes.items;
        _loadingData = false;
      });
    } catch (e) {
      setState(() {
        _error = "Erreur lors du chargement des données.";
        _loadingData = false;
      });
    }
  }

  Future<void> _pickDateTime(bool isExpiration) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: isExpiration ? _expiredAt : _assignedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(isExpiration ? _expiredAt : _assignedAt),
      );

      if (pickedTime != null) {
        setState(() {
          final newDateTime = DateTime(
            pickedDate.year, pickedDate.month, pickedDate.day,
            pickedTime.hour, pickedTime.minute,
          );
          if (isExpiration) {
            _expiredAt = newDateTime;
          } else {
            _assignedAt = newDateTime;
          }
        });
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCardId == null || _selectedUserId == null) {
      setState(() => _error = "Veuillez choisir une carte et un utilisateur.");
      return;
    }

    setState(() { _submitting = true; _error = null; });

    try {
      await _api.createAssignment({
        'rfid_card_id': _selectedCardId,
        'authorized_user_id': _selectedUserId,
        'status': _status,
        'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        'assigned_at': _assignedAt.toIso8601String(),
        'expired_at': _expiredAt.toIso8601String(),
      });
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      setState(() { _error = e.message; _submitting = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _submitting = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingData) {
      return Container(
        height: 300,
        decoration: const BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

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
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              const Text('Créer une affectation RFID', style: TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
              const Text('Associe une carte RFID à un utilisateur autorisé.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 24),

              if (_error != null) _buildErrorBanner(),

              // --- SECTION 1: Liaison principale ---
              _sectionTitle('Liaison principale'),
              const SizedBox(height: 12),
              _buildCardDropdown(),
              const SizedBox(height: 12),
              _buildUserDropdown(),

              const SizedBox(height: 24),

              // --- SECTION 2: Dates et statut ---
              _sectionTitle('Dates et statut'),
              const SizedBox(height: 12),
              _buildDatePicker('Date d\'attribution', _assignedAt, () => _pickDateTime(false)),
              const SizedBox(height: 12),
              _buildDatePicker('Date d\'expiration', _expiredAt, () => _pickDateTime(true)),
              const SizedBox(height: 12),
              _buildStatusDropdown(),

              const SizedBox(height: 24),

              // --- SECTION 3: Notes ---
              _sectionTitle('Notes'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(hintText: 'Ajouter une note facultative...'),
              ),

              const SizedBox(height: 32),

              // --- BOUTONS ---
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Enregistrer'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title.toUpperCase(), style: const TextStyle(color: AppTheme.primaryLight, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1));
  }

  Widget _buildErrorBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppTheme.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.danger.withOpacity(0.3))),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.danger, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(_error!, style: const TextStyle(color: AppTheme.danger, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildCardDropdown() {
    return DropdownButtonFormField<int>(
      value: _selectedCardId,
      dropdownColor: AppTheme.bgDark,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: const InputDecoration(labelText: 'Carte RFID', prefixIcon: Icon(Icons.credit_card, size: 20)),
      hint: const Text('Choisir une carte', style: TextStyle(color: AppTheme.textMuted)),
      items: _availableCards.map((c) => DropdownMenuItem(
        value: c.id,
        child: Text("${c.uid} ${c.cardLabel != null ? '(${c.cardLabel})' : ''}"),
      )).toList(),
      onChanged: (v) => setState(() => _selectedCardId = v),
    );
  }

  Widget _buildUserDropdown() {
    return DropdownButtonFormField<int>(
      value: _selectedUserId,
      dropdownColor: AppTheme.bgDark,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: const InputDecoration(labelText: 'Utilisateur autorisé', prefixIcon: Icon(Icons.person_outline, size: 20)),
      hint: const Text('Choisir un utilisateur', style: TextStyle(color: AppTheme.textMuted)),
      items: _activeUsers.map((u) => DropdownMenuItem(
        value: u.id,
        child: Text(u.fullName),
      )).toList(),
      onChanged: (v) => setState(() => _selectedUserId = v),
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<String>(
      value: _status,
      dropdownColor: AppTheme.bgDark,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: const InputDecoration(labelText: 'Statut'),
      items: const [
        DropdownMenuItem(value: 'active', child: Text('Actif')),
        DropdownMenuItem(value: 'inactive', child: Text('Inactif')),
      ],
      onChanged: (v) => setState(() => _status = v!),
    );
  }

  Widget _buildDatePicker(String label, DateTime value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.calendar_today, size: 18)),
        child: Text(DateFormat('dd/MM/yyyy HH:mm').format(value), style: const TextStyle(color: AppTheme.textPrimary)),
      ),
    );
  }
}
