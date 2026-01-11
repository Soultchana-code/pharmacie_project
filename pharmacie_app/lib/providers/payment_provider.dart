// lib/providers/payment_provider.dart
import 'package:flutter/foundation.dart';
import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  final _service = PaymentService();
  String? transactionId;
  String status = 'IDLE';
  String? error;

  Future<void> initOrangeMoney(String token, {
    required String phoneNumber,
    required double amount,
    required int orderId,
  }) async {
    try {
      status = 'LOADING';
      notifyListeners();
      final res = await _service.initOrangeMoney(token, phoneNumber: phoneNumber, amount: amount, orderId: orderId);
      transactionId = res['transaction_id'];
      status = res['status'] ?? 'PENDING';
      error = null;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      status = 'ERROR';
      notifyListeners();
    }
  }

  Future<void> pollStatus(String token) async {
    if (transactionId == null) return;
    try {
      final res = await _service.checkStatus(token, transactionId!);
      status = res['status'] ?? status;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      status = 'ERROR';
      notifyListeners();
    }
  }

  void reset() {
    transactionId = null;
    status = 'IDLE';
    error = null;
    notifyListeners();
  }
}