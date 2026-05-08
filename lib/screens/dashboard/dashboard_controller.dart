// lib/screens/dashboard/dashboard_controller.dart
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';

class DashboardController extends ChangeNotifier {
  final _api = ApiService();
  
  DashboardStats? stats;
  List<AccessLog> recentLogs = [];
  bool loading = true;
  String? error;

  DashboardController() {
    load();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    
    try {
      final statsResult = await _api.getDashboardStats();
      final logsResult = await _api.getRecentAccessLogs(limit: 8);
      
      stats = statsResult;
      recentLogs = logsResult;
      loading = false;
    } catch (e) {
      stats = DashboardStats.mock();
      error = e.toString();
      loading = false;
    }
    notifyListeners();
  }
}
