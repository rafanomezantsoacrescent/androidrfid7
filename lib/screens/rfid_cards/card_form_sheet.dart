// lib/screens/rfid_cards/card_form_sheet.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../widgets/app_widgets.dart';

class CardFormSheet extends StatefulWidget {
  final RfidCard? card;
  const CardFormSheet({super.key, this.card});

  static Future<bool?> show(BuildContext context, {RfidCard? card}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CardFormSheet(card: card),
    );
  }

  @override
  State<CardFormSheet> createState() => _CardFormSheetState();
}

class _CardFormSheetState extends State<CardFormSheet> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _uid, _label, _notes;
  String _status = 'available';
  DateTime? _issuedAt;
  bool _loading = false;
  bool _scanning = false;
  String? _error;

  static const _statuses = ['available', 'assigned', 'lost', 'blocked', 'damaged', 'inactive'];

  @override
  void initState() {
    super.initState();
    final c = widget.card;
    _uid = TextEditingController(text: c?.uid ?? '');
    _label = TextEditingController(text: c?.cardLabel ?? '');
    _notes = TextEditingController(text: c?.notes ?? '');
    _status = c?.status ?? 'available';
    _issuedAt = c?.issuedAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _uid.dispose();
    _label.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _scanCard() async {
    setState(() {
      _scanning = true;
      _error = null;
    });
    try {
      final uid = await _api.scanRfidCard();
      if (uid.isNotEmpty) {
        setState(() => _uid.text = uid);
        if (mounted) showSuccessSnack(context, 'Badge scanné : $uid');
      } else {
        setState(() => _error = "Aucun badge détecté.");
      }
    } catch (e) {
      setState(() => _error = "Erreur de scan: $e");
    } finally {
      setState(() => _scanning = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _issuedAt ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _issuedAt = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final payload = {
      'uid': _uid.text.trim(),
      'card_label': _label.text.trim().isEmpty ? null : _label.text.trim(),
      'status': _status,
      'issued_at': _issuedAt?.toIso8601String(),
      'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    };
    try {
      if (widget.card != null) {
        await _api.updateRfidCard(widget.card!.id, payload);
      } else {
        await _api.createRfidCard(payload);
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
              Center(
                  child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
              )),
              const SizedBox(height: 16),
              Text(
                widget.card != null ? 'Modifier la carte' : 'Nouvelle carte RFID',
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              if (_error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.danger.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_error!, style: const TextStyle(color: AppTheme.danger, fontSize: 13)),
                ),
              TextFormField(
                controller: _uid,
                style: const TextStyle(color: AppTheme.textPrimary, fontFamily: 'monospace'),
                decoration: InputDecoration(
                  labelText: 'UID *',
                  prefixIcon: const Icon(Icons.credit_card, size: 18),
                  hintText: 'Ex: A1B2C3D4',
                  suffixIcon: _scanning
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                        )
                      : IconButton(
                          icon: const Icon(Icons.sensors, color: AppTheme.primary),
                          tooltip: 'Lire depuis la carte',
                          onPressed: _scanCard,
                        ),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'UID requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _label,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Libellé / Nom sur la carte'),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date d\'émission',
                    prefixIcon: Icon(Icons.calendar_today, size: 18),
                  ),
                  child: Text(
                    _issuedAt != null ? DateFormat('dd/MM/yyyy').format(_issuedAt!) : 'Choisir une date',
                    style: const TextStyle(color: AppTheme.textPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                onChanged: (v) => setState(() => _status = v!),
                dropdownColor: AppTheme.bgDark,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Statut'),
                items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                style: const TextStyle(color: AppTheme.textPrimary),
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes internes'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(widget.card != null ? 'Enregistrer' : 'Créer la carte'),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ],
          ),
        ),
      ),
    );
  }
}
