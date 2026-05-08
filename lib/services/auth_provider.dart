// lib/services/auth_provider.dart
import 'package:flutter/foundation.dart';
import 'api_service.dart';
import '../models/models.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  bool _isLoading = false;
  String? _error;
  bool _initialized = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _api.isAuthenticated;
  StaffUser? get currentUser => _api.currentUser;

  // Détection robuste du rôle (insensible à la casse)
  bool get isAdmin => currentUser?.roleName.toLowerCase().trim() == 'admin';
  bool get isAgent => currentUser?.roleName.toLowerCase().trim() == 'agent';
  Future<void> initialize() async {
    if (_initialized) return;
    _isLoading = true;
    notifyListeners();
    await _api.loadSavedSession();
    _initialized = true;
    _isLoading = false;
    //debug amantarana ny admin hoe  iey sa tsia @ auth
    debugPrint('╔══════════════════════════════════════╗');
    debugPrint('║         AUTH INITIALIZE              ║');
    debugPrint('╠══════════════════════════════════════╣');
    debugPrint('║ currentUser : ${_api.currentUser}');
    debugPrint('║ roleName    : "${_api.currentUser?.roleName}"');
    debugPrint('║ isAdmin     : $isAdmin');
    debugPrint('║ isAuthenticated: $isAuthenticated');
    debugPrint('╚══════════════════════════════════════╝');
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _api.login(email, password);
      _isLoading = false;
      debugPrint('╔══════════════════════════════════════╗');
      debugPrint('║           AUTH LOGIN OK              ║');
      debugPrint('╠══════════════════════════════════════╣');
      debugPrint('║ currentUser : ${_api.currentUser}');
      debugPrint('║ roleName    : "${_api.currentUser?.roleName}"');
      debugPrint('║ isAdmin     : $isAdmin');
      debugPrint('║ isAgent     : $isAgent');
      debugPrint('║ isAuthenticated: $isAuthenticated');
      debugPrint('╚══════════════════════════════════════╝');
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Erreur de connexion au serveur.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _api.logout();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}