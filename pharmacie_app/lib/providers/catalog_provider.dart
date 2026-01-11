import 'package:flutter/foundation.dart' hide Category;
import '../services/api_service.dart';
import '../services/catalog_service.dart';

class CatalogProvider extends ChangeNotifier {
  final CatalogService _catalogService = CatalogService();
  final ApiService _api = ApiService.instance;

  // 🔹 Données
  List<dynamic> categories = [];
  List<dynamic> medicines = [];
  List<dynamic> searchResults = [];

  /// 🚀 Initialisation avec données de base
  void bootstrap() {
    _api.seed();
    refresh();
  }

  /// 🔄 Rafraîchir les données depuis ApiService
  Future<void> refresh() async {
    categories = await _api.listCategories();
    medicines = await _api.listMedicines();
    searchResults = medicines;
    notifyListeners();
  }

  /// 📂 Charger les catégories depuis CatalogService
  Future<void> loadCategories(String token) async {
    categories = await _catalogService.listCategories(token);
    notifyListeners();
  }

  /// 🔍 Rechercher des médicaments
  Future<void> searchMedicines(String token, {String? q, String? category, String? symptom}) async {
    medicines = await _catalogService.searchMedicines(token, q: q, category: category, symptom: symptom);
    searchResults = medicines;
    notifyListeners();
  }

  /// ➕ Ajouter une catégorie
  Future<void> addCategory(String token, Map<String, dynamic> payload) async {
    await _catalogService.addCategory(token, payload);
    await loadCategories(token);
  }

  /// ➕ Ajouter un médicament
  Future<void> addMedicine(String token, Map<String, dynamic> payload) async {
    await _catalogService.addMedicine(token, payload);
    await searchMedicines(token);
  }

  /// ✏️ Mettre à jour un médicament
  Future<void> updateMedicine(String token, int id, Map<String, dynamic> payload) async {
    await _catalogService.updateMedicine(token, id, payload);
    await searchMedicines(token);
  }

  /// 🗑️ Supprimer un médicament
  Future<void> deleteMedicine(String token, int id) async {
    await _catalogService.deleteMedicine(token, id);
    await searchMedicines(token);
  }

  /// 🔍 Recherche via ApiService (sans token)
  Future<void> search({String? q, String? category, String? symptom}) async {
    searchResults = await _api.searchMedicines(q: q, category: category, symptom: symptom);
    notifyListeners();
  }
}