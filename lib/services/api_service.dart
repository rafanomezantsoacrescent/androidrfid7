// lib/services/api_service.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import'package:my_rfid_esp/models/authorized_user.dart';


class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);
  @override
  String toString() => message;
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _base = AppConfig.baseUrl;

  String? _sessionCookie;
  StaffUser? _currentUser;

  StaffUser? get currentUser => _currentUser;
  bool get isAuthenticated => _sessionCookie != null && _currentUser != null;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_sessionCookie != null) 'Cookie': _sessionCookie!,
  };

  void _extractCookie(http.Response response) {
    final setCookie = response.headers['set-cookie'];
    if (setCookie != null && setCookie.isNotEmpty) {
      _sessionCookie = setCookie.split(';').first.trim();
      _saveCookieToPrefs();
    }
  }

  Future<void> _saveCookieToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (_sessionCookie != null) {
      await prefs.setString('session_cookie', _sessionCookie!);
    }
  }

  Future<void> loadSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    _sessionCookie = prefs.getString('session_cookie');
    final userJson = prefs.getString('current_user');
    if (userJson != null) {
      try {
        _currentUser = StaffUser.fromJson(jsonDecode(userJson));
      } catch (_) {
        _currentUser = null;
        _sessionCookie = null;
      }
    }
  }

  Future<void> _saveUser(StaffUser user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(user.toJson()));
  }

  Future<void> clearSession() async {
    _sessionCookie = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('session_cookie');
    await prefs.remove('current_user');
  }

  // ─── AUTH ─────────────────────────────────────────────

  Future<StaffUser> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_base/api/auth/login'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'email': email.trim(), 'password': password.trim()}),
      ).timeout(const Duration(seconds: 30));

      _extractCookie(response);

      if (response.statusCode == 200) {
        return await getMe();
      } else {
        final data = jsonDecode(response.body);
        throw ApiException(data['detail'] ?? 'Identifiants incorrects.');
      }
    } on TimeoutException {
      throw ApiException('Le serveur est trop long à répondre.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Erreur de connexion : $e');
    }
  }

  Future<StaffUser> getMe() async {
    final res = await _get('/api/auth/me');
    final userMap = (res.containsKey('user') ? res['user'] : res) as Map<String, dynamic>;
    final user = StaffUser.fromJson(userMap);
    await _saveUser(user);
    return user;
  }

  Future<void> logout() async {
    try {
      await http.post(Uri.parse('$_base/api/auth/logout'), headers: _headers);
    } catch (_) {}
    await clearSession();
  }

  // ─── DATA METHODS ──────────────────────────────────────

  Future<DashboardStats> getDashboardStats() async {
    try {
      final res = await _get('/api/dashboard/stats');
      return DashboardStats.fromJson(res);
    } catch (_) {
      return DashboardStats.mock();
    }
  }

  Future<PaginatedResponse<AccessLog>> getAccessLogs({
    int page = 1,
    int perPage = 15,
    String? uid,
    String? accessStatus,
    String? direction,
  }) async {
    final query = StringBuffer('page=$page&per_page=$perPage');
    if (uid != null) query.write('&uid=$uid');
    if (accessStatus != null) query.write('&access_status=$accessStatus');
    if (direction != null) query.write('&direction=$direction');

    final data = await _get('/api/access-logs?${query.toString()}');
    final items = (data['items'] as List? ?? []).map((e) => AccessLog.fromJson(e)).toList();

    return PaginatedResponse(
      items: items,
      total: data['total'] ?? 0,
      page: data['page'] ?? page,
      totalPages: data['total_pages'] ?? 1,
    );
  }

  Future<List<AccessLog>> getRecentAccessLogs({int limit = 8}) async {
    final res = await getAccessLogs(perPage: limit);
    return res.items;
  }

  // --- AUTHORIZED USERS ---
  Future<PaginatedResponse<AuthorizedUser>> getAuthorizedUsers({
    int page = 1,
    int perPage = 10,
    String? search,
    bool? isActive,
  }) async {
    final query = StringBuffer('page=$page&per_page=$perPage');
    if (search != null) query.write('&search=$search');
    if (isActive != null) query.write('&is_active=$isActive');

    final data = await _get('/api/authorized-users?${query.toString()}');

    debugPrint('currentUser : ${data}');
    if(data[1]==22){
      debugPrint(data[1]);
    }

    final items = (data['items'] as List? ?? []).map((e) => AuthorizedUser.fromJson(e)).toList();

    return PaginatedResponse(
      items: items,
      total: data['total'] ?? 0,
      page: data['page'] ?? page,
      totalPages: data['total_pages'] ?? 1,
    );
  }

  Future<AuthorizedUser> createAuthorizedUser(Map<String, dynamic> p) async =>
      AuthorizedUser.fromJson(await _post('/api/authorized-users', p));

  Future<AuthorizedUser> updateAuthorizedUser(int id, Map<String, dynamic> p) async =>
      AuthorizedUser.fromJson(await _put('/api/authorized-users/$id', p));

  Future<void> deleteAuthorizedUser(int id) async => await _delete('/api/authorized-users/$id');

  // --- STAFF USERS ---
  Future<List<Map<String, dynamic>>> getStaffUsers() async {
    final data = await _get('/api/staff-users?per_page=100');
    return List<Map<String, dynamic>>.from(data['items'] ?? []);
  }

  // --- RFID CARDS ---
  Future<PaginatedResponse<RfidCard>> getRfidCards({
    int page = 1,
    int perPage = 10,
    String? search,
    String? status,
  }) async {
    final query = StringBuffer('page=$page&per_page=$perPage');
    if (search != null) query.write('&search=$search');
    if (status != null) query.write('&status=$status');

    final data = await _get('/api/rfid-cards?${query.toString()}');
    final items = (data['items'] as List? ?? []).map((e) => RfidCard.fromJson(e)).toList();
    return PaginatedResponse(
      items: items,
      total: data['total'] ?? 0,
      page: data['page'] ?? page,
      totalPages: data['total_pages'] ?? 1,
    );
  }

  Future<RfidCard> createRfidCard(Map<String, dynamic> p) async =>
      RfidCard.fromJson(await _post('/api/rfid-cards', p));

  Future<RfidCard> updateRfidCard(int id, Map<String, dynamic> p) async =>
      RfidCard.fromJson(await _put('/api/rfid-cards/$id', p));

  Future<String> scanRfidCard() async {
    final data = await _get('/api/esp32/enrollment/scan');
    return data['uid'] ?? '';
  }

  // --- ASSIGNMENTS ---
  Future<PaginatedResponse<RfidAssignment>> getAssignments({
    int page = 1,
    int perPage = 10,
    String? status,
    String? search,
    int? rfidCardId,
    int? authorizedUserId,
    int? assignedByStaffId,
  }) async {
    final query = StringBuffer('page=$page&per_page=$perPage');
    if (status != null && status.isNotEmpty) query.write('&status=$status');
    if (search != null && search.isNotEmpty) query.write('&search=$search');
    if (rfidCardId != null) query.write('&rfid_card_id=$rfidCardId');
    if (authorizedUserId != null) query.write('&authorized_user_id=$authorizedUserId');
    if (assignedByStaffId != null) query.write('&assigned_by_staff_id=$assignedByStaffId');

    final data = await _get('/api/assignments?${query.toString()}');
    final items = (data['items'] as List? ?? []).map((e) => RfidAssignment.fromJson(e)).toList();
    return PaginatedResponse(
      items: items,
      total: data['total'] ?? 0,
      page: data['page'] ?? page,
      totalPages: data['total_pages'] ?? 1,
    );
  }

  Future<RfidAssignment> createAssignment(Map<String, dynamic> p) async =>
      RfidAssignment.fromJson(await _post('/api/assignments', p));

  Future<void> performAssignmentAction(int id, String action, {String? notes}) async {
    await _post('/api/assignments/$id/$action', notes != null ? {'notes': notes} : {});
  }

  // --- DEVICES ---
  Future<PaginatedResponse<Device>> getDevices({
    int page = 1,
    int perPage = 10,
    String? search,
    bool? isActive,
  }) async {
    final query = StringBuffer('page=$page&per_page=$perPage');
    if (search != null) query.write('&search=$search');
    if (isActive != null) query.write('&is_active=$isActive');

    final data = await _get('/api/devices?${query.toString()}');
    final items = (data['items'] as List? ?? []).map((e) => Device.fromJson(e)).toList();
    return PaginatedResponse(
      items: items,
      total: data['total'] ?? 0,
      page: data['page'] ?? page,
      totalPages: data['total_pages'] ?? 1,
    );
  }

  Future<Device> createDevice(Map<String, dynamic> p) async =>
      Device.fromJson(await _post('/api/devices', p));

  Future<Device> updateDevice(int id, Map<String, dynamic> p) async =>
      Device.fromJson(await _put('/api/devices/$id', p));

  Future<Map<String, dynamic>> regenerateDeviceToken(int id) async =>
      await _post('/api/devices/$id/regenerate-token', {});

  // ─── HELPERS ───

  Future<Map<String, dynamic>> _get(String path) async {
    final res = await http.get(Uri.parse('$_base$path'), headers: _headers).timeout(const Duration(seconds: 20));
    if (res.statusCode == 401) throw ApiException('Session expirée', 401);
    if (res.statusCode >= 400) throw ApiException('Erreur ${res.statusCode}');
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final res = await http.post(Uri.parse('$_base$path'), headers: _headers, body: jsonEncode(body)).timeout(const Duration(seconds: 20));
    if (res.statusCode == 401) throw ApiException('Session expirée', 401);
    if (res.statusCode >= 400) throw ApiException('Erreur ${res.statusCode}: ${res.body}');
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> _put(String path, Map<String, dynamic> body) async {
    final res = await http.put(Uri.parse('$_base$path'), headers: _headers, body: jsonEncode(body)).timeout(const Duration(seconds: 20));
    if (res.statusCode == 401) throw ApiException('Session expirée', 401);
    if (res.statusCode >= 400) throw ApiException('Erreur ${res.statusCode}: ${res.body}');
    return jsonDecode(res.body);
  }

  Future<void> _delete(String path) async {
    final res = await http.delete(Uri.parse('$_base$path'), headers: _headers).timeout(const Duration(seconds: 20));
    if (res.statusCode == 401) throw ApiException('Session expirée', 401);
    if (res.statusCode >= 400) throw ApiException('Erreur ${res.statusCode}: ${res.body}');
  }
}
