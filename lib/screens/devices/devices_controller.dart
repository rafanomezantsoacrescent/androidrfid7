// lib/screens/devices/devices_controller.dart
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';

class DevicesController extends ChangeNotifier {
  final _api = ApiService();
  
  List<Device> devices = [];
  bool loading = false;
  String? error;
  
  int page = 1;
  int total = 0;
  int totalPages = 1;
  
  String search = '';
  bool? filterActive;

  DevicesController() {
    load();
  }

  Future<void> load({int? newPage}) async {
    loading = true;
    error = null;
    notifyListeners();
    
    try {
      final result = await _api.getDevices(
        page: newPage ?? page,
        search: search.isNotEmpty ? search : null,
        isActive: filterActive,
      );
      
      devices = result.items;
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

  void setSearch(String v) {
    search = v;
    load(newPage: 1);
  }

  void setFilterActive(bool? v) {
    filterActive = v;
    load(newPage: 1);
  }

  Future<Map<String, dynamic>> regenerateToken(int deviceId) async {
    final result = await _api.regenerateDeviceToken(deviceId);
    await load();
    return result;
  }
}
