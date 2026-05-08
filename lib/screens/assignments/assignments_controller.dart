// lib/screens/assignments/assignments_controller.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

class AssignmentsController extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<RfidAssignment> items = [];
  int total = 0;
  int page = 1;
  int totalPages = 1;
  bool loading = false;
  String? error;

  // Filter state
  String? statusFilter;
  String search = '';
  int? filterRfidCardId;
  int? filterAuthorizedUserId;
  int? filterAssignedByStaffId;

  // Filter options
  List<Map<String, dynamic>> cards = [];
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> staffUsers = [];

  static const List<String> statuses = ['active', 'expired', 'unassigned', 'revoked'];
  static const int perPage = 10;

  Future<void> load({int? newPage}) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final targetPage = newPage ?? page;
      final res = await _api.getAssignments(
        page: targetPage,
        perPage: perPage,
        status: statusFilter,
        search: search.isNotEmpty ? search : null,
        rfidCardId: filterRfidCardId,
        authorizedUserId: filterAuthorizedUserId,
        assignedByStaffId: filterAssignedByStaffId,
      );

      items = res.items;
      total = res.total;
      page = res.page;
      totalPages = res.totalPages;
    } catch (e) {
      error = e.toString();
    }

    loading = false;
    notifyListeners();
  }

  void setStatusFilter(String? status) {
    statusFilter = status;
    load(newPage: 1);
  }

  void setSearch(String v) {
    search = v;
    load(newPage: 1);
  }

  Future<void> fetchFilterOptions() async {
    try {
      final cardsRes = await _api.getRfidCards(perPage: 100);
      cards = cardsRes.items.map((e) => e.toJson()).toList();

      final usersRes = await _api.getAuthorizedUsers(perPage: 100);
      users = usersRes.items.map((e) => e.toJson()).toList();

      staffUsers = await _api.getStaffUsers();
    } catch (_) {}
    notifyListeners();
  }

  Future<bool> createAssignment(Map<String, dynamic> payload) async {
    try {
      await _api.createAssignment(payload);
      await load(newPage: 1);
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> performAction(int assignmentId, String action, {String? notes}) async {
    try {
      await _api.performAssignmentAction(assignmentId, action, notes: notes);
      await load(newPage: page);
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void resetFilters() {
    statusFilter = null;
    search = '';
    filterRfidCardId = null;
    filterAuthorizedUserId = null;
    filterAssignedByStaffId = null;
    load(newPage: 1);
  }
}
