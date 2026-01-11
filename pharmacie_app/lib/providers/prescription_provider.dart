import 'package:flutter/foundation.dart';
import '../services/prescription_service.dart';

class PrescriptionProvider extends ChangeNotifier {
  final _prescriptionService = PrescriptionService();
  List<dynamic> prescriptions = [];

  Future<void> loadPrescriptions(String token) async {
    prescriptions = await _prescriptionService.listPrescriptions(token);
    notifyListeners();
  }

  Future<void> submitPrescription(String token, Map<String, dynamic> payload) async {
    await _prescriptionService.submitPrescription(token, payload);
    await loadPrescriptions(token);
  }

  Future<void> approvePrescription(String token, int id) async {
    await _prescriptionService.approvePrescription(token, id);
    await loadPrescriptions(token);
  }

  Future<void> rejectPrescription(String token, int id) async {
    await _prescriptionService.rejectPrescription(token, id);
    await loadPrescriptions(token);
  }
}