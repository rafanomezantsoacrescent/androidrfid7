// lib/screens/authorized_users/authorized_users_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../models/models.dart';
import '../../services/api_service.dart';

class AuthorizedUsersController extends ChangeNotifier {
  final _api = ApiService();

  List<AuthorizedUser> users = [];
  bool loading = false;
  String? error;

  int page = 1;
  int total = 0;
  int totalPages = 1;

  String search = '';
  bool? filterActive;

  /// Cache local : userId → chemin absolu du fichier image sur le disque.
  /// Alimenté lors d'une création/édition et rechargé au démarrage.
  final Map<int, String> _localImagePaths = {};

  AuthorizedUsersController() {
    load();
  }


  // sary ao anatiny

  /// Retourne le chemin local (si disponible) OU l'URL/base64 du serveur.
  String? resolvedImage(AuthorizedUser user) {
    if (_localImagePaths.containsKey(user.id)) {
      return _localImagePaths[user.id]; // chemin fichier local
    }
    return user.profileImage; // URL ou base64 serveur
  }

  /// Sauvegarde les bytes d'une image localement dans le dossier documents
  /// de l'application, sous le nom `user_<id>.jpg`.
  Future<String> saveImageLocally(int userId, List<int> bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(dir.path, 'user_images'));
    if (!await imagesDir.exists()) await imagesDir.create(recursive: true);

    final filePath = p.join(imagesDir.path, 'user_$userId.jpg');
    await File(filePath).writeAsBytes(bytes);
    _localImagePaths[userId] = filePath;
    notifyListeners();
    return filePath;
  }

  /// Supprime le fichier local d'un utilisateur (ex. : après suppression).
  Future<void> deleteLocalImage(int userId) async {
    final path = _localImagePaths.remove(userId);
    if (path != null) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }

  /// Charge depuis le disque les images déjà sauvegardées lors d'une session
  /// précédente (pour les retrouver après redémarrage de l'appli).
  Future<void> _loadLocalImages() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(dir.path, 'user_images'));
      if (!await imagesDir.exists()) return;

      await for (final entity in imagesDir.list()) {
        if (entity is File) {
          final name = p.basename(entity.path); // user_42.jpg
          final match = RegExp(r'^user_(\d+)\.jpg$').firstMatch(name);
          if (match != null) {
            final id = int.parse(match.group(1)!);
            _localImagePaths[id] = entity.path;
          }
        }
      }
    } catch (_) {
      // Pas bloquant si le dossier est inaccessible
    }
  }

  // ---------------------------------------------------------------------------
  // CRUD
  // ---------------------------------------------------------------------------

  Future<void> load({int? newPage}) async {
    if (!loading) {
      // Premier appel : charger aussi le cache local
      await _loadLocalImages();
    }
    loading = true;
    error = null;
    notifyListeners();

    try {
      final result = await _api.getAuthorizedUsers(
        page: newPage ?? page,
        search: search.isNotEmpty ? search : null,
        isActive: filterActive,
      );

      users = result.items;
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

  Future<void> deleteUser(int id) async {
    await _api.deleteAuthorizedUser(id);
    await deleteLocalImage(id);
    load();
  }
}