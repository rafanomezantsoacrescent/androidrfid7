// lib/screens/devices/device_form_sheet.dart
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';

class DeviceFormSheet extends StatefulWidget {
  final Device? device;
  const DeviceFormSheet({super.key, this.device});

  static Future<bool?> show(BuildContext context, {Device? device}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DeviceFormSheet(device: device),
    );
  }

  @override
  State<DeviceFormSheet> createState() => _DeviceFormSheetState();
}

class _DeviceFormSheetState extends State<DeviceFormSheet> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name, _code, _location;
  bool _isActive = true, _loading = false;
  String? _error, _generatedToken;

  @override
  void initState() {
    super.initState();
    final d = widget.device;
    _name = TextEditingController(text: d?.deviceName ?? '');
    _code = TextEditingController(text: d?.deviceCode ?? '');
    _location = TextEditingController(text: d?.location ?? '');
    _isActive = d?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final payload = {
      'device_name': _name.text.trim(),
      'device_code': _code.text.trim(),
      'location': _location.text.trim().isEmpty ? null : _location.text.trim(),
      'is_active': _isActive,
    };
    try {
      if (widget.device != null) {
        await _api.updateDevice(widget.device!.id, payload);
        if (mounted) Navigator.pop(context, true);
      } else {
        await _api.createDevice(payload);
        setState(() {
          _generatedToken = 'Le token a été généré. Consultez les détails sur le serveur.';
          _loading = false;
        });
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context, true);
        });
      }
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
                widget.device != null ? 'Modifier l\'appareil' : 'Nouvel appareil',
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              if (_error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: AppTheme.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Text(_error!, style: const TextStyle(color: AppTheme.danger, fontSize: 13)),
                ),
              if (_generatedToken != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: AppTheme.success.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Text(_generatedToken!, style: const TextStyle(color: AppTheme.success, fontSize: 13)),
                ),
              TextFormField(
                controller: _name,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Nom de l\'appareil *'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _code,
                style: const TextStyle(color: AppTheme.textPrimary, fontFamily: 'monospace'),
                decoration:
                    const InputDecoration(labelText: 'Code appareil *', hintText: 'Ex: ESP32_MAIN_DOOR'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _location,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                    labelText: 'Localisation', prefixIcon: Icon(Icons.location_on, size: 18)),
              ),
              const SizedBox(height: 12),
              Row(children: [
                const Text('Actif', style: TextStyle(color: AppTheme.textSecondary)),
                const Spacer(),
                Switch(value: _isActive, onChanged: (v) => setState(() => _isActive = v)),
              ]),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(widget.device != null ? 'Enregistrer' : 'Créer'),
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
