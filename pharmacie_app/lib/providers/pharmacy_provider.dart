import 'package:flutter/foundation.dart' hide Category;
import '../services/api_service.dart';

class PharmacyProvider extends ChangeNotifier {
  final ApiService _api = ApiService.instance;
  List<Medicine> medicines = [];
  List<Category> categories = [];
  List<Prescription> prescriptions = [];
  List<Map<String, dynamic>> pharmacies = [];
  Map<String, dynamic>? selected;

  void bootstrap() {
    refreshAll();
  }

  Future<void> refreshAll() async {
    categories = await _api.listCategories();
    medicines = await _api.listMedicines();
    prescriptions = await _api.listPrescriptions();
    notifyListeners();
  }

  Future<void> addCategory(String name, String description) async {
    await _api.addCategory(name, description);
    await refreshAll();
  }

  Future<void> addMedicine(String name, String category, String symptom, double price, int stock) async {
    await _api.addMedicine(name, category, symptom, price, stock);
    await refreshAll();
  }

  Future<void> updateStock(String id, int stock) async {
    await _api.updateStock(id, stock);
    await refreshAll();
  }

  Future<void> deleteMedicine(String id) async {
    await _api.deleteMedicine(id);
    await refreshAll();
  }

  Future<void> validatePrescription(String id, bool approve) async {
    await _api.validatePrescription(id, approve);
    await refreshAll();
  }

  Future<void> load(String token) async {
    pharmacies = await _api.listPharmacies(token);
    notifyListeners();
  }

  void select(Map<String, dynamic> pharmacy) {
    selected = pharmacy;
    notifyListeners();
  }
}
