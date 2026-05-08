// lib/screens/access_logs/access_logs_controller.dart
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';

class AccessLogsController extends ChangeNotifier {
  final _api = ApiService();
  
  List<AccessLog> logs = [];
  bool loading = false;
  String? error;
  
  int page = 1;
  int total = 0;
  int totalPages = 1;
  
  String statusFilter = '';
  String directionFilter = '';
  String uidFilter = '';

  AccessLogsController() {
    load();
  }

  Future<void> load({int? newPage}) async {
    loading = true;
    error = null;
    notifyListeners();
    
    try {
      final result = await _api.getAccessLogs(
        page: newPage ?? page,
        uid: uidFilter.isNotEmpty ? uidFilter : null,
        accessStatus: statusFilter.isNotEmpty ? statusFilter : null,
        direction: directionFilter.isNotEmpty ? directionFilter : null,
      );
      
      logs = result.items;
      total = result.total;
      page = result.page;
      totalPages = result.totalPages;
      loading = false;
    } catch (e) {
      error = e.toString();
      loading = false;
    }
    notifyListeners();
  }

  void setUidFilter(String v) {
    uidFilter = v;
    load(newPage: 1);
  }

  void setStatusFilter(String v) {
    statusFilter = v;
    load(newPage: 1);
  }

  void setDirectionFilter(String v) {
    directionFilter = v;
    load(newPage: 1);
  }
}
