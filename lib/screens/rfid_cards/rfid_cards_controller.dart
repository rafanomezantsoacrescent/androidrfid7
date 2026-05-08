// lib/screens/rfid_cards/rfid_cards_controller.dart
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';

class RfidCardsController extends ChangeNotifier {
  final _api = ApiService();
  
  List<RfidCard> cards = [];
  bool loading = false;
  String? error;
  
  int page = 1;
  int total = 0;
  int totalPages = 1;
  
  String search = '';
  String statusFilter = '';

  RfidCardsController() {
    load();
  }

  Future<void> load({int? newPage}) async {
    loading = true;
    error = null;
    notifyListeners();
    
    try {
      final result = await _api.getRfidCards(
        page: newPage ?? page,
        search: search.isNotEmpty ? search : null,
        status: statusFilter.isNotEmpty ? statusFilter : null,
      );
      
      cards = result.items;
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

  void setStatusFilter(String v) {
    statusFilter = v;
    load(newPage: 1);
  }
}
